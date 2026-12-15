// Prefiltering the studio environment for image-based lighting, run once when the page loads:
// a port of Sources/Renderer/Environment.metal (step 75a), line for line where WGSL allows.
// The technique is the "split sum" of Karis, "Real Shading in Unreal Engine 4" (SIGGRAPH 2013),
// as Filament uses it: the environment blurred for each roughness (one mip level each), and a
// table (DFG) of how much a surface reflects for each viewing angle and roughness. Filtered
// importance sampling (Krivanek and Colbert, GPU Gems 3, ch. 20) keeps the studio's small, very
// bright lamps from speckling it.
//
// The shared equirectangular mapping (`equirectFromDirection`, `directionFromEquirect`) is
// prepended from mapping.wgsl by renderer.js, as both shader files need it to agree exactly.

const PI = 3.14159265358979;

// Low-discrepancy points on the unit square (Hammersley), for evenly spread samples.
fn hammersley(i: u32, count: u32) -> vec2f {
    return vec2f(f32(i) / f32(count), f32(reverseBits(i)) * 2.3283064365386963e-10);
}

// A half-vector drawn in proportion to the GGX distribution of roughness a (= perceptual²),
// around +Z.
fn sampleGGX(u: vec2f, a: f32) -> vec3f {
    let phi = 2 * PI * u.x;
    let cosTheta = sqrt((1 - u.y) / (1 + (a * a - 1) * u.y));
    let sinTheta = sqrt(1 - cosTheta * cosTheta);
    return vec3f(sinTheta * cos(phi), sinTheta * sin(phi), cosTheta);
}

fn distributionGGX(NoH: f32, a: f32) -> f32 {
    let a2 = a * a;
    let d = NoH * NoH * (a2 - 1) + 1;
    return a2 / (PI * d * d);
}

// Height-correlated Smith visibility (Filament, "Geometric shadowing").
fn visibilitySmithGGX(NoV: f32, NoL: f32, a: f32) -> f32 {
    let a2 = a * a;
    let ggxL = NoV * sqrt((NoL - NoL * a2) * NoL + a2);
    let ggxV = NoL * sqrt((NoV - NoV * a2) * NoV + a2);
    return 0.5 / (ggxV + ggxL);
}

fn frameAround(n: vec3f) -> mat3x3f {
    let up = select(vec3f(1, 0, 0), vec3f(0, 0, 1), abs(n.z) < 0.999);
    let t = normalize(cross(up, n));
    return mat3x3f(t, cross(n, t), n);
}

// Twin of `PrefilterParameters` in Environment.metal and StudioEnvironment.swift.
struct PrefilterParameters {
    roughness: f32,              // perceptual roughness of the level being written
    sampleCount: u32,
    sourceTexelSolidAngle: f32,  // 4π / (width · height) of the source's level 0
}

@group(0) @binding(0) var source: texture_2d<f32>;
@group(0) @binding(1) var blurred: texture_storage_2d<rgba16float, write>;
@group(0) @binding(2) var<uniform> p: PrefilterParameters;
@group(0) @binding(3) var smoothly: sampler;  // linear, mip linear, repeating across, clamped down

// One level of the blurred environment: for each direction, the source as reflected by a surface
// of that roughness, seen head-on (Karis's assumption n = v = r).
@compute @workgroup_size(16, 16)
fn prefilterEnvironment(@builtin(global_invocation_id) gid: vec3u) {
    let size = textureDimensions(blurred);
    if (gid.x >= size.x || gid.y >= size.y) { return; }
    let uv = (vec2f(gid.xy) + 0.5) / vec2f(size);
    let n = directionFromEquirect(uv);
    if (p.roughness == 0) {
        // The source's level 1 is this level's size, each texel the average of four, so no lamp
        // falls between samples.
        textureStore(blurred, gid.xy, textureSampleLevel(source, smoothly, uv, 1));
        return;
    }
    let a = p.roughness * p.roughness;
    let frame = frameAround(n);
    var sum = vec3f(0);
    var weight = 0.0;
    for (var i = 0u; i < p.sampleCount; i++) {
        let h = frame * sampleGGX(hammersley(i, p.sampleCount), a);
        let l = 2 * dot(n, h) * h - n;
        let NoL = dot(n, l);
        if (NoL <= 0) { continue; }
        // With n = v, the sample's density is D / 4; one sample stands for 1 / (count · pdf) of
        // the sphere, so read the source at the level whose texels are about that size.
        let pdf = distributionGGX(dot(n, h), a) / 4;
        let sampleSolidAngle = 1 / (f32(p.sampleCount) * pdf);
        let lod = max(0.5 * log2(sampleSolidAngle / p.sourceTexelSolidAngle) + 1, 0.0);
        sum += textureSampleLevel(source, smoothly, equirectFromDirection(l), lod).rgb * NoL;
        weight += NoL;
    }
    textureStore(blurred, gid.xy, vec4f(sum / weight, 1));
}

@group(0) @binding(0) var dfgTarget: texture_storage_2d<rgba16float, write>;
@group(0) @binding(1) var<uniform> dfgSamples: u32;

// The DFG table, Filament's multiple-scattering form: x = ∫ Fc · G, y = ∫ G, where Fc is the
// Schlick factor (1 − v·h)⁵ and G the visibility-weighted sample; across: n·v, down: perceptual
// roughness. A surface then reflects mix(x, y, f0) of the blurred environment. Four channels
// though two are used: WebGPU can't write a two-channel half-float storage texture.
@compute @workgroup_size(16, 16)
fn integrateDFG(@builtin(global_invocation_id) gid: vec3u) {
    let size = textureDimensions(dfgTarget);
    if (gid.x >= size.x || gid.y >= size.y) { return; }
    let NoV = (f32(gid.x) + 0.5) / f32(size.x);
    let roughness = (f32(gid.y) + 0.5) / f32(size.y);
    let a = roughness * roughness;
    let v = vec3f(sqrt(1 - NoV * NoV), 0, NoV);
    var r = vec2f(0);
    for (var i = 0u; i < dfgSamples; i++) {
        let h = sampleGGX(hammersley(i, dfgSamples), a);
        let l = 2 * dot(v, h) * h - v;
        let VoH = saturate(dot(v, h));
        let NoL = saturate(l.z);
        let NoH = saturate(h.z);
        if (NoL <= 0) { continue; }
        let g = 4 * visibilitySmithGGX(NoV, NoL, a) * NoL * VoH / NoH;
        let fc = pow(1 - VoH, 5);
        r += vec2f(g * fc, g);
    }
    textureStore(dfgTarget, gid.xy, vec4f(r / f32(dfgSamples), 0, 0));
}

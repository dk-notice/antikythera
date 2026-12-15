// Cast shadows (step 75b): a port of Sources/Renderer/CastShadows.h, the studio's softbox and two
// lamps (shadow-lights.js) each seen through a shadow map (shadow-maps.wgsl), with soft edges by
// percentage-closer soft shadows (Fernando, NVIDIA, 2005). Where it comes from and why each
// choice was made is in the Metal file. renderer.js puts this file in front of mesh.wgsl and
// shadow-maps.wgsl. Textures and samplers are passed in, as Metal passes them, so both can
// include it.

const SHADOW_LIGHT_COUNT = 3u;  // ShadowLights.count; the arrays below are this long

// One light's map. Twin of `ShadowLight` in CastShadows.h and ShadowMaps.swift; WGSL lays it out
// as Metal does with no @align (a vec2f after a vec3f lands at +16 in both).
struct ShadowLight {
    toMap: mat4x4f,     // world to (u, v, depth, 1)
    direction: vec3f,   // world, towards the light
    spread: vec2f,      // the tangent of the light's half-width along u and v
    texelsPerMM: f32,
    depthPerMM: f32,
}

// Twin of `ShadowUniforms` in CastShadows.h and ShadowMaps.swift.
struct ShadowUniforms {
    lights: array<ShadowLight, 3>,
    seed: u32,     // which pass of a supersampled picture (always 0 on the web, which draws one)
    turned: u32,   // 1: the spiral turned in each pixel; 0: the same everywhere (the window, and the web)
    bias: f32,     // mm along the light a blocker must be nearer than the point
}

const farthestBlocker = 3.0;        // chosen in Lepine
const largestSearchTexels = 32.0;   // chosen in Lepine
const searchSamples = 16;           // chosen in Lepine
const largestFilterTexels = 64.0;   // chosen in Lepine
const filterSamples = 32;           // chosen (step 60): Lepine's 16 banded in the window's one pass

fn gradientNoise(pixel: vec2f) -> f32 {
    return fract(52.9829189 * fract(dot(pixel, vec2f(0.06711056, 0.00583715))));
}

fn vogelPoint(i: i32, n: i32, turn: f32) -> vec2f {
    let r = sqrt((f32(i) + 0.5) / f32(n));
    let a = f32(i) * 2.39996323 + turn;  // the golden angle
    return r * vec2f(cos(a), sin(a));
}

// How much of `light` reaches the point p (world, normal n): x for its diffuse light and y for
// its reflection, 1 in the open. `nearest` is a non-filtering sampler clamped to the edge,
// `compare` a linear comparison sampler (less-equal) clamped to the edge.
fn lightVisibility(light: ShadowLight, bias: f32, maps: texture_depth_2d_array, nearest: sampler,
                   compare: sampler_comparison, slice: u32, p: vec3f, n: vec3f, r: vec3f, lobe: f32,
                   turn: f32) -> vec2f {
    let facing = dot(n, light.direction);
    if (facing <= 0) { return vec2f(1); }
    let texel = 1 / light.texelsPerMM;
    let q = p + n * (1.5 * texel * min(sqrt(1 - facing * facing) / facing + 1, 4.0));  // chosen in Lepine
    let m = light.toMap * vec4f(q, 1);
    if (any(m.xy < vec2f(0)) || any(m.xy > vec2f(1))) { return vec2f(1); }
    let z = m.z - bias * light.depthPerMM;
    let toUV = 1 / vec2f(textureDimensions(maps));
    let mapU = vec3f(light.toMap[0][0], light.toMap[1][0], light.toMap[2][0]) / light.depthPerMM;
    let mapV = vec3f(light.toMap[0][1], light.toMap[1][1], light.toMap[2][1]) / light.depthPerMM;
    let mapW = vec3f(light.toMap[0][2], light.toMap[1][2], light.toMap[2][2]) / light.depthPerMM;
    let slope = clamp(vec2f(dot(n, mapU), dot(n, mapV)) / facing, vec2f(-4.0), vec2f(4.0))
        * (light.depthPerMM / light.texelsPerMM);

    let search = clamp(light.spread * min(z / light.depthPerMM, farthestBlocker) * light.texelsPerMM,
                       vec2f(1.0), vec2f(largestSearchTexels));
    var blockers = 0.0;
    var count = 0.0;
    for (var i = 0; i < searchSamples; i++) {
        let offset = vogelPoint(i, searchSamples, turn) * search;
        let d = textureGather(maps, nearest, m.xy + offset * toUV, slice);
        let plane = z + dot(slope, offset);
        for (var j = 0; j < 4; j++) {
            if (d[j] < plane) { blockers += d[j] - (plane - z); count += 1; }
        }
    }
    if (count == 0) { return vec2f(1); }
    let reach = (z - blockers / count) / light.depthPerMM * light.texelsPerMM;

    // textureSampleCompareLevel reads level 0, which a loop needs, as the Metal file says.
    let radius = clamp(light.spread * reach, vec2f(1.0), vec2f(largestFilterTexels));
    var diffuse = 0.0;
    for (var i = 0; i < filterSamples; i++) {
        let offset = vogelPoint(i, filterSamples, turn + 1.0) * radius;
        diffuse += textureSampleCompareLevel(maps, compare, m.xy + offset * toUV, slice, z + dot(slope, offset));
    }
    diffuse /= f32(filterSamples);

    let across = vec3f(dot(r, mapU), dot(r, mapV), -dot(r, mapW));
    if (across.z <= 0) { return vec2f(diffuse, diffuse); }
    var t = across.xy / across.z;
    t /= max(1.0, length(t / light.spread));
    let center = t * reach;
    let spot = clamp(min(light.spread, vec2f(lobe)) * reach, vec2f(1.0), vec2f(largestFilterTexels));
    var specular = 0.0;
    for (var i = 0; i < filterSamples; i++) {
        let offset = center + vogelPoint(i, filterSamples, turn + 2.0) * spot;
        specular += textureSampleCompareLevel(maps, compare, m.xy + offset * toUV, slice, z + dot(slope, offset));
    }
    return vec2f(diffuse, specular / f32(filterSamples));
}

fn shadowTurn(pixel: vec2f, seed: u32, turned: u32) -> f32 {
    if (turned == 0) { return 0.0; }
    return 2 * 3.14159265358979 * gradientNoise(pixel + 5.588238 * f32(seed % 64));
}

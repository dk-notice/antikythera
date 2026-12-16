// Drawing meshes for the web (step 75a): a port of Sources/Renderer/Shaders.metal's studio-lit
// path, MeshShading.h and Finishes.h, kept in the same order and with the same names, so a
// change to one is easy to carry to the other. The comments that explain *why* are in the Metal
// files; here only what differs is said, and which numbers were chosen, not published.
// renderer.js puts mapping.wgsl, occlusion.wgsl and shadows.wgsl in front of this file. The
// ambient occlusion and the shadows came in step 75b, the cut (the cutaway view) in step 78c.
//
// The structs below are laid out as Metal lays out MeshShading.h's, where a float3 takes 16
// bytes: WGSL puts a scalar straight after a vec3f, at +12, so each such field carries
// @align(16). Their byte offsets are listed in renderer.js (`FRAME`, `DRAW`) and checked against
// Swift, Metal and this file by `UniformLayoutTests`.

struct FrameUniforms {
    viewProjection: mat4x4f,
    cameraPosition: vec3f,
    @align(16) environmentTurn: f32,  // radians the studio is turned about +Y
    prefilteredLevels: f32,           // mip levels in the blurred environment
    // The cut (Cut.swift), read only by the cutting pipelines (step 78c).
    cutPoint: vec3f,
    cutAxis: vec3f,
    cutNormal0: vec3f,
    cutNormal1: vec3f,
    cutFills: array<vec3f, 2>,
    cutLine: vec3f,
    @align(16) hatchSpacing: f32,
}

struct DrawUniforms {
    model: mat4x4f,                 // rotation and translation only, so it also turns normals
    baseColor: vec3f,               // linear RGB
    @align(16) metallic: f32,
    roughness: f32,                 // perceptual
    reflectance: f32,
    cutHatch: f32,
    cutFill: f32,
    finish: u32,                    // a finish kind (below), FINISH_PLAIN when finishes are off
    finishSeed: u32,
    boardCount: u32,
    boardMin: array<vec3f, 4>,
    boardMax: array<vec3f, 4>,
    boardGrain: array<vec3f, 4>,
    rubbedColor: vec3f,
    @align(16) worn: u32,
}

@group(0) @binding(0) var<uniform> frame: FrameUniforms;
@group(0) @binding(1) var<uniform> irradianceTerms: array<vec4f, 9>;
@group(0) @binding(2) var prefiltered: texture_2d<f32>;
@group(0) @binding(3) var dfgTable: texture_2d<f32>;
@group(0) @binding(4) var environment: sampler;  // linear, mip linear, repeating across, clamped down
@group(0) @binding(5) var table: sampler;        // linear, clamped
@group(0) @binding(6) var<uniform> targetSize: vec2f;      // pixels, as Metal's buffer(4)
@group(0) @binding(7) var occlusion: texture_2d<f32>;      // half size, or 1 × 1 and open with occlusion off
@group(1) @binding(0) var<uniform> draw: DrawUniforms;

// The shadow lights' inputs (Shaders.metal's `ShadowInputs`), read only when `castShadows` is
// set. WGSL counts a binding as used whether or not its branch runs, so a pipeline without
// shadows is still given them: renderer.js binds a stand-in of the smallest size then.
override castShadows: bool = false;  // Metal's function constant, set per pipeline
@group(2) @binding(0) var<uniform> shadowUniforms: ShadowUniforms;
@group(2) @binding(1) var<uniform> lightIrradiance: array<vec4f, 27>;  // nine a light
@group(2) @binding(2) var lightPrefiltered: texture_2d_array<f32>;     // each light blurred as `prefiltered`
@group(2) @binding(3) var shadowMaps: texture_depth_2d_array;
@group(2) @binding(4) var nearest: sampler;              // non-filtering, clamped (Metal's `nearest`)
@group(2) @binding(5) var compare: sampler_comparison;   // linear, less-equal, clamped

struct Vertex {
    @location(0) position: vec3f,
    @location(1) normal: vec3f,
}

struct Fragment {
    @builtin(position) position: vec4f,
    @location(0) worldPosition: vec3f,
    @location(1) normal: vec3f,
    // In the part's own frame, where its finish is laid out, so the marks turn with it.
    @location(2) objectPosition: vec3f,
    @location(3) objectNormal: vec3f,
}

@vertex
fn meshVertex(v: Vertex) -> Fragment {
    let world = draw.model * vec4f(v.position, 1);
    var out: Fragment;
    out.position = frame.viewProjection * world;
    out.worldPosition = world.xyz;
    out.normal = (draw.model * vec4f(v.normal, 0)).xyz;
    out.objectPosition = v.position;
    out.objectNormal = v.normal;
    return out;
}

// --- MeshShading.h --------------------------------------------------------------------------------

fn inStudio(d: vec3f, turn: f32) -> vec3f {
    let c = cos(turn);
    let s = sin(turn);
    return vec3f(c * d.x - s * d.z, d.y, s * d.x + c * d.z);
}

// Metal passes a pointer to nine terms; WGSL can't point into a uniform array, so they come
// by value: the whole studio's (`irradianceTerms`) or one light's (`lightTerms`).
fn irradiance(n: vec3f, t: array<vec4f, 9>) -> vec3f {
    return max(t[0].rgb + t[1].rgb * n.y + t[2].rgb * n.z + t[3].rgb * n.x
               + t[4].rgb * (n.x * n.y) + t[5].rgb * (n.y * n.z) + t[6].rgb * (3 * n.z * n.z - 1)
               + t[7].rgb * (n.x * n.z) + t[8].rgb * (n.x * n.x - n.y * n.y), vec3f(0));
}

fn clampedRoughness(perceptual: f32) -> f32 {
    return clamp(perceptual, 0.045, 1.0);
}

// Takes screen derivatives: called only where control flow is uniform.
fn filteredRoughness(perceptual: f32, n: vec3f) -> f32 {
    let du = dpdx(n);
    let dv = dpdy(n);
    let variance = 0.15 * (dot(du, du) + dot(dv, dv));
    let kernelRoughness = min(2 * variance, 0.2);
    let roughness = perceptual * perceptual;
    return sqrt(sqrt(saturate(roughness * roughness + kernelRoughness)));
}

fn specularColor(baseColor: vec3f, metallic: f32, reflectance: f32) -> vec3f {
    return 0.16 * reflectance * reflectance * (1 - metallic) + baseColor * metallic;
}

fn diffuseColor(baseColor: vec3f, metallic: f32) -> vec3f {
    return (1 - metallic) * baseColor;
}

// --- Finishes.h -----------------------------------------------------------------------------------

// Twins of Finish.Kind's raw values (Finish.swift).
const FINISH_PLAIN = 0u;
const FINISH_SHEET = 1u;
const FINISH_SCRAPED_SHEET = 2u;
const FINISH_TURNED = 3u;
const FINISH_FILED = 4u;
const FINISH_WOOD = 5u;
const FINISH_TURNED_WOOD = 6u;
const FINISH_LAPIS = 7u;
const FINISH_TURQUOISE = 8u;

struct Surface {
    normal: vec3f,
    grooves: vec3f,
    anisotropy: f32,
    baseColor: vec3f,
    metallic: f32,
    roughness: f32,
    reflectance: f32,
    recess: f32,
}

// pcg3d (Jarzynski and Olano, JCGT 9(3), 2020). WGSL's u32 arithmetic wraps as Metal's does.
fn pcg3d(input: vec3u) -> vec3u {
    var v = input * 1664525u + 1013904223u;
    v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
    v ^= v >> vec3u(16u);
    v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
    return v;
}

// A negative cell's i32 becomes u32 by its bits, in WGSL as in Metal.
fn cellRandom(cell: vec3i, seed: u32) -> vec3f {
    let h = pcg3d(vec3u(cell) + vec3u(seed, seed ^ 0x9e3779b9u, seed * 747796405u));
    return vec3f(h >> vec3u(8u)) / 16777216.0;
}

fn valueNoise(p: vec3f, seed: u32) -> f32 {
    let cell = floor(p);
    let f = p - cell;
    let s = f * f * (3 - 2 * f);
    let c = vec3i(cell);
    var v: array<f32, 8>;
    for (var i = 0; i < 8; i++) { v[i] = cellRandom(c + vec3i(i & 1, (i >> 1) & 1, (i >> 2) & 1), seed).x; }
    let x00 = mix(v[0], v[1], s.x);
    let x10 = mix(v[2], v[3], s.x);
    let x01 = mix(v[4], v[5], s.x);
    let x11 = mix(v[6], v[7], s.x);
    return mix(mix(x00, x10, s.y), mix(x01, x11, s.y), s.z);
}

fn slanted(p: vec3f) -> vec3f {
    let turn = mat3x3f(vec3f(0.80, 0.54, -0.26), vec3f(-0.60, 0.72, -0.35), vec3f(0.0, 0.43, 0.90));
    return turn * p;
}

fn fleckNear(p: vec3f, spacing: f32, radius: f32, seed: u32) -> f32 {
    let g = p / spacing;
    let c = vec3i(floor(g));
    var nearest = 1e9;
    for (var i = 0; i < 27; i++) {
        let k = c + vec3i(i % 3 - 1, (i / 3) % 3 - 1, i / 9 - 1);
        let r = cellRandom(k, seed);
        if (r.x > 0.5) { continue; }
        let grain = vec3f(k) + cellRandom(k, seed ^ 0x3c6ef372u);
        nearest = min(nearest, length(g - grain) * spacing);
    }
    return 1 - smoothstep(radius * 0.8, radius * 1.2, nearest);
}

fn shown(size: f32, pixel: f32) -> f32 {
    return saturate((size / max(pixel, 1e-6) - 2) / 2);
}

fn planishedHeight(g: vec2f, seed: u32) -> f32 {
    return valueNoise(vec3f(g, 0.5), seed) + 0.4 * valueNoise(vec3f(g * 2.3, 1.5), seed ^ 0x68e31da4u);
}

fn dentTilt(p: vec2f, spacing: f32, tilt: f32, seed: u32) -> vec2f {
    let g = p / spacing;
    let h = 0.05;
    let here = planishedHeight(g, seed);
    let slope = vec2f(planishedHeight(g + vec2f(h, 0), seed) - here,
                      planishedHeight(g + vec2f(0, h), seed) - here) / h;
    return -slope * (tilt / 1.5);
}

fn scrapeStrokes(seed: u32) -> vec2f {
    let angle = cellRandom(vec3i(2, 7, 1), seed).x * 3.14159265;
    return vec2f(cos(angle), sin(angle));
}

fn latewood(p: vec3f, axis: vec3f, ringSpacing: f32, offset: f32, pixel: f32, seed: u32) -> f32 {
    let r = cellRandom(vec3i(7, 7, 7), seed);
    let center = (r - 0.5) * offset;
    let q = p - center;
    let across = q - axis * dot(q, axis);
    let along = dot(q, axis);
    let warp = 2.5 * ringSpacing * (valueNoise(across * 0.08 + axis * (along * 0.01), seed) - 0.5);
    let ring = (length(across) + warp) / ringSpacing;
    let band = smoothstep(0.55, 0.85, ring - floor(ring));  // chosen: latewood, a third of a ring
    return band * shown(ringSpacing, pixel);
}

fn wearSurface(s: ptr<function, Surface>, objectPosition: vec3f, objectNormal: vec3f, pixel: f32) {
    let seed = draw.finishSeed ^ 0x2545f491u;
    let q = slanted(objectPosition);
    // chosen (step 63): blotches 5 and 1.5 mm across, ±12 %; edges rubbed 35 to 75 % bright
    let blotch = ((valueNoise(q / 5.0, seed) - 0.5) * shown(5.0, pixel)
                  + 0.5 * (valueNoise(q / 1.5, seed ^ 0x1b873593u) - 0.5) * shown(1.5, pixel)) / 1.5;
    (*s).baseColor = saturate((*s).baseColor * (1 + 0.24 * blotch));
    // A side faded in, not switched at |z| 0.5, as Finishes.h's wearSurface.
    let side = 1 - smoothstep(0.35, 0.65, abs(normalize(objectNormal).z));
    let rub = side * (0.55 + 0.4 * (valueNoise(objectPosition / 2.0, seed ^ 0x85ebca6bu) - 0.5) * shown(2.0, pixel));
    (*s).baseColor = mix((*s).baseColor, draw.rubbedColor, vec3f(rub));
    (*s).roughness -= 0.1 * rub;
    (*s).recess = 2;
}

// Takes screen derivatives (`pixel`) first, while control flow is still uniform.
fn finishedSurface(worldNormal: vec3f, objectPosition: vec3f, objectNormal: vec3f) -> Surface {
    var s: Surface;
    s.normal = normalize(worldNormal);
    s.grooves = vec3f(0);
    s.anisotropy = 0;
    s.baseColor = draw.baseColor;
    s.metallic = draw.metallic;
    s.roughness = draw.roughness;
    s.reflectance = draw.reflectance;
    s.recess = 1;
    let pixel = max(length(dpdx(objectPosition)), length(dpdy(objectPosition)));
    if (draw.worn != 0u) { wearSurface(&s, objectPosition, objectNormal, pixel); }
    if (draw.finish == FINISH_PLAIN) {
        s.roughness = saturate(s.roughness);
        return s;
    }

    var seed = draw.finishSeed;
    let on = normalize(objectNormal);
    let face = abs(on.z) > 0.99;
    let side = abs(on.z) < 0.5;
    var turning = cross(vec3f(0, 0, 1), on);
    turning = select(vec3f(1, 0, 0), normalize(turning), length(turning) > 1e-4);
    var grooves = vec3f(0);
    var anisotropy = 0.0;
    var tilt = vec2f(0);

    // chosen: ±3 % brightness, ±0.03 roughness, part by part
    let own = cellRandom(vec3i(3, 1, 4), seed);
    if (draw.metallic > 0.5) {
        s.baseColor = saturate(s.baseColor * (0.97 + 0.06 * own.x));
        s.roughness += 0.06 * (own.y - 0.5);
    }

    switch (draw.finish) {
        case FINISH_SHEET, FINISH_SCRAPED_SHEET: {
            let scraped = draw.finish == FINISH_SCRAPED_SHEET;
            if (face) {
                let faceSeed = select(seed ^ 0x5bd1e995u, seed, on.z > 0);
                let dentSpacing = 6.0;  // chosen: mm between blows
                let dentDepth = select(0.005, 0.012, scraped);  // chosen: radians at a dish's rim
                tilt = dentTilt(objectPosition.xy, dentSpacing, dentDepth, faceSeed) * shown(dentSpacing, pixel);
                if (scraped) {
                    grooves = vec3f(scrapeStrokes(faceSeed), 0);
                    anisotropy = 0.15;  // chosen (step 62)
                }
            } else if (side) {
                let slant = valueNoise(objectPosition / 2.0, seed) - 0.5;
                grooves = normalize(vec3f(0, 0, 1) + 0.7 * slant * turning);
                anisotropy = 0.35;  // chosen (step 62)
            }
        }
        case FINISH_TURNED: {
            if (side) {
                grooves = turning;
                anisotropy = 0.45;  // chosen (step 62)
                let ring = valueNoise(vec3f(objectPosition.z / 0.3, 0.5, 0.5), seed);  // chosen: rings 0.3 mm apart
                s.roughness += 0.12 * (ring - 0.5) * shown(0.3, pixel);
            } else if (face) {
                let r = length(objectPosition.xy);
                grooves = select(vec3f(1, 0, 0), vec3f(-objectPosition.y, objectPosition.x, 0) / r, r > 0);
                anisotropy = 0.45 * smoothstep(0.0, 0.3, r);  // chosen (step 62)
            }
        }
        case FINISH_FILED: {
            if (side) {
                grooves = vec3f(0, 0, 1);
                anisotropy = 0.5;  // chosen (step 62)
            }
        }
        case FINISH_WOOD, FINISH_TURNED_WOOD: {
            let knob = draw.finish == FINISH_TURNED_WOOD;
            var axis = select(vec3f(1, 0, 0), vec3f(0, 1, 0), abs(on.x) > 0.7);
            if (knob) { axis = vec3f(0, 0, 1); }
            var nearest = 0.5;  // chosen: mm a point may lie outside a board
            for (var i = 0u; i < min(draw.boardCount, 4u); i++) {
                let outside = max(draw.boardMin[i] - objectPosition, objectPosition - draw.boardMax[i]);
                let away = max(outside.x, max(outside.y, outside.z));
                if (away < nearest) {
                    nearest = away;
                    axis = draw.boardGrain[i];
                    seed = draw.finishSeed ^ (0x27d4eb2du * (i + 1u));
                }
            }
            let spacing = select(1.8, 0.6, knob);  // chosen: mm between rings
            let late = latewood(objectPosition, axis, spacing, select(120.0, 4.0, knob), pixel, seed);
            let darker = select(0.30, 0.12, knob);  // chosen
            let q = objectPosition;
            let across = q - axis * dot(q, axis);
            let streak = valueNoise(vec3f(across / 0.25 + dot(q, axis) * axis / 15), seed ^ 0xabcdu);
            let streaks = select(0.10, 0.03, knob) * (streak - 0.5) * shown(0.25, pixel);
            s.baseColor = saturate(s.baseColor * (1 - darker * late + streaks));
            s.roughness = draw.roughness - 0.15 - 0.05 * late;  // chosen (step 62)
        }
        case FINISH_LAPIS: {
            let fleck = fleckNear(objectPosition, 0.7, 0.12, seed);  // chosen: 0.25 mm flecks 0.7 mm apart
            let tone = valueNoise(objectPosition / 0.8, seed ^ 0x1234u);
            s.baseColor = saturate(s.baseColor * (0.85 + 0.3 * tone));  // chosen: ±15 %
            let gold = fleck * shown(0.25, pixel);
            s.baseColor = mix(s.baseColor, vec3f(1.0, 0.56, 0.11), vec3f(gold));
            s.metallic = mix(s.metallic, 1.0, gold);
            s.roughness = mix(s.roughness, 0.3, gold);
        }
        case FINISH_TURQUOISE: {
            let web = (valueNoise(slanted(objectPosition) / 0.6, seed)
                       + 0.5 * valueNoise(slanted(slanted(objectPosition)) / 0.25, seed ^ 0x51ed27u)) / 1.5;
            let vein = abs(web - 0.5);
            let tone = valueNoise(objectPosition / 1.0, seed ^ 0x1234u);
            s.baseColor = saturate(s.baseColor * (0.9 + 0.2 * tone));  // chosen: ±10 %
            let matrix = (1 - smoothstep(0.02, 0.05, vein)) * shown(0.3, pixel);  // chosen: vein width
            s.baseColor = mix(s.baseColor, vec3f(0.07, 0.04, 0.02), vec3f(matrix));
            s.roughness = mix(s.roughness, 0.5, matrix);
        }
        default: {}
    }
    s.roughness = saturate(s.roughness);

    if (any(tilt != vec2f(0))) {
        let tilted = normalize(on + vec3f(tilt, 0));
        s.normal = normalize((draw.model * vec4f(tilted, 0)).xyz);
    }
    if (anisotropy > 0) {
        var world = (draw.model * vec4f(grooves, 0)).xyz;
        world -= s.normal * dot(world, s.normal);
        let len = length(world);
        if (len > 1e-4) {
            s.grooves = world / len;
            s.anisotropy = anisotropy;
        }
    }
    return s;
}

fn specularDirection(n: vec3f, v: vec3f, s: Surface, roughness: f32) -> vec3f {
    if (s.anisotropy <= 0) { return reflect(-v, n); }
    let anisotropicTangent = cross(s.grooves, v);
    let anisotropicNormal = cross(anisotropicTangent, s.grooves);
    let bend = s.anisotropy * saturate(5 * roughness);
    let bent = normalize(mix(n, anisotropicNormal, vec3f(bend)));
    return reflect(-v, bent);
}

// --- Shaders.metal --------------------------------------------------------------------------------

struct StudioLight {
    diffuse: vec3f,
    specular: vec3f,
    direct: vec3f,
}

fn lightTerms(k: u32) -> array<vec4f, 9> {
    var t: array<vec4f, 9>;
    for (var i = 0u; i < 9; i++) { t[i] = lightIrradiance[9 * k + i]; }
    return t;
}

fn studioLight(position: vec4f, p: vec3f, surface: Surface, roughness: f32) -> StudioLight {
    let n = surface.normal;
    let v = normalize(frame.cameraPosition - p);
    let NoV = max(dot(n, v), 1e-4);

    let r = specularDirection(n, v, surface, roughness);
    let f0 = specularColor(surface.baseColor, surface.metallic, surface.reflectance);
    let albedo = diffuseColor(surface.baseColor, surface.metallic);

    let dfg = textureSampleLevel(dfgTable, table, vec2f(NoV, roughness), 0).xy;
    let reflected = mix(dfg.xxx, dfg.yyy, f0);
    let energyCompensation = 1 + f0 * (1 / max(dfg.y, 1e-4) - 1);
    let lod = roughness * (frame.prefilteredLevels - 1);
    let specular = reflected * energyCompensation
        * textureSampleLevel(prefiltered, environment, equirectFromDirection(inStudio(r, frame.environmentTurn)), lod).rgb;
    let facing = inStudio(n, frame.environmentTurn);
    let mirrored = equirectFromDirection(inStudio(r, frame.environmentTurn));
    let diffuse = albedo * (1 - reflected) * irradiance(facing, irradianceTerms);
    var light = StudioLight(diffuse, specular, vec3f(0));
    if (castShadows) {
        let turn = shadowTurn(position.xy, shadowUniforms.seed, shadowUniforms.turned);
        var shareDiffuse = vec3f(0);
        var shareSpecular = vec3f(0);
        for (var k = 0u; k < SHADOW_LIGHT_COUNT; k++) {
            let d = albedo * (1 - reflected) * irradiance(facing, lightTerms(k));
            let s = reflected * energyCompensation * textureSampleLevel(lightPrefiltered, environment, mirrored, k, lod).rgb;
            shareDiffuse += d;
            shareSpecular += s;
            let lit = lightVisibility(shadowUniforms.lights[k], shadowUniforms.bias, shadowMaps, nearest, compare, k,
                                      p, n, r, roughness * roughness, turn);
            light.direct += lit.x * d + lit.y * s;
        }
        light.diffuse = max(light.diffuse - shareDiffuse, vec3f(0));
        light.specular = max(light.specular - shareSpecular, vec3f(0));
    }
    return light;
}

fn occludedLight(position: vec4f, p: vec3f, normal: vec3f, surface: Surface, roughness: f32) -> vec3f {
    let light = studioLight(position, p, surface, roughness);
    let o = occlusionAt(position.xy, p, normalize(normal), roughness, frame.cameraPosition, occlusion, targetSize);
    return light.diffuse * pow(o.diffuse, surface.recess) + light.specular * pow(o.specular, surface.recess) + light.direct;
}

// Light in the scene's own units; alpha 1 marks a covered sample, so after the multisample
// resolve alpha is how much of the pixel the parts cover.
@fragment
fn meshFragment(f: Fragment) -> @location(0) vec4f {
    let surface = finishedSurface(f.normal, f.objectPosition, f.objectNormal);
    let roughness = clampedRoughness(filteredRoughness(surface.roughness, normalize(f.normal)));
    return vec4f(occludedLight(f.position, f.worldPosition, f.normal, surface, roughness), 1);
}

// The same with a cut (Cut.swift), drawn with back faces not culled: the wedge left out, and a
// back face still seen drawn as the cut face, flat and hatched (Shaders.metal says why). The
// screen derivatives come first, as there, and the loop has no `continue`, so WGSL's uniformity
// rules hold for `fwidth`: the same arithmetic as Metal's.
@fragment
fn meshCutFragment(f: Fragment, @builtin(front_facing) frontFacing: bool) -> @location(0) vec4f {
    let surface = finishedSurface(f.normal, f.objectPosition, f.objectNormal);
    let roughness = clampedRoughness(filteredRoughness(surface.roughness, normalize(f.normal)));
    let p = f.worldPosition;
    let n0 = frame.cutNormal0;
    let n1 = frame.cutNormal1;
    // Where the ray last crossed a plane on the wedge's boundary before reaching this point.
    let eye = frame.cameraPosition;
    let ray = p - eye;
    var q = p;
    var normal = n0;
    var best = -1.0;
    for (var k = 0; k < 2; k++) {
        let n = select(n1, n0, k == 0);
        let other = select(n0, n1, k == 0);
        let along = dot(ray, n);
        if (abs(along) >= 1e-6) {
            let t = dot(frame.cutPoint - eye, n) / along;
            let crossing = eye + t * ray;
            if (t >= 0 && t <= 1.001 && t > best && dot(crossing - frame.cutPoint, other) >= -1e-3) {
                best = t;
                q = crossing;
                normal = n;
            }
        }
    }
    // Hatching on the cut plane: lines `hatchSpacing` apart at the item's own angle.
    let across = cross(normal, frame.cutAxis);
    let u = dot(q - frame.cutPoint, frame.cutAxis);
    let v = dot(q - frame.cutPoint, across);
    let c = (u * cos(draw.cutHatch) + v * sin(draw.cutHatch)) / frame.hatchSpacing;
    let w = max(fwidth(c), 1e-6);  // smoothstep is undefined when its two edges are equal

    if (dot(p - frame.cutPoint, n0) > 0 && dot(p - frame.cutPoint, n1) > 0) { discard; }
    if (frontFacing) {
        return vec4f(occludedLight(f.position, p, f.normal, surface, roughness), 1);
    }

    let d = min(fract(c), 1 - fract(c));
    const halfWidth = 0.12;                     // chosen (step 19b): of the spacing
    const fadeFrom = 0.3;                       // chosen (step 19b): lines per pixel
    const fadeOver = 0.1;
    let line = 1 - smoothstep(halfWidth - w, halfWidth + w, d);
    let shown = saturate((fadeFrom - w) / fadeOver);
    let fill = select(frame.cutFills[1], frame.cutFills[0], draw.cutFill < 0.5);
    return vec4f(mix(fill, frame.cutLine, line * shown), 1);
}

// --- AmbientOcclusion.metal -----------------------------------------------------------------------

// The occlusion's first pass, at half size: each pixel's distance from the camera (0 where nothing
// is). Here rather than in occlusion-passes.wgsl, as it shares this file's vertex shader.
@fragment
fn meshDistanceFragment(f: Fragment) -> @location(0) f32 {
    return length(f.worldPosition - frame.cameraPosition);
}

// The same with a cut: what lies in the removed wedge is left out, and a cut face keeps its own
// distance (AmbientOcclusion.metal).
@fragment
fn meshCutDistanceFragment(f: Fragment) -> @location(0) f32 {
    let p = f.worldPosition;
    if (dot(p - frame.cutPoint, frame.cutNormal0) > 0 && dot(p - frame.cutPoint, frame.cutNormal1) > 0) { discard; }
    return length(p - frame.cameraPosition);
}

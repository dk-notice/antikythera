// Screen-space ambient occlusion's compute passes (step 75b): a port of
// Sources/Renderer/AmbientOcclusion.metal's `estimateOcclusion` and `blurOcclusion`, line for
// line where WGSL allows, kept in the same order with the same names. Ground-truth ambient
// occlusion (Jimenez et al., 2016, laid out as Intel's XeGTAO); where it comes from and why each
// choice was made is in the Metal file. The half-size distances pass, `meshDistanceFragment`, is
// in mesh.wgsl, beside the vertex shader it shares. occlusion.wgsl is put in front of this file
// by renderer.js.

const PI = 3.14159265358979;
const HALF_PI = 1.57079632679490;

@group(0) @binding(0) var distances: texture_2d<f32>;  // r32float, read with textureLoad only
@group(0) @binding(1) var estimated: texture_storage_2d<rgba16float, write>;
@group(0) @binding(2) var<uniform> u: OcclusionUniforms;

// The direction from the camera through a point of an image of `size` pixels.
fn viewDirection(position: vec2f, size: vec2u) -> vec3f {
    let ndc = vec2f(position.x / f32(size.x) * 2 - 1, 1 - position.y / f32(size.y) * 2);
    let p = u.inverseViewProjection * vec4f(ndc, 0.5, 1);
    return normalize(p.xyz / p.w - u.cameraPosition);
}

fn pointAt(pixel: vec2i, distance: f32, size: vec2u) -> vec3f {
    return u.cameraPosition + distance * viewDirection(vec2f(pixel) + 0.5, size);
}

fn distanceOf(pixel: vec2i, size: vec2u) -> f32 {
    if (any(pixel < vec2i(0)) || any(pixel >= vec2i(size))) { return 0; }
    return textureLoad(distances, pixel, 0).x;
}

fn distanceAt(position: vec2f, size: vec2u) -> f32 {
    let g = position - 0.5;
    let f = g - floor(g);
    let p = vec2i(floor(g));
    let t = vec4f(distanceOf(p + vec2i(0, 1), size), distanceOf(p + vec2i(1, 1), size),
                  distanceOf(p + vec2i(1, 0), size), distanceOf(p, size));
    let low = min(min(t.x, t.y), min(t.z, t.w));
    let high = max(max(t.x, t.y), max(t.z, t.w));
    if (low == 0 || high - low > 0.02 * low) {  // 2%: chosen in Lepine
        let upper = select(t.z, t.w, f.x < 0.5);
        let lower = select(t.y, t.x, f.x < 0.5);
        return select(lower, upper, f.y < 0.5);
    }
    return mix(mix(t.w, t.z, f.x), mix(t.x, t.y, f.x), f.y);
}

fn slope(pixel: vec2i, axis: vec2i, p: vec3f, d: f32, size: vec2u) -> vec3f {
    let a = pixel + axis;
    let b = pixel - axis;
    // A neighbor counts if it is inside the image and shows something.
    var da = 0.0;
    if (all(a < vec2i(size))) { da = textureLoad(distances, a, 0).r; }
    var db = 0.0;
    if (all(b >= vec2i(0))) { db = textureLoad(distances, b, 0).r; }
    if (da != 0 && (db == 0 || abs(da - d) <= abs(db - d))) { return pointAt(a, da, size) - p; }
    if (db != 0) { return p - pointAt(b, db, size); }
    return vec3f(0);
}

const sliceCount = 2;     // chosen in Lepine
const stepsPerSide = 6;   // chosen in Lepine
const mirrorCone = 0.1;   // chosen in Lepine

struct Slice {
    direction: vec3f,
    n: f32,
    cosNormal: f32,
    projectedLength: f32,
    h0: f32,
    h1: f32,
}

fn traceSlice(screen: vec2f, q: vec2u, position: vec3f, toCamera: vec3f, normal: vec3f,
              pixelRadius: f32, jitter: f32, size: vec2u) -> Slice {
    var slice: Slice;
    let along = u.right * screen.x - u.up * screen.y;
    slice.direction = normalize(along - dot(along, toCamera) * toCamera);
    let axis = normalize(cross(slice.direction, toCamera));
    let projectedNormal = normal - axis * dot(normal, axis);
    slice.projectedLength = length(projectedNormal);
    slice.cosNormal = saturate(dot(projectedNormal, toCamera) / max(slice.projectedLength, 1e-6));
    slice.n = sign(dot(slice.direction, projectedNormal)) * acos(slice.cosNormal);
    let falloffFrom = u.radius * 0.7;   // chosen in Lepine
    let falloffRange = u.radius * 0.3;  // chosen in Lepine
    let lowCos0 = cos(slice.n + HALF_PI);
    let lowCos1 = cos(slice.n - HALF_PI);
    var horizonCos0 = lowCos0;
    var horizonCos1 = lowCos1;
    for (var i = 0; i < stepsPerSide; i++) {
        let t = (f32(i) + jitter) / f32(stepsPerSide);
        let offset = screen * max(t * t * pixelRadius, f32(i + 1));
        for (var side = 0; side < 2; side++) {
            let s = vec2f(q) + 0.5 + select(-offset, offset, side == 0);
            let ds = distanceAt(s, size);
            if (ds == 0) { continue; }
            let v = u.cameraPosition + ds * viewDirection(s, size) - position;
            let len = length(v);
            let weight = saturate((falloffFrom + falloffRange - len) / falloffRange);
            let low = select(lowCos1, lowCos0, side == 0);
            let sampleCos = mix(low, dot(v / len, toCamera), weight);
            if (side == 0) { horizonCos0 = max(horizonCos0, sampleCos); }
            else { horizonCos1 = max(horizonCos1, sampleCos); }
        }
    }
    slice.h0 = slice.n + clamp(acos(clamp(horizonCos0, -1.0, 1.0)) - slice.n, -HALF_PI, HALF_PI);
    slice.h1 = slice.n + clamp(-acos(clamp(horizonCos1, -1.0, 1.0)) - slice.n, -HALF_PI, HALF_PI);
    return slice;
}

// Writes (visibility, distance, mirror visibility) at half size; distance 0 is the background.
@compute @workgroup_size(8, 8)
fn estimateOcclusion(@builtin(global_invocation_id) id: vec3u) {
    let q = id.xy;
    let size = textureDimensions(distances);
    if (q.x >= size.x || q.y >= size.y) { return; }
    let d = textureLoad(distances, q, 0).r;
    if (d == 0) {
        textureStore(estimated, q, vec4f(1, 0, 0, 0));
        return;
    }
    let direction = viewDirection(vec2f(q) + 0.5, size);
    let position = u.cameraPosition + d * direction;
    let toCamera = -direction;
    var normal = cross(slope(vec2i(q), vec2i(0, 1), position, d, size),
                       slope(vec2i(q), vec2i(1, 0), position, d, size));
    normal = select(toCamera, normalize(normal), dot(normal, normal) > 0);
    if (dot(normal, toCamera) < 0) { normal = -normal; }
    let viewDepth = d * dot(direction, u.forward);
    let pixelRadius = min(u.radius * 0.5 * f32(size.y) / (u.tanHalfFieldOfView * viewDepth), u.largestPixelRadius);
    if (pixelRadius < 1) {
        textureStore(estimated, q, vec4f(1, d, 1, 0));
        return;
    }
    // A var: WGSL indexes a let array only by a constant.
    var bayer = array<u32, 16>(0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
    let cell = (q.y & 3) * 4 + (q.x & 3);
    let spin = (f32(bayer[cell]) + 0.5) / 16;
    let jitter = (f32(bayer[15 - cell]) + 0.5) / 16;
    var visibility = 0.0;
    var open = 0.0;
    for (var i = 0; i < sliceCount; i++) {
        let phi = (f32(i) + spin) / f32(sliceCount) * PI;
        let slice = traceSlice(vec2f(cos(phi), sin(phi)), q, position, toCamera, normal, pixelRadius, jitter, size);
        if (slice.projectedLength < 1e-4) { continue; }
        let n = slice.n;
        let sinN = sin(n);
        let arc0 = (slice.cosNormal + 2 * slice.h0 * sinN - cos(2 * slice.h0 - n)) / 4;
        let arc1 = (slice.cosNormal + 2 * slice.h1 * sinN - cos(2 * slice.h1 - n)) / 4;
        visibility += slice.projectedLength * (arc0 + arc1);
        open += slice.projectedLength * (slice.cosNormal + n * sinN);
    }
    visibility = select(1.0, saturate(visibility / open), open > 0);

    let reflected = reflect(-toCamera, normal);
    let v = position - u.cameraPosition;
    let vf = dot(v, u.forward);
    let screen = vec2f(dot(reflected, u.right) * vf - dot(v, u.right) * dot(reflected, u.forward),
                       -(dot(reflected, u.up) * vf - dot(v, u.up) * dot(reflected, u.forward)));
    var mirror = 1.0;
    if (dot(screen, screen) > 1e-8) {
        let slice = traceSlice(normalize(screen), q, position, toCamera, normal, pixelRadius, jitter, size);
        let r = acos(clamp(dot(reflected, toCamera), -1.0, 1.0));
        mirror = saturate((min(r + mirrorCone, slice.h0) - max(r - mirrorCone, slice.h1)) / (2 * mirrorCone));
    }
    textureStore(estimated, q, vec4f(visibility, d, mirror, 0));
}

// The blur's own bindings, numbered apart from the estimate's (a second pipeline): one direction of the separable blur, over samples
// on the same surface.
@group(0) @binding(3) var blurInput: texture_2d<f32>;
@group(0) @binding(4) var blurOutput: texture_storage_2d<rgba16float, write>;
@group(0) @binding(5) var<uniform> blurStep: vec2i;

@compute @workgroup_size(8, 8)
fn blurOcclusion(@builtin(global_invocation_id) id: vec3u) {
    let q = vec2i(id.xy);
    let size = vec2i(textureDimensions(blurInput));
    if (q.x >= size.x || q.y >= size.y) { return; }
    let center = textureLoad(blurInput, q, 0);
    if (center.y == 0) {
        textureStore(blurOutput, q, center);
        return;
    }
    var sum = vec2f(0);
    var weights = 0.0;
    for (var k = -4; k <= 4; k++) {
        let s = q + k * blurStep;
        if (s.x < 0 || s.y < 0 || s.x >= size.x || s.y >= size.y) { continue; }
        let tap = textureLoad(blurInput, s, 0);
        let sameSurface = max(0.0, 1 - abs(tap.y - center.y) / (0.02 * center.y));  // 2%: chosen in Lepine
        let w = exp(-f32(k * k) / 8) * sameSurface;  // Gaussian, σ = 2 samples: chosen in Lepine
        sum += w * tap.xz;
        weights += w;
    }
    textureStore(blurOutput, q, vec4f(sum.x / weights, center.y, sum.y / weights, 0));
}

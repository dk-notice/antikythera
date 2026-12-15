// What the studio-lit pass needs from the ambient occlusion (step 75b): a port of
// Sources/Renderer/AmbientOcclusion.h, its uniforms and how a full-size fragment reads the
// half-size result. The comments explaining *why* are there. renderer.js puts this file in
// front of mesh.wgsl and occlusion-passes.wgsl.

// Twin of OcclusionUniforms in AmbientOcclusion.h and ScreenSpaceOcclusion.swift, laid out as
// Metal lays it out (a float3 takes 16 bytes), checked by `UniformLayoutTests`.
struct OcclusionUniforms {
    inverseViewProjection: mat4x4f,
    cameraPosition: vec3f,
    forward: vec3f,
    right: vec3f,
    up: vec3f,
    @align(16) tanHalfFieldOfView: f32,  // vertical
    radius: f32,                         // mm: how far a surface can occlude a point
    largestPixelRadius: f32,             // the slices' reach in half-size pixels at most
}

// How much of a fragment's studio light is left: its diffuse share and its specular share.
struct Occlusion {
    diffuse: f32,
    specular: f32,
}

// The occlusion at a full-size fragment at `pixel`, a point `p` facing `n`, from the half-size
// image of (visibility, distance, mirror visibility). With occlusion off the renderer binds a
// 1 × 1 image of background (distance 0), so every fragment is open.
fn occlusionAt(pixel: vec2f, p: vec3f, n: vec3f, roughness: f32, cameraPosition: vec3f,
               occlusion: texture_2d<f32>, targetSize: vec2f) -> Occlusion {
    let toCamera = cameraPosition - p;
    let d = length(toCamera);
    let halfSize = vec2i(textureDimensions(occlusion));
    let h = pixel * vec2f(halfSize) / targetSize - 0.5;
    let base = vec2i(floor(h));
    let f = h - floor(h);
    var sum = vec2f(0);
    var weights = 0.0;
    for (var i = 0; i < 4; i++) {
        let offset = vec2i(i & 1, i >> 1);
        let s = clamp(base + offset, vec2i(0), halfSize - 1);
        let tap = textureLoad(occlusion, s, 0);
        if (tap.y == 0) { continue; }
        let near = select(1 - f.x, f.x, offset.x != 0) * select(1 - f.y, f.y, offset.y != 0) + 1e-3;  // chosen in Lepine
        let w = near * max(0.0, 1 - abs(tap.y - d) / (0.02 * d));  // 2%: chosen in Lepine
        sum += w * tap.xz;
        weights += w;
    }
    let a = select(1.0, sum.x / weights, weights > 0);
    let mirror = select(1.0, sum.y / weights, weights > 0);
    let NoV = saturate(dot(n, toCamera / d));
    let rough = saturate(pow(NoV + a, exp2(-16 * roughness - 1)) - 1 + a);
    return Occlusion(a, mix(mirror, rough, saturate((roughness - 0.2) / 0.4)));  // chosen in Lepine
}

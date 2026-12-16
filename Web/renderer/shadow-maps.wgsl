// The shadow maps (step 75b): a port of Sources/Renderer/ShadowMaps.metal, each shadow light's
// view of the scene, depth only, one layer of a texture array per light, each drawn in a pass of
// its own. shadows.wgsl is put in front of this file by renderer.js. Without a cut the pass has
// no fragment stage; with one (step 78c), `shadowMapCutFragment` leaves the wedge out.

@group(0) @binding(0) var<uniform> shadows: ShadowUniforms;
@group(0) @binding(1) var<uniform> light: u32;  // which light's map, as Metal's buffer(3)
// The frame's uniforms (mesh.wgsl's `FrameUniforms`), only as far as the cut's planes, at the
// same offsets: Metal's buffer(1).
struct FrameCut {
    viewProjection: mat4x4f,
    cameraPosition: vec3f,
    @align(16) environmentTurn: f32,
    prefilteredLevels: f32,
    cutPoint: vec3f,
    cutAxis: vec3f,
    cutNormal0: vec3f,
    cutNormal1: vec3f,
}
@group(0) @binding(2) var<uniform> frame: FrameCut;
// The part's `DrawUniforms` (mesh.wgsl): only its first field is read here.
struct DrawModel {
    model: mat4x4f,
}
@group(1) @binding(0) var<uniform> draw: DrawModel;

struct ShadowMapVertex {
    @builtin(position) position: vec4f,
    @location(0) worldPosition: vec3f,
}

@vertex
fn shadowMapVertex(@location(0) position: vec3f) -> ShadowMapVertex {
    let world = draw.model * vec4f(position, 1);
    let m = shadows.lights[light].toMap * world;
    // Texture coordinates to clip space: v runs down the texture, y up the clip square.
    return ShadowMapVertex(vec4f(m.x * 2 - 1, 1 - m.y * 2, m.z, 1), world.xyz);
}

// With a cut (Cut.swift), what lies in the removed wedge casts no shadow, as it isn't drawn.
@fragment
fn shadowMapCutFragment(v: ShadowMapVertex) {
    let p = v.worldPosition;
    if (dot(p - frame.cutPoint, frame.cutNormal0) > 0 && dot(p - frame.cutPoint, frame.cutNormal1) > 0) { discard; }
}

// The shadow maps (step 75b): a port of Sources/Renderer/ShadowMaps.metal, each shadow light's
// view of the scene, depth only, one layer of a texture array per light, each drawn in a pass of
// its own. shadows.wgsl is put in front of this file by renderer.js. No cut yet (step 78), so
// `shadowMapCutFragment` is not ported, and the pass has no fragment stage.

@group(0) @binding(0) var<uniform> shadows: ShadowUniforms;
@group(0) @binding(1) var<uniform> light: u32;  // which light's map, as Metal's buffer(3)
// The part's `DrawUniforms` (mesh.wgsl): only its first field is read here.
struct DrawModel {
    model: mat4x4f,
}
@group(1) @binding(0) var<uniform> draw: DrawModel;

@vertex
fn shadowMapVertex(@location(0) position: vec3f) -> @builtin(position) vec4f {
    let world = draw.model * vec4f(position, 1);
    let m = shadows.lights[light].toMap * world;
    // Texture coordinates to clip space: v runs down the texture, y up the clip square.
    return vec4f(m.x * 2 - 1, 1 - m.y * 2, m.z, 1);
}

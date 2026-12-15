// Where a world direction lands in the equirectangular studio image, shared by the prefiltering
// (environment.wgsl) and the shading (mesh.wgsl), which must agree exactly: renderer.js puts this
// file in front of both. A port of Sources/Renderer/EnvironmentMapping.h (step 75a).
//
// The image's top row is straight up, +Y; its middle row the horizon. Longitude runs across from
// −Z; turning the studio about +Y is done by the caller (FrameUniforms.environmentTurn).

fn equirectFromDirection(d: vec3f) -> vec2f {
    let u = 0.5 + atan2(d.x, -d.z) / (2 * 3.14159265358979);
    let v = acos(clamp(d.y, -1.0, 1.0)) / 3.14159265358979;
    return vec2f(u, v);
}

fn directionFromEquirect(uv: vec2f) -> vec3f {
    let phi = (uv.x - 0.5) * 2 * 3.14159265358979;
    let theta = uv.y * 3.14159265358979;
    return vec3f(sin(theta) * sin(phi), cos(theta), -sin(theta) * cos(phi));
}

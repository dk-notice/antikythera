// The tone-mapping pass for the web (step 75a), a port of Shaders.metal's: one triangle covering
// the screen, Khronos PBR Neutral, blended over the background by how much of each pixel the
// parts cover. Supersampling's sum isn't ported: the web version draws one pass, as the window does.

struct ToneUniforms {
    exposure: f32,
    weight: f32,          // this pass's share of a supersampled picture; always 1 here
    background: vec3f,    // linear RGB, shown where nothing was drawn
}

@group(0) @binding(0) var scene: texture_2d<f32>;
@group(0) @binding(1) var<uniform> tone: ToneUniforms;

@vertex
fn screenVertex(@builtin(vertex_index) id: u32) -> @builtin(position) vec4f {
    let corner = vec2f(f32((id << 1u) & 2u), f32(id & 2u));
    return vec4f(corner * 2 - 1, 0, 1);
}

// Khronos PBR Neutral tone mapping (Khronos 3D Commerce, 2024).
fn pbrNeutral(input: vec3f) -> vec3f {
    let startCompression = 0.8 - 0.04;
    let desaturation = 0.15;
    var color = input;
    let x = min(color.r, min(color.g, color.b));
    let offset = select(0.04, x - 6.25 * x * x, x < 0.08);
    color -= offset;
    let peak = max(color.r, max(color.g, color.b));
    if (peak < startCompression) { return color; }
    let d = 1 - startCompression;
    let newPeak = 1 - d * d / (peak + d - startCompression);
    color *= newPeak / peak;
    let g = 1 - 1 / (desaturation * (peak - newPeak) + 1);
    return mix(color, vec3f(newPeak), g);
}

@fragment
fn toneMapFragment(@builtin(position) position: vec4f) -> @location(0) vec4f {
    let light = textureLoad(scene, vec2i(position.xy), 0);
    if (light.a <= 0) { return vec4f(tone.background * tone.weight, tone.weight); }
    let parts = pbrNeutral(max(light.rgb / light.a, vec3f(0)) * tone.exposure);
    return vec4f(mix(tone.background, parts, min(light.a, 1.0)) * tone.weight, tone.weight);
}

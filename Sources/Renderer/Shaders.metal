// Shaders for drawing meshes: physically based materials, finished as each part was made
// (Finishes.h, step 62), lit by the studio environment, drawn
// into a high-range image, then tone-mapped to the screen. Adapted from Lepine's studio-lit path.
//
// The materials follow Filament's standard model (google.github.io/filament/Filament.md.html):
// base color, metallic, roughness and reflectance; the light is image-based only, the
// environment prefiltered by Environment.metal. No part reflects another; nearby parts darken
// the studio's light by screen-space ambient occlusion (AmbientOcclusion.metal, step 59), and
// block its three brightest lights by shadow maps (CastShadows.h, step 60).
#include <metal_stdlib>
#include "EnvironmentMapping.h"
#include "MeshShading.h"
#include "AmbientOcclusion.h"
#include "CastShadows.h"
#include "Finishes.h"
using namespace metal;

vertex Fragment meshVertex(uint id [[vertex_id]],
                           const device MeshVertex *vertices [[buffer(0)]],
                           constant FrameUniforms &frame [[buffer(1)]],
                           constant DrawUniforms &draw [[buffer(2)]]) {
    MeshVertex v = vertices[id];
    float4 world = draw.model * float4(float3(v.position), 1);
    Fragment out;
    out.position = frame.viewProjection * world;
    out.worldPosition = world.xyz;
    out.normal = (draw.model * float4(float3(v.normal), 0)).xyz;
    out.objectPosition = float3(v.position);
    out.objectNormal = float3(v.normal);
    return out;
}

// The studio's light reflected from a surface at `p` facing `n`, in the scene's own units, with
// the roughness already filtered (`filteredRoughness`): its screen derivatives must be taken
// before any fragment of the quad is discarded or branches away. Diffuse and specular apart, so
// the ambient occlusion can darken each its own way.
struct StudioLight {
    float3 diffuse;
    float3 specular;
    // With cast shadows: the shadow lights' diffuse and specular light that reaches the surface,
    // already shadowed, and `diffuse` and `specular` are the rest of the studio's. Without, zero.
    float3 direct;
};

// The shadow lights' inputs, bound only to a pipeline that casts shadows (`ShadowMaps`).
struct ShadowInputs {
    constant ShadowUniforms *uniforms;
    constant float4 *irradianceTerms;   // nine per light, as `irradianceTerms` for the whole studio
    texture2d_array<float> prefiltered; // each light blurred as `prefiltered`, one slice each
    depth2d_array<float> maps;
};

static StudioLight studioLight(float4 position, float3 p, Surface surface, float roughness, constant FrameUniforms &frame,
                               constant float4 *irradianceTerms, texture2d<float> prefiltered,
                               texture2d<float> dfgTable, ShadowInputs shadows) {
    constexpr sampler environment(filter::linear, mip_filter::linear, s_address::repeat, t_address::clamp_to_edge);
    constexpr sampler table(filter::linear, address::clamp_to_edge);
    float3 n = surface.normal;
    float3 v = normalize(frame.cameraPosition - p);
    float NoV = max(dot(n, v), 1e-4);

    float3 r = specularDirection(n, v, surface, roughness);
    float3 f0 = specularColor(surface.baseColor, surface.metallic, surface.reflectance);
    float3 albedo = diffuseColor(surface.baseColor, surface.metallic);

    // Split-sum specular with Filament's energy compensation for light scattered more than once
    // among the microfacets, which keeps rough metals from going dark.
    // Level given: inside the studio light's branches WGSL refuses an implicit level (step 69).
    float2 dfg = dfgTable.sample(table, float2(NoV, roughness), level(0)).xy;
    float3 reflected = mix(dfg.xxx, dfg.yyy, f0);
    float3 energyCompensation = 1 + f0 * (1 / max(dfg.y, 1e-4) - 1);  // a zero entry would give infinity
    float lod = roughness * (frame.prefilteredLevels - 1);
    float3 specular = reflected * energyCompensation
        * prefiltered.sample(environment, equirectFromDirection(inStudio(r, frame.environmentTurn)), level(lod)).rgb;
    float3 facing = inStudio(n, frame.environmentTurn);
    float2 mirrored = equirectFromDirection(inStudio(r, frame.environmentTurn));  // bent by any grooves
    float3 diffuse = albedo * (1 - reflected) * irradiance(facing, irradianceTerms);
    StudioLight light{diffuse, specular, 0};
    if (castShadows) {
        // Each light's share, taken from the whole and given back as far as its map lets it
        // reach: in the open the sum is the whole studio's light, as without shadows.
        float turn = shadowTurn(position.xy, *shadows.uniforms);
        float3 shareDiffuse = 0, shareSpecular = 0;
        for (uint k = 0; k < SHADOW_LIGHT_COUNT; k++) {
            float3 d = albedo * (1 - reflected) * irradiance(facing, shadows.irradianceTerms + 9 * k);
            float3 s = reflected * energyCompensation * shadows.prefiltered.sample(environment, mirrored, k, level(lod)).rgb;
            shareDiffuse += d;
            shareSpecular += s;
            float2 lit = lightVisibility(shadows.uniforms->lights[k], *shadows.uniforms, shadows.maps, k, p, n, r,
                                         roughness * roughness, turn);
            light.direct += lit.x * d + lit.y * s;
        }
        light.diffuse = max(light.diffuse - shareDiffuse, 0.0);
        light.specular = max(light.specular - shareSpecular, 0.0);
    }
    return light;
}

// The studio's light at a fragment, darkened by the ambient occlusion read at its pixel. The
// shadow lights' light is left to their maps: the occlusion stands for the rest of the studio,
// the soft light from everywhere.
static float3 occludedLight(float4 position, float3 p, float3 normal, Surface surface, float roughness,
                            constant FrameUniforms &frame, constant float4 *irradianceTerms, texture2d<float> prefiltered,
                            texture2d<float> dfgTable, texture2d<float, access::read> occlusion, float2 targetSize,
                            ShadowInputs shadows) {
    StudioLight light = studioLight(position, p, surface, roughness, frame, irradianceTerms, prefiltered, dfgTable,
                                    shadows);
    Occlusion o = occlusionAt(position.xy, p, normalize(normal), roughness, frame.cameraPosition, occlusion, targetSize);
    return light.diffuse * pow(o.diffuse, surface.recess) + light.specular * pow(o.specular, surface.recess) + light.direct;
}

// Light in the scene's own units; alpha 1 marks a covered sample, so after the multisample
// resolve alpha is how much of the pixel the parts cover.
fragment float4 meshFragment(Fragment in [[stage_in]],
                             constant FrameUniforms &frame [[buffer(1)]],
                             constant DrawUniforms &draw [[buffer(2)]],
                             constant float4 *irradianceTerms [[buffer(3)]],
                             constant float2 &targetSize [[buffer(4)]],
                             texture2d<float> prefiltered [[texture(0)]],
                             texture2d<float> dfgTable [[texture(1)]],
                             texture2d<float, access::read> occlusion [[texture(2)]],
                             constant ShadowUniforms &shadowUniforms [[buffer(5), function_constant(castShadows)]],
                             constant float4 *lightIrradiance [[buffer(6), function_constant(castShadows)]],
                             texture2d_array<float> lightPrefiltered [[texture(3), function_constant(castShadows)]],
                             depth2d_array<float> shadowMaps [[texture(4), function_constant(castShadows)]]) {
    Surface surface = finishedSurface(draw, in.normal, in.objectPosition, in.objectNormal);
    float roughness = clampedRoughness(filteredRoughness(surface.roughness, normalize(in.normal)));
    return float4(occludedLight(in.position, in.worldPosition, in.normal, surface, roughness, frame, irradianceTerms,
                                prefiltered, dfgTable, occlusion, targetSize,
                                ShadowInputs{&shadowUniforms, lightIrradiance, lightPrefiltered, shadowMaps}), 1);
}

// The same with a cut (Cut.swift, step 19b), drawn with back faces not culled. What lies in the
// removed wedge is left out. A back face that is still seen must be seen through the cut, since
// every mesh is closed: it is drawn as the cut face, flat and hatched. It keeps its own depth: a
// part nearer the camera still hides it. (Drawn at the cut plane's depth instead, it came in
// front of parts between the plane and the camera.) Its hatching is laid out on the cut plane,
// where the ray from the camera crossed it, so it reads as a flat face in the cut.
fragment float4 meshCutFragment(Fragment in [[stage_in]], bool frontFacing [[front_facing]],
                                   constant FrameUniforms &frame [[buffer(1)]],
                                   constant DrawUniforms &draw [[buffer(2)]],
                                   constant float4 *irradianceTerms [[buffer(3)]],
                                   constant float2 &targetSize [[buffer(4)]],
                                   texture2d<float> prefiltered [[texture(0)]],
                                   texture2d<float> dfgTable [[texture(1)]],
                                   texture2d<float, access::read> occlusion [[texture(2)]],
                                   constant ShadowUniforms &shadowUniforms [[buffer(5), function_constant(castShadows)]],
                                   constant float4 *lightIrradiance [[buffer(6), function_constant(castShadows)]],
                                   texture2d_array<float> lightPrefiltered [[texture(3), function_constant(castShadows)]],
                                   depth2d_array<float> shadowMaps [[texture(4), function_constant(castShadows)]]) {
    // Everything that takes screen derivatives comes first, while every fragment of the 2×2
    // quad is still running: after a discard or a branch they are undefined.
    Surface surface = finishedSurface(draw, in.normal, in.objectPosition, in.objectNormal);
    float roughness = clampedRoughness(filteredRoughness(surface.roughness, normalize(in.normal)));
    float3 p = in.worldPosition;
    float3 n0 = frame.cutNormal0, n1 = frame.cutNormal1;
    // Where the ray last crossed a plane on the wedge's boundary before reaching this point.
    float3 eye = frame.cameraPosition, ray = p - eye;
    float3 q = p, normal = n0;
    float best = -1;
    for (int k = 0; k < 2; k++) {
        float3 n = k == 0 ? n0 : n1, other = k == 0 ? n1 : n0;
        float along = dot(ray, n);
        if (abs(along) < 1e-6) continue;
        float t = dot(frame.cutPoint - eye, n) / along;
        float3 crossing = eye + t * ray;
        if (t >= 0 && t <= 1.001 && t > best && dot(crossing - frame.cutPoint, other) >= -1e-3) {
            best = t;
            q = crossing;
            normal = n;
        }
    }
    // Hatching on the cut plane: lines `hatchSpacing` apart at the item's own angle.
    float3 across = cross(normal, frame.cutAxis);
    float u = dot(q - frame.cutPoint, frame.cutAxis), v = dot(q - frame.cutPoint, across);
    float c = (u * cos(draw.cutHatch) + v * sin(draw.cutHatch)) / frame.hatchSpacing;
    float w = max(fwidth(c), 1e-6);  // smoothstep is undefined when its two edges are equal

    if (dot(p - frame.cutPoint, n0) > 0 && dot(p - frame.cutPoint, n1) > 0) discard_fragment();
    if (frontFacing) {
        return float4(occludedLight(in.position, p, in.normal, surface, roughness, frame, irradianceTerms, prefiltered,
                                    dfgTable, occlusion, targetSize,
                                    ShadowInputs{&shadowUniforms, lightIrradiance, lightPrefiltered, shadowMaps}), 1);
    }

    // The lines smoothed over a pixel, and faded out as they close in: full strength down to
    // 5 pixels apart, gone at about 3.3.
    float d = min(fract(c), 1 - fract(c));
    const float halfWidth = 0.12;           // chosen (step 19b): of the spacing
    const float fadeFrom = 0.3, fadeOver = 0.1;  // chosen (step 19b): lines per pixel
    float line = 1 - smoothstep(halfWidth - w, halfWidth + w, d);
    float shown = saturate((fadeFrom - w) / fadeOver);
    float3 fill = draw.cutFill < 0.5 ? frame.cutFills[0] : frame.cutFills[1];
    return float4(mix(fill, frame.cutLine, line * shown), 1);
}

// The tone-mapping pass: one triangle covering the screen.
struct ScreenFragment {
    float4 position [[position]];
};

vertex ScreenFragment screenVertex(uint id [[vertex_id]]) {
    float2 corner = float2((id << 1) & 2, id & 2);
    ScreenFragment out;
    out.position = float4(corner * 2 - 1, 0, 1);
    return out;
}

struct ToneUniforms {
    float exposure;
    float weight;       // this pass's share of a supersampled picture (Supersampling.swift); 1 for one pass
    float3 background;  // linear RGB, shown where nothing was drawn
};

// Khronos PBR Neutral tone mapping (Khronos 3D Commerce, 2024): colors below about 0.76 pass
// unchanged, so base colors read as authored, and brighter ones roll off towards white instead
// of clipping.
static float3 pbrNeutral(float3 color) {
    const float startCompression = 0.8 - 0.04;
    const float desaturation = 0.15;
    float x = min(color.r, min(color.g, color.b));
    float offset = x < 0.08 ? x - 6.25 * x * x : 0.04;
    color -= offset;
    float peak = max(color.r, max(color.g, color.b));
    if (peak < startCompression) return color;
    const float d = 1 - startCompression;
    float newPeak = 1 - d * d / (peak + d - startCompression);
    color *= newPeak / peak;
    float g = 1 - 1 / (desaturation * (peak - newPeak) + 1);
    return mix(color, float3(newPeak), g);
}

// The resolved light holds each pixel's covered samples averaged with zeros for the uncovered
// ones, and alpha the share covered. The parts' own light is tone-mapped, then blended over the
// background by that share, so edges blend smoothly into the background (step 1).
fragment float4 toneMapFragment(ScreenFragment in [[stage_in]],
                                texture2d<float, access::read> scene [[texture(0)]],
                                constant ToneUniforms &tone [[buffer(0)]]) {
    float4 light = scene.read(uint2(in.position.xy));
    if (light.a <= 0) return float4(tone.background * tone.weight, tone.weight);
    float3 parts = pbrNeutral(max(light.rgb / light.a, 0.0) * tone.exposure);
    return float4(mix(tone.background, parts, min(light.a, 1.0)) * tone.weight, tone.weight);
}

// A supersampled picture's passes, tone-mapped and summed by blending (each weighted by its
// share), copied into the sRGB target. Averaged after tone mapping, so an edge between a bright
// highlight and the background blends as the eye sees it, not as the light adds up.
fragment float4 supersampledFragment(ScreenFragment in [[stage_in]],
                                     texture2d<float, access::read> sum [[texture(0)]]) {
    return float4(sum.read(uint2(in.position.xy)).rgb, 1);
}

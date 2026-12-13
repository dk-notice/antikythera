// The shadow maps (step 60, CastShadows.h): each shadow light's view of the scene, depth only,
// one slice of a texture array per light, each drawn in a pass of its own (WebGPU can't choose
// the slice in a vertex shader, so the web version can do the same).
#include <metal_stdlib>
#include "CastShadows.h"
#include "MeshShading.h"
using namespace metal;

struct ShadowMapVertex {
    float4 position [[position]];
    float3 worldPosition;
};

vertex ShadowMapVertex shadowMapVertex(uint id [[vertex_id]],
                                       const device MeshVertex *vertices [[buffer(0)]],
                                       constant ShadowUniforms &shadows [[buffer(1)]],
                                       constant DrawUniforms &draw [[buffer(2)]],
                                       constant uint &light [[buffer(3)]]) {
    float4 world = draw.model * float4(float3(vertices[id].position), 1);
    float4 m = shadows.lights[light].toMap * world;
    ShadowMapVertex out;
    // Texture coordinates to clip space: v runs down the texture, y up the clip square.
    out.position = float4(m.x * 2 - 1, 1 - m.y * 2, m.z, 1);
    out.worldPosition = world.xyz;
    return out;
}

// With a cut (Cut.swift), what lies in the removed wedge casts no shadow, as it isn't drawn.
fragment void shadowMapCutFragment(ShadowMapVertex in [[stage_in]], constant FrameUniforms &frame [[buffer(1)]]) {
    float3 p = in.worldPosition;
    if (dot(p - frame.cutPoint, frame.cutNormal0) > 0 && dot(p - frame.cutPoint, frame.cutNormal1) > 0) discard_fragment();
}

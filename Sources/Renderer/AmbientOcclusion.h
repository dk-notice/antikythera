// What the studio-lit passes (Shaders.metal) need from the ambient occlusion (AmbientOcclusion.metal,
// step 59): its uniforms, and how a full-size fragment reads the half-size result. Adapted from
// Lepine's AmbientOcclusion.metal (its step 13b-2).
#pragma once
#include <metal_stdlib>
#include "MeshShading.h"

// Twin of OcclusionUniforms in ScreenSpaceOcclusion.swift; field order and types must match.
struct OcclusionUniforms {
    // The distances pass's own view-projection, inverted (shifted when a supersampled pass is),
    // so each pixel's point is rebuilt exactly where it was drawn.
    metal::float4x4 inverseViewProjection;
    metal::float3 cameraPosition;
    metal::float3 forward;            // the camera's axes in the world
    metal::float3 right;
    metal::float3 up;
    float tanHalfFieldOfView;         // vertical
    float radius;                     // mm: how far a surface can occlude a point
    float largestPixelRadius;         // the slices' reach in half-size pixels at most
};

// How much of a fragment's studio light is left: its diffuse share and its specular share.
struct Occlusion {
    float diffuse;
    float specular;
};

// The occlusion at a full-size fragment at `pixel` (its position in the target), a point `p`
// facing `n`, from the half-size image of (visibility, distance, mirror visibility). The four
// half-size samples around the pixel are weighted by nearness and by how close their distance is
// to the fragment's own (a joint bilateral upsampling). Both images span the same view, so a
// point's place scales by their sizes' ratio (not quite 2 when a side is odd). With occlusion
// off the renderer binds a 1 × 1 image of background (distance 0), so every fragment is open.
static inline Occlusion occlusionAt(metal::float2 pixel, metal::float3 p, metal::float3 n, float roughness,
                                    metal::float3 cameraPosition, metal::texture2d<float, metal::access::read> occlusion,
                                    metal::float2 targetSize) {
    metal::float3 toCamera = cameraPosition - p;
    float d = metal::length(toCamera);
    metal::int2 halfSize = metal::int2(occlusion.get_width(), occlusion.get_height());
    metal::float2 h = pixel * metal::float2(halfSize) / targetSize - 0.5;
    metal::int2 base = metal::int2(metal::floor(h));
    metal::float2 f = h - metal::floor(h);
    metal::float2 sum = 0;
    float weights = 0;
    for (int i = 0; i < 4; i++) {
        metal::int2 offset = metal::int2(i & 1, i >> 1);
        metal::int2 s = metal::clamp(base + offset, metal::int2(0), halfSize - 1);
        metal::float4 tap = occlusion.read(metal::uint2(s));
        if (tap.y == 0) continue;
        float near = (offset.x ? f.x : 1 - f.x) * (offset.y ? f.y : 1 - f.y) + 1e-3;  // chosen in Lepine
        float w = near * metal::max(0.0, 1 - metal::abs(tap.y - d) / (0.02 * d));  // 2%: chosen in Lepine
        sum += w * tap.xz;
        weights += w;
    }
    // No sample on this surface (a part thinner than a half-size pixel): left open.
    float a = weights > 0 ? sum.x / weights : 1;
    float mirror = weights > 0 ? sum.y / weights : 1;
    float NoV = metal::saturate(metal::dot(n, toCamera / d));
    // Lagarde and de Rousiers ("Moving Frostbite to PBR", 2014): a rough surface's reflection
    // darkens about as its diffuse light does, keeping more when seen square on. A polished one
    // (roughness 0.2 and under) takes the open share of its mirror direction instead; between 0.2
    // and 0.6, a blend. Open (a = 1, mirror = 1), both are exactly 1, as without occlusion.
    float rough = metal::saturate(metal::pow(NoV + a, metal::exp2(-16 * roughness - 1)) - 1 + a);
    return Occlusion{a, metal::mix(mirror, rough, metal::saturate((roughness - 0.2) / 0.4))};  // chosen in Lepine
}

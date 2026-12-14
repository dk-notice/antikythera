// The mesh vertex layout, the per-frame and per-draw uniforms, and Filament's material rules
// (google.github.io/filament/Filament.md.html, "Parameterization"), used by Shaders.metal.
// Adapted from Lepine's, without its blued steel and ray tracing; finishes are in Finishes.h.
//
// The structs must match their Swift twins in FrameRenderer.swift field for field (float3 takes
// 16 bytes on both sides).
#pragma once
#include <metal_stdlib>

struct MeshVertex {
    metal::packed_float3 position;
    metal::packed_float3 normal;
};

struct FrameUniforms {
    metal::float4x4 viewProjection;
    metal::float3 cameraPosition;
    float environmentTurn;   // radians the studio is turned about +Y
    float prefilteredLevels; // mip levels in the blurred environment
    // The cut (Cut.swift), read only by the cutting pipeline.
    metal::float3 cutPoint;
    metal::float3 cutAxis;
    metal::float3 cutNormal0;
    metal::float3 cutNormal1;
    metal::float3 cutFills[2];   // linear RGB, over the exposure
    metal::float3 cutLine;       // linear RGB, over the exposure
    float hatchSpacing;          // millimeters
};

struct DrawUniforms {
    metal::float4x4 model;   // rotation and translation only, so it also turns normals
    metal::float3 baseColor; // linear RGB
    float metallic;
    float roughness;         // perceptual
    float reflectance;
    float cutHatch;          // the cut face's hatching angle from the cut's axis, radians
    float cutFill;           // which of the two cut fills, 0 or 1
    uint finish;             // a FinishKind (Finishes.h), finishPlain when finishes are off
    uint finishSeed;         // shifts the finish's pattern, part by part
    // Wood's boards in the part's frame (Finish.boards): the first boardCount of the four used.
    uint boardCount;
    metal::float3 boardMin[4];
    metal::float3 boardMax[4];
    metal::float3 boardGrain[4];  // along each board's longest side, unit length
    // Used bronze (Age.swift, step 63): the color rubbed edges show, and 1 if the part is worn.
    metal::float3 rubbedColor;
    uint worn;
};

struct Fragment {
    float4 position [[position]];
    metal::float3 worldPosition;
    metal::float3 normal;
    // In the part's own frame, where its finish is laid out (Finishes.h), so the marks turn with it.
    metal::float3 objectPosition;
    metal::float3 objectNormal;
};

// A world direction in the studio's own frame (the studio turned by `turn` about +Y).
static inline metal::float3 inStudio(metal::float3 d, float turn) {
    float c = metal::cos(turn), s = metal::sin(turn);
    return metal::float3(c * d.x - s * d.z, d.y, s * d.x + c * d.z);
}

// The diffuse light from the studio for a surface facing n, over π (StudioEnvironment.irradianceTerms).
static inline metal::float3 irradiance(metal::float3 n, constant float4 *t) {
    return metal::max(t[0].rgb + t[1].rgb * n.y + t[2].rgb * n.z + t[3].rgb * n.x
               + t[4].rgb * (n.x * n.y) + t[5].rgb * (n.y * n.z) + t[6].rgb * (3 * n.z * n.z - 1)
               + t[7].rgb * (n.x * n.z) + t[8].rgb * (n.x * n.x - n.y * n.y), 0.0);
}

// Filament's limit: below it a GGX highlight is too small to sample.
static inline float clampedRoughness(float perceptual) {
    return metal::clamp(perceptual, 0.045, 1.0);
}

// Geometric specular antialiasing: where the normal turns quickly across a pixel (a tooth's
// flank), the pixel covers many reflection directions, and the highlight of one of them makes it
// sparkle as the part moves. Widening the highlight by the normal's spread over the pixel calms
// it. Kaplanyan, Hill, Patney and Lefohn ("Filtering distributions of normals for shading
// antialiasing", HPG 2016) and Tokuyoshi and Kaplanyan (2019), in Filament's form with its
// defaults (screen-space variance 0.15, threshold 0.2). Flat faces keep their roughness exactly.
static inline float filteredRoughness(float perceptual, metal::float3 n) {
    metal::float3 du = metal::dfdx(n), dv = metal::dfdy(n);
    float variance = 0.15 * (metal::dot(du, du) + metal::dot(dv, dv));
    float kernelRoughness = metal::min(2 * variance, 0.2);
    float roughness = perceptual * perceptual;
    return metal::sqrt(metal::sqrt(metal::saturate(roughness * roughness + kernelRoughness)));
}

// Reflectance at normal incidence: from `reflectance` for a non-metal, the base color for a metal.
static inline metal::float3 specularColor(metal::float3 baseColor, float metallic, float reflectance) {
    return 0.16 * reflectance * reflectance * (1 - metallic) + baseColor * metallic;
}

// The diffuse color: none for a metal.
static inline metal::float3 diffuseColor(metal::float3 baseColor, float metallic) {
    return (1 - metallic) * baseColor;
}

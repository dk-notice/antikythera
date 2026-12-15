// Finishes (step 62, Finish.swift): the marks left by how each part was made, worked out per
// pixel from the point's place in the part's own frame, so they turn with the part, stay sharp at
// any zoom and need no image files. Plain integer hashing and arithmetic only, which WebGPU has
// too (CLAUDE.md, "Architecture").
//
// A finish changes the surface three ways, never its shape:
// - its normal, tilted a little (hammer dents);
// - its grooves: a direction along the surface and how strongly they stretch reflections across
//   them (anisotropy), drawn with Filament's bent normal, as in Lepine's finishes (step 7c-1 there);
// - its material: color, metalness, roughness (wood grain, stone veins, turning rings).
//
// Each mark fades out where it grows smaller than a few pixels, so a far view stays calm and a
// turning part doesn't shimmer. Every size and strength here is chosen: no source measures the
// marks on the mechanism, and the research says only how the parts were worked
// (docs/research.md, "Materials and workmanship").
#pragma once
#include <metal_stdlib>
#include "MeshShading.h"

// Twins of Finish.Kind's raw values (Finish.swift).
enum FinishKind : uint {
    finishPlain = 0,
    finishSheet = 1,
    finishScrapedSheet = 2,
    finishTurned = 3,
    finishFiled = 4,
    finishWood = 5,
    finishTurnedWood = 6,
    finishLapis = 7,
    finishTurquoise = 8,
};

// What the lighting reads of a surface: the material, as finished.
struct Surface {
    metal::float3 normal;     // world, unit length
    metal::float3 grooves;    // world, along the surface; any value when anisotropy is 0
    float anisotropy;         // 0 ... 1
    metal::float3 baseColor;  // linear RGB
    float metallic;
    float roughness;          // perceptual, before filtering
    float reflectance;
    // How strongly the ambient occlusion darkens this surface: its open share raised to this
    // power. 1 as the occlusion is; more for used bronze, whose recesses hold dirt and darker
    // tarnish (Age.swift, step 63).
    float recess;
};

// --- Hashing and noise --------------------------------------------------------------------------

// pcg3d, from Jarzynski and Olano, "Hash Functions for GPU Rendering" (JCGT 9(3), 2020): three
// well-mixed 32-bit numbers from three, in integer arithmetic only.
static inline metal::uint3 pcg3d(metal::uint3 v) {
    v = v * 1664525u + 1013904223u;
    v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
    v ^= v >> 16u;
    v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
    return v;
}

// Three numbers in 0 ... 1 for a lattice cell, different for every seed.
static inline metal::float3 cellRandom(metal::int3 cell, uint seed) {
    metal::uint3 h = pcg3d(metal::uint3(cell) + metal::uint3(seed, seed ^ 0x9e3779b9u, seed * 747796405u));
    return metal::float3(h >> 8u) / 16777216.0;
}

// Smooth value noise in 0 ... 1: random values on the integer lattice, blended with smoothstep.
static inline float valueNoise(metal::float3 p, uint seed) {
    metal::float3 cell = metal::floor(p), f = p - cell;
    metal::float3 s = f * f * (3 - 2 * f);
    metal::int3 c = metal::int3(cell);
    float v[8];
    for (int i = 0; i < 8; i++) v[i] = cellRandom(c + metal::int3(i & 1, (i >> 1) & 1, (i >> 2) & 1), seed).x;
    float x00 = metal::mix(v[0], v[1], s.x), x10 = metal::mix(v[2], v[3], s.x);
    float x01 = metal::mix(v[4], v[5], s.x), x11 = metal::mix(v[6], v[7], s.x);
    return metal::mix(metal::mix(x00, x10, s.y), metal::mix(x01, x11, s.y), s.z);
}

// A point turned off the lattice's axes (by about 37° and 25°), so noise read through it doesn't
// line up with them: value noise alone drew veins in boxy, axis-aligned steps (step 62).
static inline metal::float3 slanted(metal::float3 p) {
    const metal::float3x3 turn = metal::float3x3(metal::float3(0.80, 0.54, -0.26),
                                                 metal::float3(-0.60, 0.72, -0.35),
                                                 metal::float3(0.0, 0.43, 0.90));
    return turn * p;
}

// Small grains scattered through a stone: one at a random point of each lattice cell
// `spacing` across, kept in about half the cells. Returns 1 within `radius` of a grain, fading to
// 0 just outside. (Smooth noise above a threshold, the obvious way, almost never peaked where a
// surface cut it: step 62.)
static inline float fleckNear(metal::float3 p, float spacing, float radius, uint seed) {
    metal::float3 g = p / spacing;
    metal::int3 c = metal::int3(metal::floor(g));
    float nearest = 1e9;
    for (int i = 0; i < 27; i++) {
        metal::int3 k = c + metal::int3(i % 3 - 1, (i / 3) % 3 - 1, i / 9 - 1);
        metal::float3 r = cellRandom(k, seed);
        if (r.x > 0.5) continue;
        metal::float3 grain = metal::float3(k) + cellRandom(k, seed ^ 0x3c6ef372u);
        nearest = metal::min(nearest, metal::length(g - grain) * spacing);
    }
    return 1 - metal::smoothstep(radius * 0.8, radius * 1.2, nearest);
}

// How fully a mark of size `size` (millimeters) shows where a pixel covers `pixel` millimeters:
// fully from 4 pixels across, gone below 2.
static inline float shown(float size, float pixel) {
    return metal::saturate((size / metal::max(pixel, 1e-6) - 2) / 2);
}

// --- The marks ----------------------------------------------------------------------------------

// Planishing: the sheet smoothed with light, overlapping hammer blows [P1974 App. I, p.66], which
// leave it gently uneven: soft hollows about `spacing` across, with smaller ones between. The
// surface's height is smooth noise at two sizes; returns the normal's tilt in the face's plane,
// down its slope, about `tilt` radians where it is steepest.
static inline float planishedHeight(metal::float2 g, uint seed) {
    return valueNoise(metal::float3(g, 0.5), seed) + 0.4 * valueNoise(metal::float3(g * 2.3, 1.5), seed ^ 0x68e31da4u);
}

static inline metal::float2 dentTilt(metal::float2 p, float spacing, float tilt, uint seed) {
    metal::float2 g = p / spacing;
    const float h = 0.05;  // of a hollow: a finite difference small beside it
    float here = planishedHeight(g, seed);
    metal::float2 slope = metal::float2(planishedHeight(g + metal::float2(h, 0), seed) - here,
                                        planishedHeight(g + metal::float2(0, h), seed) - here) / h;
    return -slope * (tilt / 1.5);  // the noise's slope reaches about 1.5 a hollow
}

// Scraping: the planished plate trued with a scraper, stroke beside stroke one way across it, at
// an angle of its own. (Strokes whose direction wandered across the plate, or turned patch by
// patch, swung the reflections into ripples and tiles: step 62.) Returns the strokes' direction
// in the face's plane.
static inline metal::float2 scrapeStrokes(uint seed) {
    float angle = cellRandom(metal::int3(2, 7, 1), seed).x * 3.14159265;
    return metal::float2(metal::cos(angle), metal::sin(angle));
}

// Wood's grain: earlywood and latewood bands round a log's axis along `axis`, passing up to
// `offset` / 2 mm from the part's origin, set by the seed: a board sawn far from the log's
// heart shows long, slightly wavy stripes on its face; a knob turned near the heart of a branch,
// rings round its end.
// Returns how much latewood the point shows, 0 ... 1.
static inline float latewood(metal::float3 p, metal::float3 axis, float ringSpacing, float offset, float pixel,
                             uint seed) {
    metal::float3 r = cellRandom(metal::int3(7, 7, 7), seed);
    metal::float3 center = (r - 0.5) * offset;
    metal::float3 q = p - center;
    metal::float3 across = q - axis * metal::dot(q, axis);
    float along = metal::dot(q, axis);
    // The rings wander a little along the log and round it.
    float warp = 2.5 * ringSpacing * (valueNoise(across * 0.08 + axis * (along * 0.01), seed) - 0.5);
    float ring = (metal::length(across) + warp) / ringSpacing;
    float band = metal::smoothstep(0.55, 0.85, ring - metal::floor(ring));  // chosen: latewood, a third of a ring
    return band * shown(ringSpacing, pixel);
}

// --- Age ----------------------------------------------------------------------------------------

// Used bronze (Age.swift, step 63): years of handling on top of the toned color the part is
// given. Its toning is uneven, blotches darker and lighter where hands held it or it stayed dry
// (chosen: about 5 mm and 1.5 mm across, ±12 %); its edges and teeth, the sides along its axis
// where fingers and meshing teeth rub, show the brighter metal under the toning, unevenly
// (chosen: 35 to 75 % of the way to the new bronze), fading out over curved surfaces as they
// turn to face along the axis; and its recesses are darker, by the
// ambient occlusion taken squared (chosen). Drawn whether or not the finishes are, as age is
// the part's color, not a mark of how it was made.
static inline void wearSurface(thread Surface &s, constant DrawUniforms &draw, metal::float3 objectPosition,
                               metal::float3 objectNormal, float pixel) {
    uint seed = draw.finishSeed ^ 0x2545f491u;
    metal::float3 q = slanted(objectPosition);
    // Each size fades out on its own where it grows smaller than a few pixels, so a far view
    // doesn't sparkle (as every finish's mark does).
    float blotch = ((valueNoise(q / 5.0, seed) - 0.5) * shown(5.0, pixel)
                    + 0.5 * (valueNoise(q / 1.5, seed ^ 0x1b873593u) - 0.5) * shown(1.5, pixel)) / 1.5;
    s.baseColor = metal::saturate(s.baseColor * (1 + 0.24 * blotch));
    // How much a surface is a side: faded in between |z| 0.65 and 0.35 (chosen), not switched at
    // 0.5, or a curved part (the crank's fluted knob) shows a hard, wavy edge where it crosses.
    float side = 1 - metal::smoothstep(0.35, 0.65, metal::abs(metal::normalize(objectNormal).z));
    float rub = side * (0.55 + 0.4 * (valueNoise(objectPosition / 2.0, seed ^ 0x85ebca6bu) - 0.5) * shown(2.0, pixel));
    s.baseColor = metal::mix(s.baseColor, draw.rubbedColor, rub);
    s.roughness -= 0.1 * rub;
    s.recess = 2;
}

// --- The finish ---------------------------------------------------------------------------------

// The surface at a fragment, as finished. Takes screen derivatives (fwidth), so it runs before
// any fragment of the quad is discarded or branches away.
static inline Surface finishedSurface(constant DrawUniforms &draw, metal::float3 worldNormal,
                                      metal::float3 objectPosition, metal::float3 objectNormal) {
    Surface s;
    s.normal = metal::normalize(worldNormal);
    s.grooves = 0;
    s.anisotropy = 0;
    s.baseColor = draw.baseColor;
    s.metallic = draw.metallic;
    s.roughness = draw.roughness;
    s.reflectance = draw.reflectance;
    s.recess = 1;
    // Millimeters a pixel covers on the part, along its longer side. (The length of fwidth, the
    // obvious measure, adds both sides and all three axes: about twice as much, which hid marks
    // still several pixels across.)
    float pixel = metal::max(metal::length(metal::dfdx(objectPosition)), metal::length(metal::dfdy(objectPosition)));
    if (draw.worn != 0) wearSurface(s, draw, objectPosition, objectNormal, pixel);
    if (draw.finish == finishPlain) {
        s.roughness = metal::saturate(s.roughness);
        return s;
    }

    uint seed = draw.finishSeed;
    metal::float3 on = metal::normalize(objectNormal);
    bool face = metal::abs(on.z) > 0.99;  // a flat face, across the part's axis
    bool side = metal::abs(on.z) < 0.5;   // an edge or side, along the axis
    // Round the axis, in the part's frame: a side's direction of turning.
    metal::float3 round = metal::cross(metal::float3(0, 0, 1), on);
    round = metal::length(round) > 1e-4 ? metal::normalize(round) : metal::float3(1, 0, 0);
    metal::float3 grooves = 0;   // in the part's frame
    float anisotropy = 0;
    metal::float2 tilt = 0;      // the normal's tilt in a face's plane

    // No two parts came out quite alike: a slightly different color and polish each
    // (chosen: ±3 % brightness, ±0.03 roughness).
    metal::float3 own = cellRandom(metal::int3(3, 1, 4), seed);
    if (draw.metallic > 0.5) {
        s.baseColor = metal::saturate(s.baseColor * (0.97 + 0.06 * own.x));
        s.roughness += 0.06 * (own.y - 0.5);
    }

    switch (draw.finish) {
        case finishSheet:
        case finishScrapedSheet: {
            bool scraped = draw.finish == finishScrapedSheet;
            if (face) {
                // A different pattern on each face of the sheet.
                uint faceSeed = on.z > 0 ? seed : seed ^ 0x5bd1e995u;
                const float dentSpacing = 6.0;  // chosen: mm between blows
                // chosen: radians at a dish's rim; the gears' faces polished after, so fainter
                float dentDepth = scraped ? 0.012 : 0.005;
                tilt = dentTilt(objectPosition.xy, dentSpacing, dentDepth, faceSeed) * shown(dentSpacing, pixel);
                if (scraped) {
                    grooves = metal::float3(scrapeStrokes(faceSeed), 0);
                    anisotropy = 0.15;  // chosen: faint beside a turned part's 0.45
                }
            } else if (side) {
                // Filed edges and teeth: strokes across the sheet's thickness, their slant
                // wandering a little along the edge, as by hand (chosen: over about 2 mm, up to
                // about 20°). A slant drawn block by block drew a checkerboard (step 62).
                float slant = valueNoise(objectPosition / 2.0, seed) - 0.5;
                grooves = metal::normalize(metal::float3(0, 0, 1) + 0.7 * slant * round);
                anisotropy = 0.35;  // chosen (step 62)
            }
            break;
        }
        case finishTurned: {
            if (side) {
                // Turned while filed between centers [V2019-MT §3.1]: grooves round the axis, and
                // faint rings along it where the tool's pressure varied (chosen: 0.3 mm apart).
                grooves = round;
                anisotropy = 0.45;  // chosen (step 62)
                float ring = valueNoise(metal::float3(objectPosition.z / 0.3, 0.5, 0.5), seed);
                s.roughness += 0.12 * (ring - 0.5) * shown(0.3, pixel);
            } else if (face) {
                // An end: circles round the center, fading out where they grow too small.
                float r = metal::length(objectPosition.xy);
                grooves = r > 0 ? metal::float3(-objectPosition.y, objectPosition.x, 0) / r : metal::float3(1, 0, 0);
                anisotropy = 0.45 * metal::smoothstep(0.0, 0.3, r);  // chosen (step 62)
            }
            break;
        }
        case finishFiled: {
            if (side) {
                grooves = metal::float3(0, 0, 1);
                anisotropy = 0.5;  // chosen (step 62)
            }
            break;
        }
        case finishWood:
        case finishTurnedWood: {
            // A board's grain runs along it, the same on all its faces, so the stripes carry round
            // its edges as on sawn wood: the board the point lies in gives it (Finish.boards).
            // Without one, along x, or up on faces looking along x. The knob was turned along its
            // grain (z).
            bool knob = draw.finish == finishTurnedWood;
            metal::float3 axis = metal::abs(on.x) > 0.7 ? metal::float3(0, 1, 0) : metal::float3(1, 0, 0);
            if (knob) axis = metal::float3(0, 0, 1);
            // The board the point is deepest in: the least of how far it lies outside each box
            // (negative inside), so a point on the face where two boards touch takes either, not
            // neither. Each board its own piece of the log, so its stripes differ from its neighbor's.
            float nearest = 0.5;  // chosen: mm a point may lie outside a board, for rounding
            for (uint i = 0; i < metal::min(draw.boardCount, 4u); i++) {
                metal::float3 outside = metal::max(draw.boardMin[i] - objectPosition, objectPosition - draw.boardMax[i]);
                float distance = metal::max(outside.x, metal::max(outside.y, outside.z));
                if (distance < nearest) {
                    nearest = distance;
                    axis = draw.boardGrain[i];
                    seed = draw.finishSeed ^ (0x27d4eb2du * (i + 1));
                }
            }
            float spacing = knob ? 0.6 : 1.8;  // chosen: mm between rings; the knob's wood is close-grained
            float late = latewood(objectPosition, axis, spacing, knob ? 4 : 120, pixel, seed);  // chosen
            float darker = knob ? 0.12 : 0.30;  // chosen: how much darker latewood is
            // Fine streaks along the grain, the pores' lines (chosen: 0.25 mm across).
            metal::float3 q = objectPosition;
            metal::float3 across = q - axis * metal::dot(q, axis);
            float streak = valueNoise(metal::float3(across / 0.25 + metal::dot(q, axis) * axis / 15), seed ^ 0xabcdu);
            float streaks = (knob ? 0.03 : 0.10) * (streak - 0.5) * shown(0.25, pixel);
            s.baseColor = metal::saturate(s.baseColor * (1 - darker * late + streaks));
            // Oiled: smoother than bare wood, and the latewood smoother still.
            s.roughness = draw.roughness - 0.15 - 0.05 * late;  // chosen (step 62)
            break;
        }
        case finishLapis: {
            // Pyrite in lapis lazuli: small gold-colored flecks (chosen: about 0.25 mm across,
            // scattered 0.7 mm apart; smaller ones were under a pixel at the usual views), and the
            // blue a little uneven.
            float fleck = fleckNear(objectPosition, 0.7, 0.12, seed);
            float tone = valueNoise(objectPosition / 0.8, seed ^ 0x1234u);
            s.baseColor = metal::saturate(s.baseColor * (0.85 + 0.3 * tone));  // chosen: ±15 %
            float gold = fleck * shown(0.25, pixel);
            s.baseColor = metal::mix(s.baseColor, metal::float3(1.0, 0.56, 0.11), gold);  // gold, sRGB (1.00, 0.78, 0.36)
            s.metallic = metal::mix(s.metallic, 1.0, gold);
            s.roughness = metal::mix(s.roughness, 0.3, gold);
            break;
        }
        case finishTurquoise: {
            // Turquoise's matrix: thin dark veins where a noise crosses its middle (chosen: cells
            // about 0.6 mm), and the blue-green a little uneven.
            float web = (valueNoise(slanted(objectPosition) / 0.6, seed)
                         + 0.5 * valueNoise(slanted(slanted(objectPosition)) / 0.25, seed ^ 0x51ed27u)) / 1.5;
            float vein = metal::abs(web - 0.5);
            float tone = valueNoise(objectPosition / 1.0, seed ^ 0x1234u);
            s.baseColor = metal::saturate(s.baseColor * (0.9 + 0.2 * tone));  // chosen: ±10 %
            float matrix = (1 - metal::smoothstep(0.02, 0.05, vein)) * shown(0.3, pixel);  // chosen: vein width
            s.baseColor = metal::mix(s.baseColor, metal::float3(0.07, 0.04, 0.02), matrix);  // sRGB (0.30, 0.22, 0.14)
            s.roughness = metal::mix(s.roughness, 0.5, matrix);
            break;
        }
        default: break;
    }
    s.roughness = metal::saturate(s.roughness);

    if (metal::any(tilt != 0)) {
        // The noise's tilt added in the face's plane to its own normal (±z): on the front face a
        // hollow, on the back the same field raised. Random either way, so left as it is.
        metal::float3 tilted = metal::normalize(on + metal::float3(tilt, 0));
        s.normal = metal::normalize((draw.model * metal::float4(tilted, 0)).xyz);
    }
    if (anisotropy > 0) {
        metal::float3 world = (draw.model * metal::float4(grooves, 0)).xyz;
        world -= s.normal * metal::dot(world, s.normal);
        float length = metal::length(world);
        if (length > 1e-4) {
            s.grooves = world / length;
            s.anisotropy = anisotropy;
        }
    }
    return s;
}

// The direction the studio is read along for the specular part. A plain surface: the mirror
// direction. A grooved one: Filament's bent normal for anisotropic image-based light
// (google.github.io/filament/Filament.md.html, "Anisotropic specular BRDF", after McAuley), the
// normal tilted across the grooves towards the viewer, so the reflection slides along the
// stretched highlight. Copied from Lepine (MeshShading.h, step 7c-1 there).
static inline metal::float3 specularDirection(metal::float3 n, metal::float3 v, Surface s, float roughness) {
    if (s.anisotropy <= 0) return metal::reflect(-v, n);
    metal::float3 anisotropicTangent = metal::cross(s.grooves, v);
    metal::float3 anisotropicNormal = metal::cross(anisotropicTangent, s.grooves);
    float bend = s.anisotropy * metal::saturate(5 * roughness);
    metal::float3 bent = metal::normalize(metal::mix(n, anisotropicNormal, bend));
    return metal::reflect(-v, bent);
}

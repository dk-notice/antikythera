// Edge smoothing for the web when the lit pass draws without multisampling (step 76f): Safari
// shades every sample of a multisampled pass (WebKit bug 326660), so there it draws one sample a
// pixel and this pass smooths the edges afterwards. Web only: the Mac keeps its 4× multisampling,
// so this has no Metal twin.
//
// FXAA 3.11's "quality" algorithm (Timothy Lottes, NVIDIA, 2011), as walked through by Simon
// Rodriguez ("Implementing FXAA", 2014): find where the brightness jumps, tell a horizontal edge
// from a vertical one, follow the edge both ways to its ends, and blend the pixel across the edge
// by how near it is to the nearer end; then soften single-pixel specks. It reads the tone-mapped
// picture (an sRGB texture, so samples come back linear and blend in linear light) and writes the
// screen's.

@group(0) @binding(0) var image: texture_2d<f32>;
@group(0) @binding(1) var linearSampler: sampler;

// Lottes's defaults for the quality preset 12; the search's step lengths are his preset's too.
const EDGE_THRESHOLD_MIN = 0.0312;  // darker jumps than this are left alone
const EDGE_THRESHOLD_MAX = 0.125;   // as a share of the brightest neighbor
const SUBPIXEL_QUALITY = 0.25;      // how much single-pixel specks are softened
const STEPS = 12;
const STEP_LENGTH = array<f32, 12>(1.0, 1.0, 1.0, 1.0, 1.0, 1.5, 2.0, 2.0, 2.0, 2.0, 4.0, 8.0);

@vertex
fn screenVertex(@builtin(vertex_index) id: u32) -> @builtin(position) vec4f {
    let corner = vec2f(f32((id << 1u) & 2u), f32(id & 2u));
    return vec4f(corner * 2 - 1, 0, 1);
}

// Perceived brightness: the square root stands in for the sRGB curve, as FXAA expects gamma-space luma.
fn luma(color: vec3f) -> f32 {
    return sqrt(dot(color, vec3f(0.299, 0.587, 0.114)));
}

fn lumaAt(pixel: vec2i, dx: i32, dy: i32) -> f32 {
    let last = vec2i(textureDimensions(image)) - 1;
    return luma(textureLoad(image, clamp(pixel + vec2i(dx, dy), vec2i(0), last), 0).rgb);
}

fn lumaSampled(uv: vec2f) -> f32 {
    return luma(textureSampleLevel(image, linearSampler, uv, 0).rgb);
}

@fragment
fn fxaaFragment(@builtin(position) position: vec4f) -> @location(0) vec4f {
    let texel = 1 / vec2f(textureDimensions(image));
    let uv = position.xy * texel;
    let pixel = vec2i(position.xy);
    let center = textureLoad(image, pixel, 0);

    // y grows downwards: north is the row above.
    let lC = luma(center.rgb);
    let lN = lumaAt(pixel, 0, -1);
    let lS = lumaAt(pixel, 0, 1);
    let lE = lumaAt(pixel, 1, 0);
    let lW = lumaAt(pixel, -1, 0);
    let lMin = min(lC, min(min(lN, lS), min(lE, lW)));
    let lMax = max(lC, max(max(lN, lS), max(lE, lW)));
    let range = lMax - lMin;
    if (range < max(EDGE_THRESHOLD_MIN, lMax * EDGE_THRESHOLD_MAX)) { return center; }

    let lNW = lumaAt(pixel, -1, -1);
    let lNE = lumaAt(pixel, 1, -1);
    let lSW = lumaAt(pixel, -1, 1);
    let lSE = lumaAt(pixel, 1, 1);
    let lNS = lN + lS;
    let lEW = lE + lW;
    let lWestCorners = lNW + lSW;
    let lEastCorners = lNE + lSE;
    let lNorthCorners = lNW + lNE;
    let lSouthCorners = lSW + lSE;

    // A horizontal edge changes brightness from row to row.
    let acrossRows = abs(-2 * lW + lWestCorners) + 2 * abs(-2 * lC + lNS) + abs(-2 * lE + lEastCorners);
    let acrossColumns = abs(-2 * lN + lNorthCorners) + 2 * abs(-2 * lC + lEW) + abs(-2 * lS + lSouthCorners);
    let horizontal = acrossRows >= acrossColumns;

    // Which side of the pixel the edge is on: the neighbor with the steeper change.
    let l1 = select(lW, lN, horizontal);
    let l2 = select(lE, lS, horizontal);
    let gradient1 = l1 - lC;
    let gradient2 = l2 - lC;
    let side1 = abs(gradient1) >= abs(gradient2);
    let gradientScaled = 0.25 * max(abs(gradient1), abs(gradient2));
    var stepAcross = select(texel.x, texel.y, horizontal);
    var lLocalAverage = 0.5 * (l2 + lC);
    if (side1) {
        stepAcross = -stepAcross;
        lLocalAverage = 0.5 * (l1 + lC);
    }

    // Follow the edge both ways from halfway between the pixel and its neighbor, until the
    // brightness there leaves the edge's.
    var onEdge = uv;
    if (horizontal) { onEdge.y += 0.5 * stepAcross; } else { onEdge.x += 0.5 * stepAcross; }
    let along = select(vec2f(0, texel.y), vec2f(texel.x, 0), horizontal);
    var uv1 = onEdge - along;
    var uv2 = onEdge + along;
    var lEnd1 = 0.0;
    var lEnd2 = 0.0;
    var reached1 = false;
    var reached2 = false;
    for (var i = 1; i < STEPS; i++) {
        if (!reached1) { lEnd1 = lumaSampled(uv1) - lLocalAverage; }
        if (!reached2) { lEnd2 = lumaSampled(uv2) - lLocalAverage; }
        reached1 = abs(lEnd1) >= gradientScaled;
        reached2 = abs(lEnd2) >= gradientScaled;
        if (reached1 && reached2) { break; }
        if (!reached1) { uv1 -= along * STEP_LENGTH[i]; }
        if (!reached2) { uv2 += along * STEP_LENGTH[i]; }
    }

    // How far the pixel is from the nearer end, as a share of the edge's length: a pixel near an
    // end of a stair step is blended most.
    let distance1 = select(uv.y - uv1.y, uv.x - uv1.x, horizontal);
    let distance2 = select(uv2.y - uv.y, uv2.x - uv.x, horizontal);
    let nearer1 = distance1 < distance2;
    let pixelOffset = 0.5 - min(distance1, distance2) / (distance1 + distance2);
    // Blend only if the nearer end's brightness runs the way the pixel's does.
    let centerDarker = lC < lLocalAverage;
    let endsAgree = (select(lEnd2, lEnd1, nearer1) < 0) != centerDarker;
    var offset = select(0.0, pixelOffset, endsAgree);

    // Single-pixel specks: blend by how far the pixel stands out from its neighborhood.
    let lAverage = (2 * (lNS + lEW) + lWestCorners + lEastCorners) / 12;
    let standsOut = clamp(abs(lAverage - lC) / range, 0, 1);
    let smoothed = (-2 * standsOut + 3) * standsOut * standsOut;
    offset = max(offset, smoothed * smoothed * SUBPIXEL_QUALITY);

    var blended = uv;
    if (horizontal) { blended.y += offset * stepAcross; } else { blended.x += offset * stepAcross; }
    return textureSampleLevel(image, linearSampler, blended, 0);
}

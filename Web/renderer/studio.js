// The studio light for the web renderer (step 75a): the photographed studio the Mac lights the
// mechanism with ("Studio Small 09", Sergej Majboroda, Poly Haven, CC0; ASSETS.md), read from
// the same `studio_small_09_2k.hdr`, made ready as the Mac's `StudioEnvironment` makes it. The
// GPU's half of it (blurring for each roughness, the DFG table) is in environment.wgsl.
//
// Everything here runs on the CPU once, when the page loads: decoding the file, its mip levels
// (each texel the mean of four, as Metal's `generateMipmaps` makes them) and the diffuse light's
// nine terms.

// Radiance's RGBE format (Greg Ward, "Real Pixels", Graphics Gems II, 1991): a text header, a
// "-Y <height> +X <width>" line, then each scanline as four bytes a pixel, red, green and blue
// mantissas sharing one exponent, each channel run-length coded on its own ("new-style" RLE).
// Our own decoder, accepted as the fonts' reader is (`CLAUDE.md`, "Exposure"): it reads only the
// file shipped with the site, never one a user gives. Only what that file uses is read: a
// header naming 32-bit_rle_rgbe, top-to-bottom rows and RLE scanlines; anything else is refused,
// and every count is checked against the bytes left, so a damaged file can't read past them.
//
// Returns { width, height, pixels }: RGBA half floats (alpha 1), linear RGB, top row straight up,
// each value mantissa · 2^(exponent − 136), as Apple's ImageIO decodes it for the Mac: all 6.3
// million values of this file came out equal (step 75a). Half floats lose nothing for this file
// (`StudioImage` in Sources/Renderer/StudioEnvironment.swift says why).
export function decodeRadiance(buffer) {
    const bytes = new Uint8Array(buffer);
    let at = 0;
    function line() {
        let text = '';
        while (at < bytes.length && bytes[at] !== 10) text += String.fromCharCode(bytes[at++]);
        if (at >= bytes.length) throw new Error('studio image: header not ended');
        at++;
        return text;
    }
    if (!line().startsWith('#?')) throw new Error('studio image: not a Radiance file');
    let format = '';
    for (let text = line(); text !== ''; text = line()) {
        if (text.startsWith('FORMAT=')) format = text.slice(7);
    }
    if (format !== '32-bit_rle_rgbe') throw new Error(`studio image: format ${format || 'not given'}`);
    const size = /^-Y (\d+) \+X (\d+)$/.exec(line());
    if (!size) throw new Error('studio image: rows must run top to bottom');
    const height = Number(size[1]), width = Number(size[2]);
    if (width < 8 || width > 32767 || height < 1 || height > 32767) throw new Error(`studio image: ${width} × ${height}`);

    const pixels = new Float16Array(width * height * 4);
    const scan = new Uint8Array(width * 4);
    for (let y = 0; y < height; y++) {
        if (at + 4 > bytes.length || bytes[at] !== 2 || bytes[at + 1] !== 2 || (bytes[at + 2] << 8 | bytes[at + 3]) !== width) {
            throw new Error(`studio image: row ${y} isn't run-length coded`);
        }
        at += 4;
        for (let channel = 0; channel < 4; channel++) {
            for (let x = 0; x < width;) {
                if (at >= bytes.length) throw new Error('studio image: ends early');
                let count = bytes[at++];
                const run = count > 128;
                if (run) count -= 128;
                if (count === 0 || x + count > width || at + (run ? 1 : count) > bytes.length) {
                    throw new Error(`studio image: bad run in row ${y}`);
                }
                for (let k = 0; k < count; k++) scan[4 * (x + k) + channel] = run ? bytes[at] : bytes[at + k];
                at += run ? 1 : count;
                x += count;
            }
        }
        for (let x = 0; x < width; x++) {
            const e = scan[4 * x + 3], scale = e === 0 ? 0 : 2 ** (e - 136);
            const p = 4 * (y * width + x);
            pixels[p] = scan[4 * x] * scale;
            pixels[p + 1] = scan[4 * x + 1] * scale;
            pixels[p + 2] = scan[4 * x + 2] * scale;
            pixels[p + 3] = 1;
        }
    }
    return { width, height, pixels };
}

// Every mip level of an RGBA half-float image, level 0 first, down to 1 × 1: each texel the mean
// of the four below it, rounded to half floats, as the Mac's GPU fills them. WebGPU has no
// `generateMipmaps`, and the diffuse light below reads level 3 on the CPU anyway.
export function mipLevels(image) {
    const levels = [image];
    for (let { width, height, pixels } = image; width > 1 || height > 1;) {
        const w = Math.max(width >> 1, 1), h = Math.max(height >> 1, 1);
        const next = new Float16Array(w * h * 4);
        for (let y = 0; y < h; y++) {
            const y0 = Math.min(2 * y, height - 1), y1 = Math.min(2 * y + 1, height - 1);
            for (let x = 0; x < w; x++) {
                const x0 = Math.min(2 * x, width - 1), x1 = Math.min(2 * x + 1, width - 1);
                for (let c = 0; c < 4; c++) {
                    next[4 * (y * w + x) + c] = (pixels[4 * (y0 * width + x0) + c] + pixels[4 * (y0 * width + x1) + c]
                        + pixels[4 * (y1 * width + x0) + c] + pixels[4 * (y1 * width + x1) + c]) / 4;
                }
            }
        }
        levels.push({ width: w, height: h, pixels: next });
        ({ width, height, pixels } = levels[levels.length - 1]);
    }
    return levels;
}

// The level the diffuse light is summed from: 256 × 128, each texel the mean of 8 × 8, so no
// lamp is missed (`StudioEnvironment.irradianceLevel`).
export const IRRADIANCE_LEVEL = 3;

// The nine spherical-harmonic terms of the studio's diffuse light, over π, each holding its basis
// constant, so the shader sums t0 + t1·y + t2·z + t3·x + t4·xy + t5·yz + t6·(3z²−1) + t7·xz +
// t8·(x²−y²) (Ramamoorthi and Hanrahan, 2001). A copy of `StudioEnvironment.irradianceTerms`,
// summed in doubles as there. Returns 36 floats, four a term (the fourth 0), for a uniform buffer.
export function irradianceTerms({ width, height, pixels }) {
    const sums = Array.from({ length: 9 }, () => [0, 0, 0]);
    for (let row = 0; row < height; row++) {
        const theta = (row + 0.5) / height * Math.PI;
        // Each pixel's share of the sphere: smaller towards the poles.
        const solidAngle = (2 * Math.PI / width) * (Math.PI / height) * Math.sin(theta);
        for (let column = 0; column < width; column++) {
            const phi = ((column + 0.5) / width - 0.5) * 2 * Math.PI;
            // As directionFromEquirect in environment.wgsl.
            const x = Math.sin(theta) * Math.sin(phi), y = Math.cos(theta), z = -Math.sin(theta) * Math.cos(phi);
            const basis = [1, y, z, x, x * y, y * z, 3 * z * z - 1, x * z, x * x - y * y];
            const i = 4 * (row * width + column);
            for (let c = 0; c < 3; c++) {
                const light = pixels[i + c] * solidAngle;
                for (let k = 0; k < 9; k++) sums[k][c] += light * basis[k];
            }
        }
    }
    return termsFromSums(sums);
}

// The same terms from single directions and their light (light times solid angle): one shadow
// light's share (shadow-lights.js), as `StudioEnvironment.irradianceTerms(of:)`. `samples` holds
// { direction: [x, y, z], light: [r, g, b] }.
export function irradianceTermsOf(samples) {
    const sums = Array.from({ length: 9 }, () => [0, 0, 0]);
    for (const { direction: [x, y, z], light } of samples) {
        const basis = [1, y, z, x, x * y, y * z, 3 * z * z - 1, x * z, x * x - y * y];
        for (let c = 0; c < 3; c++) for (let k = 0; k < 9; k++) sums[k][c] += light[c] * basis[k];
    }
    return termsFromSums(sums);
}

function termsFromSums(sums) {
    // Basis constants squared (one for projecting, one for evaluating) times the cosine lobe's
    // weight per band (π, 2π/3, π/4), over π.
    const c0 = 0.282095, c1 = 0.488603, c2 = 1.092548, c3 = 0.315392, c4 = 0.546274;
    const weights = [c0 * c0, c1 * c1 * 2 / 3, c1 * c1 * 2 / 3, c1 * c1 * 2 / 3,
                     c2 * c2 / 4, c2 * c2 / 4, c3 * c3 / 4, c2 * c2 / 4, c4 * c4 / 4];
    const terms = new Float32Array(36);
    sums.forEach((sum, k) => sum.forEach((s, c) => { terms[4 * k + c] = s * weights[k]; }));
    return terms;
}

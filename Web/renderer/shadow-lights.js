// The studio's lights that cast shadows (step 75b): its large softbox and two small lamps, split
// off from the rest of its light so shadow maps can block them. A port of
// Sources/Renderer/ShadowLights.swift, which says why it is done this way: each pixel brighter
// than THRESHOLD times the studio's mean gives all its light to the light it belongs to; the
// lights are the three most powerful connected patches of such pixels, and a bright pixel outside
// them joins the nearest within half again that patch's own reach.
//
// Swift works in 32-bit floats where this works in doubles, so a pixel within a rounding of the
// threshold could fall on the other side: the lights' directions and widths then differ in their
// last digits, far below what a picture shows.

import { irradianceTermsOf } from './studio.js';

export const THRESHOLD = 10;    // ShadowLights.threshold: the softbox's panels pass as well as the lamps
export const LIGHT_COUNT = 3;   // ShadowLights.count

// Returns the lights, most powerful first, each { pixels (RGBA half floats laid out as the
// studio image, this light alone), direction, axes: { long, short }, halfWidths, power,
// irradiance (36 floats, as `irradianceTerms`) }, all in the studio's own frame.
export function shadowLights(image) {
    const { width, height, pixels: p } = image;
    const luminance = i => 0.2126 * p[i * 4] + 0.7152 * p[i * 4 + 1] + 0.0722 * p[i * 4 + 2];
    const rowSolidAngle = Array.from({ length: height }, (_, row) =>
        (2 * Math.PI / width) * (Math.PI / height) * Math.sin((row + 0.5) / height * Math.PI));
    const solidAngle = i => rowSolidAngle[Math.floor(i / width)];
    function direction(i) {
        const row = Math.floor(i / width), column = i % width;
        const theta = (row + 0.5) / height * Math.PI;
        const phi = ((column + 0.5) / width - 0.5) * 2 * Math.PI;
        return [Math.sin(theta) * Math.sin(phi), Math.cos(theta), -Math.sin(theta) * Math.cos(phi)];  // directionFromEquirect
    }
    let light = 0, sphere = 0;
    for (let i = 0; i < width * height; i++) {
        light += luminance(i) * solidAngle(i);
        sphere += solidAngle(i);
    }
    const limit = THRESHOLD * light / sphere;
    const power = i => luminance(i) * solidAngle(i);

    // Connected patches of bright pixels (four neighbors, wrapping round the horizon).
    const patch = new Int32Array(width * height).fill(-1);
    const patches = [];
    for (let start = 0; start < width * height; start++) {
        if (patch[start] >= 0 || !(luminance(start) > limit)) continue;
        const id = patches.length, members = [], stack = [start];
        patch[start] = id;
        while (stack.length) {
            const i = stack.pop();
            members.push(i);
            const row = Math.floor(i / width), column = i % width;
            for (const [r, c] of [[row - 1, column], [row + 1, column], [row, (column + 1) % width],
                                  [row, (column + width - 1) % width]]) {
                if (r < 0 || r >= height) continue;
                const j = r * width + c;
                if (patch[j] < 0 && luminance(j) > limit) {
                    patch[j] = id;
                    stack.push(j);
                }
            }
        }
        patches.push(members);
    }
    const strongest = patches.map((members, id) => ({ id, power: members.reduce((sum, i) => sum + power(i), 0) }))
        .sort((a, b) => b.power - a.power).slice(0, LIGHT_COUNT).map(entry => entry.id);
    const seeds = strongest.map(id => {
        const center = normalize(patches[id].reduce((sum, i) => add(sum, scale(direction(i), power(i))), [0, 0, 0]));
        const widest = patches[id].reduce((most, i) => Math.max(most, Math.acos(Math.min(dot(center, direction(i)), 1))), 0);
        return { center, cosReach: Math.cos(1.5 * widest) };
    });
    const members = seeds.map(() => []);
    patches.forEach((pixels, id) => {
        const own = strongest.indexOf(id);
        if (own >= 0) {
            for (const i of pixels) members[own].push(i);  // not push(...): a patch can be too long to spread
            return;
        }
        for (const i of pixels) {
            const d = direction(i);
            let nearest = 0;
            seeds.forEach((seed, k) => { if (dot(seed.center, d) > dot(seeds[nearest].center, d)) nearest = k; });
            if (dot(seeds[nearest].center, d) >= seeds[nearest].cosReach) members[nearest].push(i);
        }
    });
    return members.map(m => lightOf(m, image, direction, solidAngle)).sort((a, b) => b.power - a.power);
}

// One light from its pixels: their light, its center, axes and spread (`ShadowLights.light(of:)`).
function lightOf(members, image, direction, solidAngle) {
    const p = image.pixels;
    const pixels = new Float16Array(p.length);
    const samples = [];
    for (const i of members) {
        const y = 0.2126 * p[i * 4] + 0.7152 * p[i * 4 + 1] + 0.0722 * p[i * 4 + 2];
        for (let c = 0; c < 3; c++) pixels[i * 4 + c] = p[i * 4 + c];
        pixels[i * 4 + 3] = 1;
        const omega = solidAngle(i);
        samples.push({ direction: direction(i), light: [p[i * 4] * omega, p[i * 4 + 1] * omega, p[i * 4 + 2] * omega],
                       power: y * omega });
    }
    const power = samples.reduce((sum, s) => sum + s.power, 0);
    const center = normalize(samples.reduce((sum, s) => add(sum, scale(s.direction, s.power)), [0, 0, 0]));
    // The spread across the sky: a 2 × 2 covariance in the plane at right angles to the center,
    // then its principal axes.
    const helper = Math.abs(center[1]) < 0.9 ? [0, 1, 0] : [1, 0, 0];
    const a = normalize(cross(helper, center)), b = cross(center, a);
    let saa = 0, sab = 0, sbb = 0;
    for (const s of samples) {
        const t = scale(s.direction, 1 / Math.max(dot(s.direction, center), 1e-3));
        const x = dot(t, a), y = dot(t, b);
        saa += s.power * x * x;
        sab += s.power * x * y;
        sbb += s.power * y * y;
    }
    saa /= power; sab /= power; sbb /= power;
    const angle = 0.5 * Math.atan2(2 * sab, saa - sbb);
    const long = add(scale(a, Math.cos(angle)), scale(b, Math.sin(angle))), short = cross(center, long);
    const mean = (saa + sbb) / 2, offset = Math.sqrt(Math.max(((saa - sbb) / 2) ** 2 + sab * sab, 0));
    const halfWidths = [2 * Math.sqrt(mean + offset), 2 * Math.sqrt(Math.max(mean - offset, 0))];
    return { pixels, direction: center, axes: { long, short }, halfWidths, power,
             irradiance: irradianceTermsOf(samples) };
}

const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const add = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
const scale = (a, s) => [a[0] * s, a[1] * s, a[2] * s];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const normalize = a => scale(a, 1 / Math.sqrt(dot(a, a)));

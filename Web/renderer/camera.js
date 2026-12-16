// The camera for the web renderer (step 75a): the Mac app's named views and the matrices it
// draws with, copied from `OrbitCamera` (Sources/AntikytheraApp/OrbitCamera.swift) and
// `CameraMatrices.swift`. WebGPU's depth range is Metal's, 0 (near) to 1 (far), so the matrices
// are the same. Orbiting, panning and zooming (step 76a) are `OrbitCamera`'s, with its limits.

// The named views look up at the face from 20° below, from 400 mm, in a 30° field of view
// (`OrbitCamera.tilt`, `defaultDistance`, `fieldOfView`).
const TILT = 20 * Math.PI / 180;
const DEFAULT_DISTANCE = 400;
const FIELD_OF_VIEW = 30 * Math.PI / 180;
export const VIEWS = { front: 0, back: Math.PI, side: Math.PI / 2 };

// How far the camera may go (`OrbitCamera.distanceRange`, `pitchRange`, `panLimit`): close
// enough for single teeth, far enough to see the whole mechanism small; pitch stops at straight
// above and below, so dragging never flips the picture; the point looked at stays within 200 mm
// of b1's center, so the mechanism can't be lost off screen.
export const DISTANCE_RANGE = [40, 1200];
export const PITCH_RANGE = [-Math.PI / 2, Math.PI / 2];
export const PAN_LIMIT = 200;
// A drag turns the camera 0.01 radians a point (`OrbitCamera.dragged`).
export const RADIANS_PER_POINT = 0.01;

// Where the camera is: { yaw, pitch, distance, target }, as `OrbitCamera`. Yaw turns about the
// vertical (0 looks at the front, π at the back); positive pitch moves the camera down; the
// target is the point looked at and turned round, b1's center until panned.
// `aspect`, a window's width over its height, given: a window narrower than 3:4 (a portrait
// phone) steps back so the face's width fits it, as the Mac's wide window fits its height (step
// 76e; the Mac's views are the default).
export function orbit(view, aspect = Infinity) {
    if (!(view in VIEWS)) throw new Error(`no view ${view}: ${Object.keys(VIEWS).join(', ')}`);
    const distance = DEFAULT_DISTANCE * Math.max(1, 0.75 / aspect);  // chosen: the face's width fits (step 76e)
    return { yaw: VIEWS[view], pitch: TILT, distance: Math.min(distance, DISTANCE_RANGE[1]), target: [0, 0, 0] };
}

// The web viewer's first open (step 76e), and the Mac's since step 79b (`OrbitCamera.opening`,
// `view three-quarter`): the whole case at a gentle three-quarter angle, from the front right and
// a little above, far enough back that the case fits a window of this width over height (a
// portrait phone's narrow window needs more distance; a Mac window is wide).
const OPENING = { yaw: 0.6, pitch: -0.3, distance: 850 };  // chosen: fits the case (step 76e)
export function opening(aspect) {
    const distance = Math.min(OPENING.distance * Math.max(1, 1.25 / aspect), DISTANCE_RANGE[1]);
    return limited({ yaw: OPENING.yaw, pitch: OPENING.pitch, distance, target: [0, 0, 0] });
}

// How long a move between views takes (`OrbitCamera.easeSeconds`). Chosen: quick enough not to
// wait for, slow enough to follow (step 78).
export const CAMERA_EASE_SECONDS = 0.6;

// Part of the way from one orbit to another, `t` from 0 to 1; yaw the short way round
// (`OrbitCamera.between`).
export function between(a, b, t) {
    let yaw = b.yaw - a.yaw;
    yaw -= 2 * Math.PI * Math.round(yaw / (2 * Math.PI));
    const mix = (x, y) => x + (y - x) * t;
    return limited({ yaw: a.yaw + yaw * t, pitch: mix(a.pitch, b.pitch), distance: mix(a.distance, b.distance),
                     target: a.target.map((v, i) => mix(v, b.target[i])) });
}

// Within 15° of a face seen straight on, the camera turned 35° towards the crank's side (the
// side view, yaw 90°; `towards` 1) or the other (−1, for a cut on that side); otherwise where it
// is (`OrbitCamera.angledFromFace`). Both chosen (step 78): the plan's "about 35°", and a margin
// that leaves the opening three-quarter view alone. The back is at yaw −π once `limited` has
// normalized it, and −π − 35° wraps to π − 35°, towards the side view.
const FACE_TURN = 35 * Math.PI / 180;
const STRAIGHT_ON = 15 * Math.PI / 180;
export function angledFromFace(o, towards = 1) {
    for (const [yaw, side] of [[0, 1], [Math.PI, -1], [-Math.PI, -1]]) {
        if (Math.abs(o.yaw - yaw) < STRAIGHT_ON) return limited({ ...o, yaw: yaw + side * towards * FACE_TURN });
    }
    return o;
}

// After a drag: yaw follows horizontal movement, pitch vertical.
export function dragged(o, dx, dy) {
    return limited({ ...o, yaw: o.yaw + dx * RADIANS_PER_POINT, pitch: o.pitch + dy * RADIANS_PER_POINT });
}

// After a pan: the picture moves `right` and `up` points in a view `viewHeight` points tall,
// scaled by the field's height at the target, so the point under the pointer stays under it.
export function panned(o, right, up, viewHeight) {
    if (!(viewHeight > 0)) return o;
    const perPoint = 2 * o.distance * Math.tan(FIELD_OF_VIEW / 2) / viewHeight;
    const r = turned(o, [1, 0, 0]), u = turned(o, [0, 1, 0]);
    return limited({ ...o, target: o.target.map((t, i) => t - (r[i] * right + u[i] * up) * perPoint) });
}

// Zoomed by a factor: above 1 moves closer.
export function zoomed(o, factor) {
    return limited({ ...o, distance: o.distance / factor });
}

// Pitch and distance held in their ranges, yaw brought into −180° … 180° (as Swift's
// `remainder`) and the target within `PAN_LIMIT` of b1's center, moved straight back towards it.
export function limited(o) {
    const length = Math.hypot(...o.target);
    return {
        yaw: o.yaw - 2 * Math.PI * Math.round(o.yaw / (2 * Math.PI)),
        pitch: Math.min(Math.max(o.pitch, PITCH_RANGE[0]), PITCH_RANGE[1]),
        distance: Math.min(Math.max(o.distance, DISTANCE_RANGE[0]), DISTANCE_RANGE[1]),
        target: length > PAN_LIMIT ? o.target.map(t => t * PAN_LIMIT / length) : [...o.target],
    };
}

// A vector in the camera's own axes (+X right, +Y up, +Z back towards the viewer) turned into the
// mechanism's: by pitch about X, then yaw about Y, as `OrbitCamera.orientation`.
function turned(o, [x, y, z]) {
    const cp = Math.cos(o.pitch), sp = Math.sin(o.pitch), cy = Math.cos(o.yaw), sy = Math.sin(o.yaw);
    const y1 = y * cp - z * sp, z1 = y * sp + z * cp;
    return [x * cy + z1 * sy, y1, -x * sy + z1 * cy];
}

// The renderer's camera for an orbit: { position, target, up, fieldOfView, near, far }, as
// `OrbitCamera.camera`. "Up" is +Y turned the same way, so it is never along the view.
export function cameraOf(o) {
    const offset = turned(o, [0, 0, o.distance]);
    return {
        position: o.target.map((t, i) => t + offset[i]),
        target: [...o.target],
        up: turned(o, [0, 1, 0]),
        fieldOfView: FIELD_OF_VIEW, near: 1, far: 5000,
    };
}

export function namedView(view) {
    return cameraOf(orbit(view));
}

const sub = (a, b) => a.map((v, i) => v - b[i]);
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const normalize = a => { const l = Math.hypot(...a); return a.map(v => v / l); };

// World to clip space, column by column, as the Mac's `projectionMatrix * viewMatrix`:
// right-handed, looking down the camera's own −Z, depth 0 at `near` and 1 at `far`.
export function viewProjection(camera, aspectRatio) {
    const f = normalize(sub(camera.target, camera.position));
    const s = normalize(cross(f, camera.up));
    const u = cross(s, f);
    const p = camera.position;
    const view = [s[0], u[0], -f[0], 0, s[1], u[1], -f[1], 0, s[2], u[2], -f[2], 0,
                  -dot(s, p), -dot(u, p), dot(f, p), 1];
    const ys = 1 / Math.tan(camera.fieldOfView / 2), xs = ys / aspectRatio;
    const zs = camera.far / (camera.near - camera.far);
    const projection = [xs, 0, 0, 0, 0, ys, 0, 0, 0, 0, zs, -1, 0, 0, zs * camera.near, 0];
    const product = new Float32Array(16);
    for (let column = 0; column < 4; column++) {
        for (let row = 0; row < 4; row++) {
            let sum = 0;
            for (let k = 0; k < 4; k++) sum += projection[4 * k + row] * view[4 * column + k];
            product[4 * column + row] = sum;
        }
    }
    return product;
}

// The inverse of a 4 × 4 matrix stored column by column, for the occlusion's
// `inverseViewProjection`, as the Mac's `simd_float4x4.inverse`: Gauss–Jordan elimination with
// partial pivoting, in doubles, from the 32-bit matrix the frame draws with.
export function invert(m) {
    // Rows of [M | I], row r holding M's row r: element (r, c) of M is m[4c + r].
    const rows = [0, 1, 2, 3].map(r => [0, 1, 2, 3].map(c => m[4 * c + r]).concat([0, 1, 2, 3].map(c => (c === r ? 1 : 0))));
    for (let c = 0; c < 4; c++) {
        let pivot = c;
        for (let r = c + 1; r < 4; r++) if (Math.abs(rows[r][c]) > Math.abs(rows[pivot][c])) pivot = r;
        if (rows[pivot][c] === 0) throw new Error('the camera\'s matrix has no inverse');
        [rows[c], rows[pivot]] = [rows[pivot], rows[c]];
        const lead = rows[c][c];
        rows[c] = rows[c].map(v => v / lead);
        for (let r = 0; r < 4; r++) {
            if (r === c) continue;
            const k = rows[r][c];
            rows[r] = rows[r].map((v, j) => v - k * rows[c][j]);
        }
    }
    const out = new Float32Array(16);
    for (let r = 0; r < 4; r++) for (let c = 0; c < 4; c++) out[4 * c + r] = rows[r][4 + c];
    return out;
}

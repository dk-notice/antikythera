// The camera for the web renderer (step 75a): the Mac app's named views and the matrices it
// draws with, copied from `OrbitCamera` (Sources/AntikytheraApp/OrbitCamera.swift) and
// `CameraMatrices.swift`. WebGPU's depth range is Metal's, 0 (near) to 1 (far), so the matrices
// are the same. Orbiting, panning and zooming come with the viewer (step 76).

// The named views look up at the face from 20° below, from 400 mm, in a 30° field of view
// (`OrbitCamera.tilt`, `defaultDistance`, `fieldOfView`).
const TILT = 20 * Math.PI / 180;
const DEFAULT_DISTANCE = 400;
const FIELD_OF_VIEW = 30 * Math.PI / 180;
export const VIEWS = { front: 0, back: Math.PI, side: Math.PI / 2 };

// The camera at `yaw` about the vertical and `pitch` (positive moves the camera down), at
// `distance` from b1's center: +Z turned by pitch about X, then yaw about Y, as
// `OrbitCamera.camera` turns it. { position, target, up, fieldOfView, near, far }.
export function orbitCamera(yaw, pitch = TILT, distance = DEFAULT_DISTANCE) {
    const cp = Math.cos(pitch), sp = Math.sin(pitch), cy = Math.cos(yaw), sy = Math.sin(yaw);
    return {
        position: [distance * cp * sy, -distance * sp, distance * cp * cy],
        target: [0, 0, 0],
        up: [sp * sy, cp, sp * cy],
        fieldOfView: FIELD_OF_VIEW, near: 1, far: 5000,
    };
}

export function namedView(view) {
    if (!(view in VIEWS)) throw new Error(`no view ${view}: ${Object.keys(VIEWS).join(', ')}`);
    return orbitCamera(VIEWS[view]);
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

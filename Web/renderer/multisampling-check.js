// Should this browser draw without multisampling (step 76f)? Safari shades every sample of a
// multisampled pass (WebKit bug 326660), four times a pixel where Chrome and Firefox shade once,
// which made its frames 5 to 9 times slower than without (docs/features/web-viewer.md, "Measuring
// its speed"). Asking the browser's name would keep a fixed Safari on the slow path for good, and
// a small test shader can't see the bug (anything that shows per-sample shading also causes it),
// so the real scene is the test: frames at 4× are timed, and only if they are slow, frames
// without multisampling too; the faster wins by a clear margin or 4× stays.
//
// The approach is Gemini's suggestion (step 76f), after a counting probe and a position probe
// both failed in Chrome.

// chosen: drawn back to back with the page's own work, a full-screen frame at 4× took Chrome
// 6.4 ms on the Mac and Safari 65 to 77 ms (step 76d; this check alone timed Chrome at 1 to 3
// ms); a slow GPU without the bug fails the second test and keeps 4×.
const SLOW_MS = 25;
const FASTER = 2;   // without multisampling at least this many times faster; Safari measured 5 to 9

// The smaller of two timed frames after one untimed (shaders compile and the GPU clocks up on the
// first), each drawn and waited for. `drawFrame` draws the real scene once, offscreen.
async function frameTime(device, drawFrame) {
    const timed = async () => {
        const start = performance.now();
        drawFrame();
        await device.queue.onSubmittedWorkDone();
        return performance.now() - start;
    };
    await timed();
    return Math.min(await timed(), await timed());
}

// Times the scene at 4× and, if slow, without multisampling, and leaves `renderer` drawing the
// faster way. Returns what it measured, for the benchmark's table: { samples, ms4, ms1 }
// (ms1 null when 4× was fast enough to stop there).
export async function checkMultisampling(renderer, drawFrame) {
    renderer.useSamples(4);
    const ms4 = await frameTime(renderer.device, drawFrame);
    if (ms4 < SLOW_MS) return { samples: 4, ms4, ms1: null };
    renderer.useSamples(1);
    const ms1 = await frameTime(renderer.device, drawFrame);
    if (ms4 >= FASTER * ms1) return { samples: 1, ms4, ms1 };
    renderer.useSamples(4);
    return { samples: 4, ms4, ms1 };
}

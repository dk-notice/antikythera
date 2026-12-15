// Testing aids for the web viewer's speed (step 76d): settings read from the page's address, and
// a benchmark that runs the date through each setup in turn and shows a table of frame rates.
// Nothing here is shown unless the address asks for it. The measured results and what they
// decided are in docs/features/web-viewer.md.
//
//   ?shadows=off      start without shadows: the shadow maps (192 MB) aren't made unless Shadows is turned on in Settings
//   ?occlusion=off    draw without the ambient occlusion
//   ?dpr=1.5          cap the pixel density (0.5 to 4; the screen's own when absent)
//   ?msaa=1, ?msaa=4  draw without multisampling, or with 4×; absent, the renderer picks (step 76f)
//   ?blur=panel       a drawer-sized frosted-glass panel over the canvas, as step 76e's drawers
//   ?blur=none        no blur anywhere: the bar becomes plain dark glass
//   ?bench            run the benchmark (the settings above become the first setup's)
//
// A shared address is input someone else wrote (CLAUDE.md, "Exposure"): each value is checked,
// anything else is ignored, and nothing from it reaches the page as HTML.

export function testSettings(search) {
    const query = new URLSearchParams(search);
    const onOff = name => ({ on: true, off: false })[query.get(name)];
    const dpr = Number(query.get('dpr'));
    return {
        shadows: onOff('shadows') ?? true,
        occlusion: onOff('occlusion') ?? true,
        dpr: query.has('dpr') && dpr >= 0.5 && dpr <= 4 ? dpr : null,
        blur: ['bar', 'panel', 'none'].includes(query.get('blur')) ? query.get('blur') : 'bar',
        msaa: ['1', '4'].includes(query.get('msaa')) ? Number(query.get('msaa')) : 'auto',
        bench: query.has('bench'),
    };
}

// Shows the blur a setup asks for: the bar's own (as the page has it), a drawer-sized panel as
// well, or none at all.
export function showBlur(blur) {
    document.body.classList.toggle('blur-none', blur === 'none');
    document.getElementById('test-panel').hidden = blur !== 'panel';
}

const WARM_UP = 1000, MEASURE = 6000;  // milliseconds; chosen: long enough to steady, short enough for a phone
const UNPACED = 30;  // frames drawn off screen per setup; chosen

// Each setup changes one thing from the page as it opens, then the cheapest one combined. Pixel
// densities only below the screen's own.
function setups(first, startedWithShadows) {
    const list = [{ name: 'As opened', ...first }];
    const add = (name, change) => list.push({ name, ...first, ...change });
    add('Frosted panel', { blur: 'panel' });
    add('No blur', { blur: 'none' });
    if (startedWithShadows) add('Shadows off', { shadows: false });
    add('Occlusion off', { occlusion: false });
    const density = Math.min(devicePixelRatio, first.dpr ?? Infinity);
    for (const dpr of [2, 1.5, 1]) if (dpr < density) add(`Density ${dpr}`, { dpr });
    add('Shadows off, density 1.5, panel', { shadows: false, dpr: Math.min(1.5, density), blur: 'panel' });
    return list;
}

function slowest5(values) {
    const sorted = [...values].sort((a, b) => a - b);
    return sorted.length ? sorted[Math.floor(sorted.length * 0.95)] : NaN;
}

// Runs every setup: `page.apply(setup)` switches the page to it, `page.run()` starts the date at
// 1 week a second, `page.stop()` stops it, `page.size()` gives the canvas's pixels, `page.gpu` names the GPU, and
// `page.unpaced(count)` draws `count` frames off screen as fast as the GPU goes, a day apart, and
// gives the milliseconds a frame took. While a setup is measured, the page calls `page.onFrame()`
// after each frame is submitted.
export async function runBench(page, first, startedWithShadows) {
    const rows = [];
    let measuring = null;
    page.onFrame = () => {
        if (!measuring) return;
        const now = performance.now();
        if (measuring.last !== null) measuring.intervals.push(now - measuring.last);
        measuring.last = now;
    };
    document.addEventListener('visibilitychange', () => { if (measuring && document.hidden) measuring.hidden = true; });
    const box = document.getElementById('bench');
    box.hidden = false;
    const wait = ms => new Promise(resolve => setTimeout(resolve, ms));
    const list = setups(first, startedWithShadows);
    for (const [i, setup] of list.entries()) {
        box.textContent = `Benchmark: ${i + 1} of ${list.length}, ${setup.name}…\nKeep this tab in front.`;
        page.apply(setup);
        page.run();
        await wait(WARM_UP);
        measuring = { last: null, intervals: [], hidden: document.hidden };
        const start = performance.now();
        await wait(MEASURE);
        const sample = measuring;
        measuring = null;
        const seconds = (performance.now() - start) / 1000;
        page.stop();
        // The browser reports a frame's work done only at its next display refresh, so the GPU's
        // own time is measured apart: frames drawn back to back, not shown, the first one not counted.
        await page.unpaced(1);
        const unpaced = await page.unpaced(UNPACED);
        // A tab sent to the back stops drawing while the clock runs on: that row means nothing.
        rows.push({ setup: setup.name + (sample.hidden ? ' (interrupted)' : ''), ...page.size(),
                    fps: sample.intervals.length / seconds,
                    slowest5: slowest5(sample.intervals), unpaced });
    }
    page.stop();
    page.apply(first);
    showTable(box, rows, page);
    console.log('bench', JSON.stringify(rows));
    window.benchResult = rows;
}

// What the multisampling check measured (multisampling-check.js), or that the address forced it.
function checked(result) {
    if (!result) return 'forced by the address';
    const ms = value => `${value.toFixed(1)} ms`;
    return result.ms1 === null ? `a frame at 4× ${ms(result.ms4)}, fast enough`
        : `a frame at 4× ${ms(result.ms4)}, without ${ms(result.ms1)}`;
}

function showTable(box, rows, page) {
    const pad = (text, width) => String(text).padEnd(width);
    const lines = [
        `${navigator.userAgent}`,
        `GPU: ${page.gpu}; multisampling ${page.msaa}×, ${checked(page.multisampling)}`,
        `Screen ${screen.width} × ${screen.height} points, density ${devicePixelRatio}`,
        '',
        `${pad('Setup', 32)}${pad('Canvas', 12)}${pad('fps', 6)}${pad('slow 5%', 9)}unpaced`,
        ...rows.map(r => `${pad(r.setup, 32)}${pad(`${r.width}×${r.height}`, 12)}${pad(r.fps.toFixed(0), 6)}`
                         + `${pad(r.slowest5.toFixed(1), 9)}${r.unpaced.toFixed(1)}`),
        '',
        'fps: frames a second; slow 5%: the slowest 5% of frames took this long or longer (ms);',
        'unpaced: ms a frame takes drawn off screen back to back, the page\'s own work included',
        '(the date, the parts): whichever of the processor or the GPU is slower (no blur).',
    ];
    box.textContent = lines.join('\n');
}

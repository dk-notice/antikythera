// Checks the portable core in WebAssembly against the Mac app (step 73), in Node with no packages:
//
//   node Web/core/check.mjs [<core.wasm>] [<Antikythera binary>]
//
// Defaults: Web/core/.build/core.wasm and .build/release/Antikythera, both built first
// (Web/core/check.sh does all three). Prints `same` or `DIFFERS` for each comparison and exits 1
// if any differs:
//
//   0. nothing: the size is reported last, and fails over 10 MB gzipped;
//   1. the readout, for six dates with the default options and three dates with other options,
//      against `--readout` with the same options, character for character;
//   2. the design manifest the core writes, against Tests/SceneTests/References/design-manifest.txt,
//      character for character;
//   3. the arrays a renderer reads: every part's triangle count, box and volume worked out here
//      from `parts` and `mesh`, against the stored manifest's first section, within the
//      manifest's own slack (`DesignManifest.slack`, `volumeSlack`); and no lettering left off.
//   4. refusals: numbers JavaScript would wrap, an age past the last, and wild lengths that would read past the memory,
//      are refused as a CoreError, not run and not a trap.
//   5. the moment shown (step 76a): a typed date, a crank turn, steps and a run land where the
//      Mac's commands land (`crank 1` at the epoch answers -0204-07-30 04:12:07,
//      docs/features/crank.md), a refused move leaves it, and the parts there are `parts`' at
//      the same date.
import { readFile } from 'node:fs/promises';
import { execFileSync } from 'node:child_process';
import { loadCore, ALL_PLATES, STANDARD_OPTIONS, CoreError } from './core.js';

const [wasmPath = 'Web/core/.build/core.wasm', appPath = '.build/release/Antikythera'] = process.argv.slice(2);
const manifestPath = 'Tests/SceneTests/References/design-manifest.txt';
const EPOCH = '-204-05-12T13:21'; // `Epoch.date` in Sources/Mechanism/Epoch.swift

let differing = 0;
function report(what, same, detail = '') {
    if (!same) differing++;
    console.log(`${what.padEnd(56)} ${same ? 'same' : 'DIFFERS'}${detail ? '  ' + detail : ''}`);
}

const bytes = await readFile(wasmPath);
const core = await loadCore(await WebAssembly.compile(bytes));

// 1. The readout. The epoch, an eclipse in the Saros dial's first cycle, J2000, a recent date,
// and both ends of the range (state.md, "Dates run from 4713 BC to the end of AD 999,999"); then
// every readout option away from its default, each with the matching command-line flags.
const defaults = ['-204-05-12', '-207-02-16T19:14', '2000-01-01T12:00', '2026-12-14', '-4712-01-01', '999999-12-31T23:59'];
const optionSets = [
    { codes: [0, 0, 19, 354, 1, 0, 0, 0], date: '-150-03-01',
      flags: ['--moon-phase', 'carman-di-cocco', '--sun-distance', '19', '--calendar-ring', '354',
              '--planet-calibration', 'exact', '--dragon-hand', 'off'] },
    { codes: [1, 1, 0, 365, 0, 1, 0, 0], date: '2026-12-14', flags: ['--pointer-reset', 'manual', '--leap-step', 'manual'] },
    { codes: [0, 0, 1000, 365, 0, 1, 0, 0], date: '999999-12-31T23:59', flags: ['--moon-phase', 'carman-di-cocco', '--sun-distance', '1000'] },
];
const readouts = [...defaults.map(date => ({ date, codes: STANDARD_OPTIONS, flags: [] })), ...optionSets];
for (const { date, codes, flags } of readouts) {
    const mac = execFileSync(appPath, ['--readout', '--date', date, ...flags], { encoding: 'utf8' });
    // `--readout` prints the text with a newline after it.
    const web = core.readout(date, codes) + '\n';
    report(`readout ${date}${flags.length ? ' ' + flags.filter(f => f.startsWith('--')).join(' ') : ''}`, web === mac);
    if (web !== mac) {
        const macLines = mac.split('\n');
        web.split('\n').forEach((line, i) => { if (line !== macLines[i]) console.log(`  mac: ${macLines[i]}\n  web: ${line}`); });
    }
}

// 2. The manifest, written by the same Swift as on the Mac.
core.buildScene();
const stored = await readFile(manifestPath, 'utf8');
const written = core.designManifest();
report('design manifest, written in WebAssembly', written === stored);
if (written !== stored) {
    const storedLines = new Set(stored.split('\n'));
    written.split('\n').filter(l => !storedLines.has(l)).slice(0, 10).forEach(l => console.log(`  web: ${l}`));
}

// 3. The arrays. Measured as `DesignManifest.tables` measures: at the epoch, every plate and
// cover, the restored letters drawn, in Greek; each mesh's own box carried by its part's
// transform, its triangles counted, its volume summed in doubles from its Float32 corners.
const { parts, leftOff } = core.parts(EPOCH, { plates: ALL_PLATES, restored: true });
report('lettering: nothing left off', leftOff.length === 0);
leftOff.forEach(line => console.log(`  ${line}`));
const measured = new Map();
const meshes = new Map();
for (const part of parts) {
    if (!meshes.has(part.mesh)) {
        const { positions: p, indices } = core.mesh(part.mesh);
        const min = [Infinity, Infinity, Infinity], max = [-Infinity, -Infinity, -Infinity];
        for (let i = 0; i < p.length; i += 3) {
            for (let k = 0; k < 3; k++) { min[k] = Math.min(min[k], p[i + k]); max[k] = Math.max(max[k], p[i + k]); }
        }
        let volume = 0;
        for (let t = 0; t < indices.length; t += 3) {
            const [a, b, c] = [indices[t], indices[t + 1], indices[t + 2]].map(i => [p[3 * i], p[3 * i + 1], p[3 * i + 2]]);
            volume += (a[0] * (b[1] * c[2] - b[2] * c[1]) + a[1] * (b[2] * c[0] - b[0] * c[2]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6;
        }
        meshes.set(part.mesh, { min, max, triangles: indices.length / 3, volume });
    }
    const mesh = meshes.get(part.mesh);
    const m = part.transform;
    const low = [Infinity, Infinity, Infinity], high = [-Infinity, -Infinity, -Infinity];
    for (let i = 0; i < 8; i++) {
        const c = [i & 1 ? mesh.max[0] : mesh.min[0], i & 2 ? mesh.max[1] : mesh.min[1], i & 4 ? mesh.max[2] : mesh.min[2]];
        for (let k = 0; k < 3; k++) {
            const v = m[k] * c[0] + m[4 + k] * c[1] + m[8 + k] * c[2] + m[12 + k];
            low[k] = Math.min(low[k], v); high[k] = Math.max(high[k], v);
        }
    }
    const entry = measured.get(part.name);
    if (entry) {
        entry.pieces++;
        for (let k = 0; k < 3; k++) { entry.min[k] = Math.min(entry.min[k], low[k]); entry.max[k] = Math.max(entry.max[k], high[k]); }
        entry.triangles += mesh.triangles;
        entry.volume += mesh.volume;
    } else {
        measured.set(part.name, { pieces: 1, min: low, max: high, triangles: mesh.triangles, volume: mesh.volume });
    }
}
// The stored manifest's first section: `name | pieces | min x y z | max x y z | triangles | volume`.
const firstSection = stored.split('\n## ')[1].split('\n').slice(1).filter(l => l.includes(' | '));
const slack = 0.011, volumeSlack = 1e-6; // DesignManifest.slack and volumeSlack
const wrong = [];
for (const line of firstSection) {
    const [name, pieces, min, max, triangles, volume] = line.split(' | ');
    const got = measured.get(name);
    const xyz = s => s.split(' ').map(Number);
    const near = (a, b) => Math.abs(a - b) <= slack;
    if (!got) { wrong.push(`${name}: not among the parts`); continue; }
    const same = got.pieces === Number(pieces) && got.triangles === Number(triangles)
        && xyz(min).every((v, k) => near(v, got.min[k])) && xyz(max).every((v, k) => near(v, got.max[k]))
        && Math.abs(got.volume - Number(volume)) <= Math.max(slack, Math.abs(got.volume) * volumeSlack);
    if (!same) wrong.push(`${name}: stored ${line.slice(name.length + 3)}; arrays ${got.pieces} | ${got.min.map(v => v.toFixed(2)).join(' ')} | ${got.max.map(v => v.toFixed(2)).join(' ')} | ${got.triangles} | ${got.volume.toFixed(2)}`);
}
for (const name of measured.keys()) {
    if (!firstSection.some(l => l.startsWith(name + ' | '))) wrong.push(`${name}: not in the stored manifest`);
}
report(`arrays: ${parts.length} parts, ${meshes.size} meshes, against the manifest`, wrong.length === 0,
       `${measured.size} names`);
wrong.slice(0, 10).forEach(w => console.log(`  ${w}`));

// 4. Refusals. Each must throw a CoreError (a RuntimeError is a trap, after which the core is
// dead); the raw exports are called with lengths core.js would never send.
const refusals = [
    ['an option of 2^32 + 365', () => core.readout('2026-12-14', [0, 0, 0, 2 ** 32 + 365, 0, 1, 0, 0])],
    ['an option of NaN', () => core.readout('2026-12-14', [0, 0, 0, NaN, 0, 1, 0, 0])],
    ['plates of 2^32 + 3', () => core.parts('2026-12-14', { plates: 2 ** 32 + 3 })],
    ['an age of 3', () => {
        // core.js refuses an unknown age by name, so the raw export is called with a code past the last.
        const text = new TextEncoder().encode('2026-12-14'), d = core.x.wc_alloc(text.length), o = core.x.wc_alloc(32);
        new Uint8Array(core.memory.buffer, d, text.length).set(text);
        new Int32Array(core.memory.buffer, o, 8).set(STANDARD_OPTIONS);
        try { if (core.x.wc_parts(d, text.length, o, 8, 1, 0, 0, 3) !== 0) throw new CoreError('refused'); }
        finally { core.x.wc_free(d); core.x.wc_free(o); }
    }],
    ['a mesh index of NaN', () => core.mesh(NaN)],
    ['ten options', () => core.readout('2026-12-14', [...STANDARD_OPTIONS, 0, 0])],
    ['a billion options', () => {
        // A real date, and the options' place a real block (a null one reads as none), so the
        // count is what gets refused.
        const text = new TextEncoder().encode('2026-12-14'), d = core.x.wc_alloc(text.length);
        new Uint8Array(core.memory.buffer, d, text.length).set(text);
        try { if (core.x.wc_readout(d, text.length, d, 1e9) !== 0) throw new CoreError('refused'); }
        finally { core.x.wc_free(d); }
    }],
    ['a billion-byte date', () => { if (core.x.wc_readout(0, 1e9, 0, 8) !== 0) throw new CoreError('refused'); }],
];
const accepted = [];
for (const [what, call] of refusals) {
    try { call(); accepted.push(`${what}: accepted`); }
    catch (error) { if (!(error instanceof CoreError)) accepted.push(`${what}: ${error}`); }
}
report(`refusals: ${refusals.length} bad inputs`, accepted.length === 0);
accepted.forEach(w => console.log(`  ${w}`));
core.readout('2026-12-14'); // still alive after them

// 5. The moment shown, in WebAssembly as ShownMomentTests check it in Swift.
{
    const wrong = [];
    const expect = (what, got, wanted) => { if (got !== wanted) wrong.push(`${what}: ${got}, expected ${wanted}`); };
    expect('typed', core.show('205 BC May 12 13:21').label, '-0204-05-12 13:21:00 UT · 205 BC');
    expect('crank 1', core.crank(1).label, '-0204-07-30 04:12:07 UT · 205 BC');
    expect('crank -1', core.crank(-1).field, '205 BC May 12 13:21:00');
    expect('step a year', core.step(1, 'year').field, '204 BC May 12 13:21:00');
    expect('epoch', core.epoch().field, '205 BC May 12 13:21:00');
    core.runStart();
    expect('a run', core.runTo(2000, { numerator: 1, denominator: 1 }).label, '-0204-05-14 13:21:00 UT · 205 BC');
    try { core.crank(0); wrong.push('crank 0: accepted'); } catch (error) { if (!(error instanceof CoreError)) wrong.push(`crank 0: ${error}`); }
    expect('after a refusal', core.shown().label, '-0204-05-14 13:21:00 UT · 205 BC');
    const speeds = core.speeds();
    expect('speeds', speeds.map(s => `${s.numerator}/${s.denominator}`).join(' '), '1/24 1/1 7/1 30/1 1461/4');
    const there = core.shownParts().parts, typed = core.parts('-204-05-14T13:21').parts;
    expect('parts there', there.length === typed.length && there.every((p, i) => p.name === typed[i].name
        && p.transform.every((v, k) => v === typed[i].transform[k])), true);
    report('the moment shown: typed, cranked, stepped, run, refused', wrong.length === 0);
    wrong.forEach(w => console.log(`  ${w}`));
}

const gzipped = (await import('node:zlib')).gzipSync(bytes, { level: 9 }).length;
// The limit on the file's download (owner, 2026-12-14: docs/plan.md, batch 10).
report(`core.wasm: ${(bytes.length / 1e6).toFixed(1)} MB, ${(gzipped / 1e6).toFixed(2)} MB gzipped, limit 10 MB`, gzipped <= 10e6);
process.exit(differing ? 1 : 0);

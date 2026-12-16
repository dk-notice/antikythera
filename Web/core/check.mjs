// Checks the portable core in WebAssembly against the Mac app (step 73), in Node with no packages,
// from the repository's root:
//
//   node Web/core/check.mjs [<core.wasm>]
//
// Default: Web/core/core.wasm, built first (Web/core/check.sh does both). The Mac app's
// side is stored, so this runs where it can't (the Linux CI, step 76b). Prints `same` or
// `DIFFERS` for each comparison and exits 1 if any differs:
//
//   0. nothing: the size is reported last, and fails over 10 MB gzipped;
//   1. the readout, for each date and options in readouts.txt, against the Mac's `--readout`
//      stored there, character for character;
//   2. the design manifest the core writes, against Tests/SceneTests/References/design-manifest.txt,
//      each section filled in from the first as `DesignManifest.tables(from:)` does, part by part
//      within the manifest's own slack (`DesignManifest.slack`, `volumeSlack`): WASI's `sin` and
//      `cos` may round the last bit differently from Darwin's, and the text shows two decimals;
//   3. the arrays a renderer reads: every part's triangle count, box and volume worked out here
//      from `parts` and `mesh`, against the stored manifest's first section, within the
//      manifest's own slack (`DesignManifest.slack`, `volumeSlack`); and no lettering left off.
//   4. refusals: numbers JavaScript would wrap, an age past the last, and wild lengths that would read past the memory,
//      are refused as a CoreError, not run and not a trap.
//   5. the moment shown (step 76a): a typed date, a crank turn, steps and a run land where the
//      Mac's commands land (`crank 1` at the epoch answers -0204-07-30 04:12:07,
//      docs/features/crank.md), a refused move leaves it, and the parts there are `parts`' at
//      the same date.
//   6. the Views drawer's choices (step 78).
//   7. guide mode (step 80b): the Mac's cards file read by the core, a card's words and reading
//      (ShownGuideTests hold them to the Mac's `guide` reply in Swift), and its spotlight.
import { readFile } from 'node:fs/promises';
import { loadCore, ALL_PLATES, STANDARD_OPTIONS, CoreError, PLATES, LOOKS, TRAINS, GUIDE_CARDS } from './core.js';

const [wasmPath = 'Web/core/core.wasm'] = process.argv.slice(2);
const readoutsPath = 'Web/core/readouts.txt';
const manifestPath = 'Tests/SceneTests/References/design-manifest.txt';
const EPOCH = '-204-05-12T13:21'; // `Epoch.date` in Sources/Mechanism/Epoch.swift

let differing = 0;
function report(what, same, detail = '') {
    if (!same) differing++;
    console.log(`${what.padEnd(56)} ${same ? 'same' : 'DIFFERS'}${detail ? '  ' + detail : ''}`);
}

const bytes = await readFile(wasmPath);
const core = await loadCore(await WebAssembly.compile(bytes));

// 1. The readout, against the Mac app's `--readout` stored in readouts.txt (kept true by AppTests'
// StoredReadoutTests): each case's date and option codes, then the readout it must give.
const readouts = [];
for (const line of (await readFile(readoutsPath, 'utf8')).split('\n')) {
    if (line.startsWith('## ')) {
        const [date, codes, flags] = line.slice(3).split('|').map(f => f.trim());
        readouts.push({ date, codes: codes === '-' ? [] : codes.split(' ').map(Number), flags, lines: [] });
    } else if (!line.startsWith('#') && readouts.length) {
        readouts.at(-1).lines.push(line);
    }
}
readouts.at(-1)?.lines.pop(); // the file's last newline
report(`readouts stored: ${readouts.length} cases`, readouts.length > 0);
// Each case twice: by its option codes where it has them, and through the settings the core
// holds, its flags sent as the Mac's setting commands after showing its date (so a by-hand reset
// counts as made then, as `--pointer-reset manual` does), which also checks WebCore's copy of
// `Anchoring` against the App's.
function commands(flags) {
    const words = flags.split(' ').filter(Boolean), sent = [];
    for (let i = 0; i < words.length; i += 2) {
        const [flag, value] = [words[i].slice(2), words[i + 1]];
        if (flag === 'sun-distance') sent[sent.findIndex(c => c.startsWith('moon-phase'))] += ` ${value}`;
        else sent.push(`${flag} ${value}`);
    }
    return sent;
}
function compare(what, web, lines) {
    report(what, web === lines.join('\n'));
    if (web !== lines.join('\n')) {
        web.split('\n').forEach((line, i) => { if (line !== lines[i]) console.log(`  mac: ${lines[i]}\n  web: ${line}`); });
    }
}
for (const { date, codes, flags, lines } of readouts) {
    const named = `readout ${date}${flags ? ' ' + flags.split(' ').filter(f => f.startsWith('--')).join(' ') : ''}`;
    if (codes.length === 8) compare(named, core.readout(date, codes), lines);
    core.show(date);
    core.setting('defaults');
    for (const command of commands(flags)) core.setting(command);
    compare(`${named}, by settings`, core.shownReadout(), lines);
}
core.setting('defaults');

// Two manifest entries are the same part as `DesignManifest.Entry.matches` has it: the same pieces
// and triangles, the box's corners within the slack, the volume within it or its fraction.
const slack = 0.011, volumeSlack = 1e-6; // DesignManifest.slack and volumeSlack
const near = (a, b) => Math.abs(a - b) <= slack;
function matches(a, b) {
    return a.pieces === b.pieces && a.triangles === b.triangles
        && a.min.every((v, k) => near(v, b.min[k])) && a.max.every((v, k) => near(v, b.max[k]))
        && Math.abs(a.volume - b.volume) <= Math.max(slack, Math.abs(a.volume) * volumeSlack);
}

// A manifest's text as its sections, each a Map from name to entry, filled in from the first
// (`DesignManifest.tables(from:)`): a later section lists only what differs from the first.
function manifestTables(text) {
    const sections = [];
    for (const line of text.split('\n')) {
        if (line.startsWith('## ')) { sections.push({ title: line.slice(3), table: new Map(), gone: new Set() }); continue; }
        if (line === '' || line.startsWith('#')) continue;
        const [name, ...fields] = line.split(' | ');
        const section = sections[sections.length - 1];
        if (!section) return []; // not a manifest: its settings can't match
        if (fields.length === 1 && fields[0] === 'not drawn') { section.gone.add(name); continue; }
        const xyz = s => s.split(' ').map(Number);
        const [pieces, min, max, triangles, volume] = fields;
        section.table.set(name, { pieces: Number(pieces), min: xyz(min), max: xyz(max), triangles: Number(triangles), volume: Number(volume) });
    }
    if (!sections.length) return [];
    const base = sections[0].table;
    return sections.map(({ title, table, gone }, i) => {
        if (i === 0) return { title, table: base };
        const filled = new Map([...base].filter(([name]) => !gone.has(name)));
        for (const [name, entry] of table) filled.set(name, entry);
        return { title, table: filled };
    });
}

// 2. The manifest, written by the same Swift as on the Mac.
core.buildScene();
const stored = await readFile(manifestPath, 'utf8');
const written = core.designManifest();
const storedTables = manifestTables(stored), writtenTables = manifestTables(written);
const manifestWrong = [];
if (storedTables.map(t => t.title).join('\n') !== writtenTables.map(t => t.title).join('\n')) manifestWrong.push('the settings differ');
storedTables.forEach(({ title, table }, i) => {
    const other = writtenTables[i]?.table ?? new Map();
    for (const name of new Set([...table.keys(), ...other.keys()])) {
        const a = table.get(name), b = other.get(name);
        // A change the default shows too is listed once, under the default, as Swift lists it.
        if (i > 0 && a === storedTables[0].table.get(name) && b === writtenTables[0]?.table.get(name)) continue;
        if (!a || !b || !matches(a, b)) manifestWrong.push(`${title}: ${name}: stored ${a ? JSON.stringify(a) : 'none'}; web ${b ? JSON.stringify(b) : 'none'}`);
    }
});
report('design manifest, written in WebAssembly', manifestWrong.length === 0,
       manifestWrong.length ? '' : written === stored ? 'to the character' : 'within the slack');
manifestWrong.slice(0, 10).forEach(w => console.log(`  ${w}`));

// 3. The arrays. Measured as `DesignManifest.tables` measures: at the epoch, every plate and
// cover, the restored letters drawn, in Greek; each mesh's own box carried by its part's
// transform, its triangles counted, its volume summed in doubles from its Float32 corners.
const { parts, leftOff } = core.parts(EPOCH, { plates: ALL_PLATES });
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
// Against the stored manifest's first section, which lists every part.
const firstSection = storedTables[0]?.table ?? new Map();
const wrong = [];
for (const [name, entry] of firstSection) {
    const got = measured.get(name);
    if (!got) { wrong.push(`${name}: not among the parts`); continue; }
    if (!matches(got, entry)) wrong.push(`${name}: stored ${JSON.stringify(entry)}; arrays ${got.pieces} | ${got.min.map(v => v.toFixed(2)).join(' ')} | ${got.max.map(v => v.toFixed(2)).join(' ')} | ${got.triangles} | ${got.volume.toFixed(2)}`);
}
for (const name of measured.keys()) {
    if (!firstSection.has(name)) wrong.push(`${name}: not in the stored manifest`);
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
        try { if (core.x.wc_parts(d, text.length, o, 8, 1, 0, 3) !== 0) throw new CoreError('refused'); }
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
    ['a billion-byte setting', () => { if (core.x.wc_setting(0, 1e9) !== 0) throw new CoreError('refused'); }],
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
    // Exploded, the parts come apart along b1's axis; past 1, refused (`ExplodedView.amounts`).
    const apart = core.shownParts({ explode: 1 }).parts;
    expect('exploded', apart.length === there.length && apart.some((p, i) => p.transform[14] !== there[i].transform[14]), true);
    try { core.shownParts({ explode: 2 }); wrong.push('explode 2: accepted'); } catch (error) { if (!(error instanceof CoreError)) wrong.push(`explode 2: ${error}`); }
    // The readings card's words, as `ReadingsTests/readsAsTheReadoutDoes` has them.
    core.show('2026-12-15');
    const readings = core.shownReadings();
    expect('readings', [readings.moon, readings.sun, readings.saros, readings.nextEclipse, readings.b1].join(' | '),
           'New moon | Sagittarius, 6.6° | Cell 160 of 223 | Lunar, AD 2026 Dec 31 | 216.55°');
    // The notable moments: the lunar eclipse is the readings card's, and an unknown one is
    // refused, leaving the date (`NotableMomentTests`, `ShownMomentTests`).
    const moments = core.moments();
    expect('moments', moments.find(m => m.name === 'lunar-eclipse').day, 'AD 2026 Dec 31');
    expect('moment lines', moments.find(m => m.name === 'moon-motion').commands.join('|'),
           'view back|plates circular,cylinder,display,dome,front,main|run 1');
    expect('moment', core.moment('lunar-eclipse').field.startsWith('AD 2026 Dec 31'), true);
    try { core.moment('sirius'); wrong.push('moment sirius: accepted'); } catch (error) { if (!(error instanceof CoreError)) wrong.push(`moment sirius: ${error}`); }
    expect('moment refused', core.shown().field.startsWith('AD 2026 Dec 31'), true);
    core.show('2026-12-15');
    // The settings: re-anchored, the readings say so; refused, nothing changes; every setting
    // has its words and a choice.
    const anchored = core.setting(`anchor ${core.shown().field}`);
    expect('anchored', anchored.anchor, core.shown().field);
    expect('anchored reading', core.shownReadings().setting.includes('2026'), true);
    try { core.setting('dragon-hand maybe'); wrong.push('dragon-hand maybe: accepted'); } catch (error) { if (!(error instanceof CoreError)) wrong.push(`dragon-hand maybe: ${error}`); }
    expect('after a refused setting', core.settings().anchor, anchored.anchor);
    expect('setting words', core.settingWords().settings.every(s => s.choices.length > 0 && s.note), true);
    expect('credits', core.credits().copyright.includes('CC BY-NC 4.0'), true);
    core.setting('defaults');
    report('the moment shown: typed, cranked, stepped, run, refused, exploded, read, settings', wrong.length === 0);
    wrong.forEach(w => console.log(`  ${w}`));
}

// 6. The Views drawer's choices (`ShownView`), as ShownViewTests check them in Swift: one train
// draws fewer parts, all of them among the whole machine's; the stamps follow their parts; By
// Evidence recolors; hidden, no hypothetical part is left; the nodes' train needs the Dragon Hand;
// the cutaway's planes.
{
    const wrong = [];
    const expect = (what, got, wanted) => { if (got !== wanted) wrong.push(`${what}: ${got}, expected ${wanted}`); };
    const refused = (what, call) => {
        try { call(); wrong.push(`${what}: accepted`); } catch (error) { if (!(error instanceof CoreError)) wrong.push(`${what}: ${error}`); }
    };
    core.show('2026-12-15');
    const whole = core.shownParts().parts, names = new Set(whole.map(p => p.name));
    const saros = core.shownParts({ train: 'saros' }).parts;
    expect('saros train', saros.length > 0 && saros.length < whole.length && saros.every(p => names.has(p.name))
        && saros.some(p => p.name === 'Saros pointer'), true);
    const stamped = core.shownParts({ stamps: true }).parts;
    expect('stamps', stamped.length > whole.length && stamped.every((p, i) => p.stamp === null
        || (stamped[i + 1]?.mesh === p.stamp && stamped[i + 1]?.name === `${p.name} stamp`)), true);
    const tinted = core.shownParts({ look: 'evidence' }).parts;
    expect('by evidence', tinted.length === whole.length && tinted.some((p, i) => p.material.baseColor[2] !== whole[i].material.baseColor[2]), true);
    const proven = core.shownParts({ hideHypothetical: true }).parts;
    expect('hidden', proven.length < whole.length && proven.every(p => p.evidence !== 'hypothetical'), true);
    const words = core.viewWords();
    expect('view words', words.plates.length === PLATES.length && words.looks.length === LOOKS.length
        && words.trains.length === TRAINS.length && Object.values(words.legends).every(l => l[0] && l[1]), true);
    expect('plates order', words.order.length === PLATES.length && words.order.every(n => PLATES.includes(n)), true);
    expect('gears preset from the back', words.layers.gears.back, 'circular,cylinder,display,dome,front,main');
    core.setting('dragon-hand off');
    refused('the nodes without the Dragon Hand', () => core.shownParts({ train: 'nodes' }));
    expect('trains without the Dragon Hand', core.viewWords().trains.some(t => t.name === 'nodes'), false);
    refused('no such train', () => core.shownParts({ train: 'pluto' }));
    core.setting('defaults');
    // The cutaway (`CutWords`, step 78c): a quarter facing 45° fully open removes the wedge between
    // 12 and 3 o'clock, its normals at 45° ± 45° turned by ±90°; closed, nothing is cut; each part
    // carries its pattern, alternating fills.
    const cut = core.cut({ kind: 'quarter', angle: 45, open: 1 });
    const near = (a, b) => a.every((v, i) => Math.abs(v - b[i]) < 1e-6);
    expect('a quarter cut', cut.cut && near(cut.normals[0], [0, 1, 0]) && near(cut.normals[1], [1, 0, 0]) && cut.hatchSpacing > 0, true);
    expect('a closed cut', core.cut({ kind: 'half', angle: 90, open: 0 }).cut, false);
    refused('a cut past 360°', () => core.cut({ angle: 361 }));
    refused('a cut more than open', () => core.cut({ open: 1.5 }));
    refused('no such cut', () => core.cut({ kind: 'third' }));
    expect('cut patterns', whole.every((p, i) => p.cutPattern.fill === i % 2 && p.cutPattern.hatch > 0), true);
    report('views: one train, stamps, looks, hidden, cut, refused', wrong.length === 0);
    wrong.forEach(w => console.log(`  ${w}`));
}

// 7. Guide mode (step 80b): the cards file the site publishes, read by the core, lists every card
// and no unknown heading; the Saros card at 2026 Dec 15 says what guide-mode.md's example says;
// its spotlight keeps every part, the Saros pointer as it was, and darkens the Metonic pointer;
// General help changes nothing; a card out of range is refused.
{
    const wrong = [];
    const expect = (what, got, wanted) => { if (got !== wanted) wrong.push(`${what}: ${got}, expected ${wanted}`); };
    const refused = (what, call) => {
        try { call(); wrong.push(`${what}: accepted`); } catch (error) { if (!(error instanceof CoreError)) wrong.push(`${what}: ${error}`); }
    };
    const list = core.guideText(await readFile('Sources/AntikytheraApp/Resources/guide.md', 'utf8'));
    expect('cards', list.cards.map(c => c.name).join(), GUIDE_CARDS.join());
    expect('unknown headings', list.unknown.length, 0);
    expect('faces', list.cards.filter(c => c.face === 'back').length + list.cards.filter(c => c.face === 'front').length, GUIDE_CARDS.length - 1);
    core.setting('defaults');
    core.show('2026-12-15');
    const card = core.guideCard('saros');
    expect('saros title', card.title, 'Saros dial');
    expect('saros paragraph', card.paragraphs.length === 1 && card.paragraphs[0].includes('223'), true);
    expect('saros reading', card.reading.join(' | '), 'Cell 160 of 223 | Next eclipse: Lunar, AD 2026 Dec 31');
    expect('calendar note only with the 354-day ring', core.guideCard('calendar').note, null);
    core.setting('calendar-ring 354');
    expect('calendar note with the 354-day ring', !!core.guideCard('calendar').note, true);
    core.setting('defaults');
    const whole = core.shownParts().parts;
    const lit = core.shownParts({ guide: 'saros' }).parts;
    const pointer = name => [whole.find(p => p.name === name), lit.find(p => p.name === name)];
    const [sarosBefore, sarosAfter] = pointer('Saros pointer'), [metonicBefore, metonicAfter] = pointer('Metonic pointer');
    expect('spotlight keeps every part', lit.map(p => p.name).join() === whole.map(p => p.name).join(), true);
    expect('saros pointer lit', JSON.stringify(sarosAfter.material) === JSON.stringify(sarosBefore.material), true);
    expect('metonic pointer dimmed', metonicAfter.material.baseColor[0] < metonicBefore.material.baseColor[0] / 10, true);
    expect('general help dims nothing', JSON.stringify(core.shownParts({ guide: 'help' }).parts) === JSON.stringify(whole), true);
    refused('no such card', () => core.guideCard('pluto'));
    refused('no such spotlight', () => core.shownParts({ guide: 'pluto' }));
    expect('card codes -1 and past the last refused', `${core.x.wc_guide(-1)} ${core.x.wc_guide(GUIDE_CARDS.length)}`, '1 1');
    report('guide: cards file, a card, its spotlight, refused', wrong.length === 0);
    wrong.forEach(w => console.log(`  ${w}`));
}

const gzipped = (await import('node:zlib')).gzipSync(bytes, { level: 9 }).length;
// The limit on the file's download (owner, 2026-12-14: docs/plan.md, batch 10).
report(`core.wasm: ${(bytes.length / 1e6).toFixed(1)} MB, ${(gzipped / 1e6).toFixed(2)} MB gzipped, limit 10 MB`, gzipped <= 10e6);
process.exit(differing ? 1 : 0);

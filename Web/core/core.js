// The portable core in JavaScript (step 73): loads core.wasm once and wraps WebCore's exports
// (Sources/WebCore/Exports.swift) as plain functions. Everything crosses as numbers and text
// through the WebAssembly memory (Handoff.swift says how); this file is the only place that
// knows the layout, so the page, check.mjs and the renderer to come read objects, not words.
// No libraries; the same file runs in Node and in a browser.

import { wasiImports, Exit } from './wasi.js';

// The constants below copy Swift's by hand; `CoreLayoutTests` (Tests/WebCoreTests) reads this file
// and fails when one no longer matches.

// The plates, in the order of their bits (`Plate.allCases` in Sources/Scene/Plate.swift).
export const PLATES = ['front', 'back', 'circular', 'display', 'main', 'case', 'front-cover', 'back-cover', 'dome', 'cylinder'];
// Every plate shown, and the ones the window shows at first (`Plate.shownByDefault`).
export const ALL_PLATES = (1 << PLATES.length) - 1;
export const DEFAULT_PLATES = plateBits(['front', 'back', 'circular', 'display', 'main', 'case', 'dome', 'cylinder']);
// The options' codes for the pure 2021 model (`OptionCodes` in Sources/WebCore/OptionCodes.swift
// says what each number means).
export const STANDARD_OPTIONS = [0, 0, 0, 365, 0, 1, 0, 0];
export const EVIDENCE = ['survives', 'reconstructed', 'hypothetical'];
// The bronze's ages, by code (`Age.allCases` in Sources/Scene/Age.swift). The app's default is
// used (`LaunchOptions.age`; owner, 2026-12-13), and so is `parts`'.
export const AGES = ['polished', 'toned', 'used'];
// The looks, by code (`EvidenceView.Colors.allCases` in Sources/Scene/EvidenceView.swift).
export const LOOKS = ['bronze', 'marked', 'evidence'];
// The trains, by code (`Trains.Output.allCases` in Sources/Mechanism/Trains.swift).
export const TRAINS = ['sun', 'date', 'moon', 'nodes', 'mercury', 'venus', 'mars', 'jupiter', 'saturn', 'metonic', 'saros', 'exeligmos', 'games', 'callippic'];
// The guide's cards, by code (`GuideCard.allCases` in Sources/Mechanism/GuideCard.swift).
export const GUIDE_CARDS = ['help', 'calendar', 'zodiac', 'sun', 'moon', 'planets', 'parapegma', 'metonic', 'saros', 'games', 'callippic', 'exeligmos'];
// The cutaway's kinds, by code (`Cutaway.Kind.allCases` in Sources/Scene/Cutaway.swift).
export const CUT_KINDS = ['half', 'quarter'];
// Words in wc_cut's answer (`CutWords.count`).
const CUT_WORDS = 23;
// Words a part takes in wc_parts's answer (`PartWords.stride`: 34, then 9 for each of
// `Finish.maxBoards` boards).
const PART_STRIDE = 70;

export function plateBits(names) {
    return names.reduce((bits, name) => {
        const i = PLATES.indexOf(name);
        if (i < 0) throw new Error(`no plate ${name}`);
        return bits | 1 << i;
    }, 0);
}

export class CoreError extends Error {}

// A number for the core must be a whole 32-bit one: WebAssembly and DataView would otherwise
// wrap it (NaN to 0, 2^32 + 365 to 365) before Swift's range checks see it (fresh-eyes review,
// step 74).
function whole32(n, what) {
    if (!Number.isInteger(n) || n < -(2 ** 31) || n >= 2 ** 31) throw new CoreError(`${what} must be a whole number, not ${n}`);
    return n;
}

// Loads the core from its compiled module (WebAssembly.compile of core.wasm's bytes).
export async function loadCore(module) {
    const output = { 1: '', 2: '' };
    let memory;
    const instance = await WebAssembly.instantiate(module, wasiImports(module, () => memory, output));
    memory = instance.exports.memory;
    instance.exports._initialize();
    return new Core(instance.exports, memory, output);
}

class Core {
    constructor(exports, memory, output) {
        this.x = exports;
        this.memory = memory;
        this.output = output;
    }

    // The readout `--readout --date <date>` prints with these options' codes.
    readout(date, options = STANDARD_OPTIONS) {
        return this.#withInputs(date, options, (d, dl, o, ol) => this.#text(this.x.wc_readout(d, dl, o, ol)));
    }

    // Builds every mesh; call once before meshes, parts or the manifest.
    buildScene() {
        this.#text(this.x.wc_build_scene());
        this.#collectLeftOff();
    }

    // How many meshes the scene holds now. It grows: lettering's meshes are built the first time
    // `parts` draws them, so a renderer copies any past its last count after each `parts`.
    meshCount() { return this.x.wc_mesh_count(); }

    // One mesh: { positions, normals } as Float32Arrays (x y z per vertex), indices a Uint32Array.
    mesh(index) {
        this.#check(this.x.wc_mesh(whole32(index, 'a mesh index')));
        const length = this.x.wc_answer_length();
        const words = this.#words();
        const vertices = words.getUint32(0, true), indices = words.getUint32(4, true);
        // A layout that drifted from `MeshWords` would read the wrong bytes without a sound.
        this.#expectLength(length, 8 + vertices * 24 + indices * 4, 'a mesh');
        const floats = (start, count) => new Float32Array(this.#copy(start, count * 4));
        return {
            positions: floats(8, vertices * 3),
            normals: floats(8 + vertices * 12, vertices * 3),
            indices: new Uint32Array(this.#copy(8 + vertices * 24, indices * 4)),
        };
    }

    // Every part drawn at `date`, in the standard look (all bronze, the restored letters drawn;
    // `EvidenceView.standard`), and what the renderer must know with them:
    // { parts, meshCount, leftOff }. Each part is { name, mesh, stamp (the stamp's mesh, drawn
    // as the next part, or null), evidence, transform (16
    // floats, column by column), material { baseColor, metallic, roughness, reflectance } (aged),
    // finish { kind, seed, boards: [{ min, max, grain }] }, worn, rubbedColor, cutPattern { hatch, fill } }. `meshCount` is
    // the scene's mesh count after drawing them (`meshCount()`), and `leftOff` every piece of
    // lettering the scene couldn't build, on every call, not only the one that found it.
    parts(date, { options = STANDARD_OPTIONS, plates = DEFAULT_PLATES, english = false,
                  age = 'used' } = {}) {
        const ageCode = AGES.indexOf(age);
        if (ageCode < 0) throw new CoreError(`no age ${age}: ${AGES.join(', ')}`);
        this.#withInputs(date, options, (d, dl, o, ol) =>
            this.#check(this.x.wc_parts(d, dl, o, ol, whole32(plates, 'the plates'), english ? 1 : 0,
                                        ageCode)));
        return this.#readParts();
    }

    // The parts at the moment shown (`show` and the moves below) with the settings held
    // (`setting`), as `parts` gives them, `explode` apart: 0 assembled to 1 fully apart; in a
    // look (`LOOKS`), with the hypothetical parts hidden or not, one train (`TRAINS`) or null for
    // every part, and the part stamps, each drawn as a part after the one it is stamped on; with a
    // guide card's spotlight (`GUIDE_CARDS`, or null for none) (`ShownView` in Sources/WebCore). A
    // train the settings don't fit is refused.
    shownParts({ plates = DEFAULT_PLATES, english = false, age = 'used', explode = 0, look = 'bronze',
                 hideHypothetical = false, train = null, stamps = false, guide = null } = {}) {
        const ageCode = AGES.indexOf(age);
        if (ageCode < 0) throw new CoreError(`no age ${age}: ${AGES.join(', ')}`);
        if (typeof explode !== 'number') throw new CoreError(`explode must be a number, not ${explode}`);
        const lookCode = LOOKS.indexOf(look);
        if (lookCode < 0) throw new CoreError(`no look ${look}: ${LOOKS.join(', ')}`);
        const trainCode = train === null ? -1 : TRAINS.indexOf(train);
        if (train !== null && trainCode < 0) throw new CoreError(`no train ${train}: ${TRAINS.join(', ')}`);
        const guideCode = guide === null ? -1 : GUIDE_CARDS.indexOf(guide);
        if (guide !== null && guideCode < 0) throw new CoreError(`no guide card ${guide}: ${GUIDE_CARDS.join(', ')}`);
        this.#check(this.x.wc_shown_parts(whole32(plates, 'the plates'), english ? 1 : 0, ageCode, explode,
                                          lookCode, hideHypothetical ? 1 : 0, trainCode, stamps ? 1 : 0, guideCode));
        return this.#readParts();
    }

    // The cutaway (`CUT_KINDS`, the wedge's middle in degrees clockwise from 12 o'clock seen
    // from the front, how open from 0 to 1) as the renderer needs it, worked out by the Mac's
    // `Cutaway` (`CutWords` in Sources/WebCore): { cut (false when nothing is cut: the rest is the
    // uncut frame's), point, axis, normals: [n0, n1], fills: [sRGB, sRGB], line (sRGB),
    // hatchSpacing (mm) }.
    cut({ kind = 'half', angle = 90, open = 1 } = {}) {
        const kindCode = CUT_KINDS.indexOf(kind);
        if (kindCode < 0) throw new CoreError(`no cut ${kind}: ${CUT_KINDS.join(', ')}`);
        if (typeof angle !== 'number' || typeof open !== 'number') throw new CoreError(`the cut's angle and amount open must be numbers`);
        this.#check(this.x.wc_cut(kindCode, angle, open));
        this.#expectLength(this.x.wc_answer_length(), CUT_WORDS * 4, 'the cut');
        const f = new Float32Array(this.#copy(0, CUT_WORDS * 4));
        const v = at => [f[at], f[at + 1], f[at + 2]];
        return { cut: new Uint32Array(f.buffer)[0] === 1, point: v(1), axis: v(4), normals: [v(7), v(10)],
                 fills: [v(13), v(16)], line: v(19), hatchSpacing: f[22] };
    }

    // The Views drawer's words with the settings held (`ShownView.words`): { plates: [{ name,
    // label }], looks: [{ name, label }], legends: { <look>: [shown, hidden] }, trains: [{ name,
    // label }], order: [<plate names from the outside in, seen from the front>], layers: {
    // <preset>: { front, back } } as plate lists }, the trains only those the settings fit, so it
    // is asked again after a setting.
    viewWords() {
        const words = { plates: [], looks: [], legends: {}, trains: [], order: [], layers: {} };
        for (const line of this.#text(this.x.wc_view_words()).split('\n')) {
            const [kind, name, ...rest] = line.split('\t');
            if (kind === 'plate') words.plates.push({ name, label: rest[0] });
            else if (kind === 'look') words.looks.push({ name, label: rest[0] });
            else if (kind === 'legend') (words.legends[name] ??= [])[Number(rest[0])] = rest[1];
            else if (kind === 'train') words.trains.push({ name, label: rest[0] });
            else if (kind === 'order') words.order = name.split(',');
            else if (kind === 'layers') words.layers[name] = { front: rest[0], back: rest[1] };
        }
        return words;
    }
    // What the dials show at the moment shown, in a visitor's words (`Readings`): { setting,
    // moon, sun, metonic, games, saros, nextEclipse, b1 }, each a short text.
    shownReadings() {
        return Object.fromEntries(this.#text(this.x.wc_shown_readings()).split('\n').map(line => line.split('\t')));
    }
    // Guide mode (step 80b). `guideText` reads the cards file (the Mac's `guide.md`, as fetched)
    // and keeps it, and gives { cards: [{ name, label, face }], unknown:
    // [headings that name no card] }, the cards in `GUIDE_CARDS`' order, face 'front', 'back' or
    // null. `guideCard` gives one card at the moment shown with the settings held: { title,
    // paragraphs, note (or null), reading: [lines] } (`ShownGuide` in Sources/WebCore).
    guideText(markdown) { return this.#guideCards(this.#withText(markdown, (t, tl) => this.x.wc_guide_text(t, tl))); }
    #guideCards(code) {
        const list = { cards: [], unknown: [] };
        for (const line of this.#text(code).split('\n')) {
            const [kind, ...rest] = line.split('\t');
            if (kind === 'card') list.cards.push({ name: rest[0], label: rest[1], face: rest[2] || null });
            else if (kind === 'unknown') list.unknown.push(rest[0]);
        }
        return list;
    }
    guideCard(name) {
        const code = GUIDE_CARDS.indexOf(name);
        if (code < 0) throw new CoreError(`no guide card ${name}: ${GUIDE_CARDS.join(', ')}`);
        const card = { title: '', paragraphs: [], note: null, reading: [] };
        for (const line of this.#text(this.x.wc_guide(code)).split('\n')) {
            const at = line.indexOf('\t'), kind = line.slice(0, at), text = line.slice(at + 1);
            if (kind === 'title') card.title = text;
            else if (kind === 'paragraph') card.paragraphs.push(text);
            else if (kind === 'note') card.note = text;
            else if (kind === 'reading') card.reading.push(text);
        }
        return card;
    }

    // The readout `--readout` prints at the moment shown with the settings held.
    shownReadout() { return this.#text(this.x.wc_shown_readout()); }

    // The reconstruction settings, held by the core (`ShownSettings`): `setting` takes one of the
    // Mac's setting commands (`dragon-hand off`, `anchor 2026-12-15`, `reset`, `defaults`) and
    // throws a CoreError, changing nothing, if refused. Both return { choices: { <setting>: n },
    // sunDistance, lastReset, lastStep, anchor, anchorAllowed, inUse }: each `Setting`'s choice
    // (0 its first), the Sun distance and the dates only while they apply.
    setting(line) { return this.#settings(this.#withText(line, (l, ll) => this.x.wc_setting(l, ll))); }
    settings() { return this.#settings(this.x.wc_settings()); }
    #settings(code) {
        const fields = Object.fromEntries(this.#text(code).split('\n').map(line => line.split('\t')));
        const choices = {};
        for (const { name } of this.settingWords().settings) choices[name] = Number(fields[name]);
        return { choices, sunDistance: fields.sunDistance, lastReset: fields.lastReset, lastStep: fields.lastStep,
                 anchor: fields.anchor, anchorAllowed: fields.anchorAllowed === '1',
                 inUse: fields.inUse ? fields.inUse.split(', ') : [] };
    }
    // The Settings drawer's words, Mechanism's (`Setting`): { settings: [{ name, title,
    // alternative, action, note, choices }], alternativesNote, anchorRangeNote }, in the Mac
    // panel's order. Read once and kept: they never change.
    settingWords() {
        if (this.#settingWords) return this.#settingWords;
        const words = { settings: [] };
        for (const line of this.#text(this.x.wc_setting_words()).split('\n')) {
            const [kind, ...rest] = line.split('\t');
            if (kind === 'setting') {
                const [name, title, alternative, action, note] = rest;
                words.settings.push({ name, title, alternative: alternative === '1', action: action || null, note, choices: [] });
            } else if (kind === 'choice') {
                words.settings.find(s => s.name === rest[0]).choices.push(rest[1]);
            } else {
                words[kind] = rest[0];
            }
        }
        return (this.#settingWords = words);
    }
    #settingWords = null;
    // The credits (Markdown) and the license line (`Credits`): { markdown, copyright }.
    credits() {
        const text = this.#text(this.x.wc_credits());
        const at = text.lastIndexOf('\n\n');
        return { markdown: text.slice(0, at), copyright: text.slice(at + 2) };
    }

    // The moment shown, held by the core as an exact fraction (`ShownMoment`), and its moves.
    // Each returns what the page shows of it: { field, label, b1, a1, stopped } (the date
    // field's text, the label above the bar, b1's and a1's angles in radians clockwise, and
    // whether a run stopped at an end), or throws a CoreError leaving the moment as it was.
    show(date) { return this.#withText(date, (d, dl) => this.#shown(this.x.wc_show(d, dl))); }
    // `count` days, months or years, back when negative.
    step(count, unit) {
        const units = ['day', 'month', 'year'];
        if (!units.includes(unit)) throw new CoreError(`no unit ${unit}: ${units.join(', ')}`);
        return this.#shown(this.x.wc_step(whole32(count, 'a step'), units.indexOf(unit)));
    }
    // The crank turned numerator/denominator times; clockwise (forward) when positive.
    crank(numerator, denominator = 1) {
        return this.#shown(this.x.wc_crank(whole32(numerator, 'turns'), whole32(denominator, 'turns')));
    }
    epoch() { return this.#shown(this.x.wc_epoch()); }
    // The next notable moment after the one shown, found by the mechanism (`NotableMoment`):
    // `full-moon`, `new-moon`, `lunar-eclipse`, `solar-eclipse`, `olympia`, `mars-retrograde`.
    moment(name) { return this.#withText(name, (n, nl) => this.#shown(this.x.wc_moment(n, nl))); }
    // The Moments list from the moment shown, with the settings held (`MomentLine`): [{ name,
    // title, day, available, commands }], `day` the event's day (`AD 2026 Dec 31`), a fixed text
    // or why there is none, `commands` the Mac's command words the line runs, in order.
    moments() {
        return this.#text(this.x.wc_moments()).split('\n').map(line => {
            const [name, title, day, available, commands] = line.split('\t');
            return { name, title, day, available: available === '1', commands: commands.split('|') };
        });
    }
    now() { return this.#shown(this.x.wc_now(Date.now())); }
    shown() { return this.#shown(this.x.wc_shown()); }
    // A run: `runStart` marks where it starts (again after any other move while running), and
    // `runTo` moves to where it has got `milliseconds` later at `speed` ({ numerator, denominator }
    // days a second).
    runStart() { return this.#shown(this.x.wc_run_start()); }
    runTo(milliseconds, speed) {
        return this.#shown(this.x.wc_run(milliseconds, whole32(speed.numerator, 'a speed'), whole32(speed.denominator, 'a speed')));
    }
    // The Mac's speeds (`Run.presets`): [{ name, numerator, denominator }], slowest first.
    speeds() {
        return this.#text(this.x.wc_speeds()).split('\n').map(line => {
            const [name, numerator, denominator] = line.split('\t');
            return { name, numerator: Number(numerator), denominator: Number(denominator) };
        });
    }

    #shown(code) {
        const [field, label, b1, a1, stopped] = this.#text(code).split('\n');
        return { field, label, b1: Number(b1), a1: Number(a1), stopped: stopped === '1' };
    }

    // The last answer read as parts (`PartWords`).
    #readParts() {
        this.#collectLeftOff();
        const length = this.x.wc_answer_length();
        const count = this.#words().getUint32(0, true);
        const wordBytes = 4 + count * PART_STRIDE * 4;
        if (length < wordBytes) this.#expectLength(length, wordBytes, 'the parts');
        const all = new Float32Array(this.#copy(4, count * PART_STRIDE * 4));
        const ints = new Int32Array(all.buffer);
        // No parts, no names: an empty text is not one empty name.
        const names = count ? new TextDecoder().decode(this.#copy(wordBytes, length - wordBytes)).split('\n') : [];
        if (names.length !== count) throw new CoreError(`${count} parts but ${names.length} names: core.js and PartWords disagree`);
        const parts = [];
        for (let i = 0; i < count; i++) {
            const at = i * PART_STRIDE;
            const boards = [];
            for (let b = 0; b < ints[at + 27]; b++) {
                const s = at + 34 + 9 * b;
                boards.push({ min: [...all.subarray(s, s + 3)], max: [...all.subarray(s + 3, s + 6)],
                              grain: [...all.subarray(s + 6, s + 9)] });
            }
            parts.push({
                name: names[i],
                mesh: ints[at],
                stamp: ints[at + 1] < 0 ? null : ints[at + 1],
                evidence: EVIDENCE[ints[at + 2]],
                transform: all.slice(at + 3, at + 19),
                material: { baseColor: [...all.subarray(at + 19, at + 22)], metallic: all[at + 22],
                            roughness: all[at + 23], reflectance: all[at + 24] },
                finish: { kind: ints[at + 25], seed: ints[at + 26] >>> 0, boards },
                worn: ints[at + 28] === 1,
                rubbedColor: [...all.subarray(at + 29, at + 32)],
                cutPattern: { hatch: all[at + 32], fill: all[at + 33] },
            });
        }
        return { parts, meshCount: this.meshCount(), leftOff: [...this.leftOff] };
    }

    // The design manifest, as `--design-manifest` prints it.
    designManifest() { return this.#text(this.x.wc_design_manifest()); }

    // Writes the options' numbers into the core's memory, runs `call` with their place and
    // length, and frees them.
    #withOptions(options, call) {
        const o = this.x.wc_alloc(options.length * 4);
        try {
            const view = new DataView(this.memory.buffer);
            options.forEach((n, i) => view.setInt32(o + 4 * i, whole32(n, 'an option'), true));
            return call(o, options.length);
        } finally {
            this.x.wc_free(o);
        }
    }

    // Writes the date's text and the options' numbers into the core's memory, runs `call` with
    // their places and lengths, and frees them.
    #withInputs(date, options, call) {
        return this.#withText(date, (d, dl) => this.#withOptions(options, (o, ol) => call(d, dl, o, ol)));
    }

    // Writes text into the core's memory, runs `call` with its place and length, and frees it.
    #withText(string, call) {
        const text = new TextEncoder().encode(string);
        const d = this.x.wc_alloc(text.length);
        try {
            new Uint8Array(this.memory.buffer, d, text.length).set(text);
            return call(d, text.length);
        } finally {
            this.x.wc_free(d);
        }
    }

    // A refusal (1) becomes a CoreError with the core's reason. (A trap, Swift stopping on a
    // broken precondition, is thrown by WebAssembly itself as a RuntimeError; what Swift printed
    // first is in `this.output[2]`, and the core can't be called again after it.)
    #check(code) {
        if (code !== 0) throw new CoreError(this.#answerText());
    }

    // Scene writes to standard error only what it had to leave out (lettering it couldn't
    // build: `MechanismScene.buildOnce`), once, the first time. Kept here for good, so every
    // later answer says so too (fresh-eyes review, step 74).
    leftOff = [];
    #collectLeftOff() {
        if (this.output[2]) {
            this.leftOff.push(...this.output[2].trimEnd().split('\n'));
            this.output[2] = '';
        }
    }

    #expectLength(length, expected, what) {
        if (length !== expected) throw new CoreError(`${what}: the answer is ${length} bytes, ${expected} expected: core.js and WebCore disagree`);
    }

    #text(code) {
        this.#check(code);
        return this.#answerText();
    }

    #answerText() {
        return new TextDecoder().decode(this.#copy(0, this.x.wc_answer_length()));
    }

    #words() {
        return new DataView(this.#copy(0, Math.min(this.x.wc_answer_length(), 8)));
    }

    // `length` bytes of the last answer from `start`, copied out of the core's memory, which the
    // next call may move or overwrite.
    #copy(start, length) {
        const at = this.x.wc_answer();
        return this.memory.buffer.slice(at + start, at + start + length);
    }
}

export { Exit };

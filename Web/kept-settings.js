// The web viewer's settings kept between visits and shared by link (step 77b), as the Mac's
// `SavedSettings` keeps the Settings panel's choices and its command line overrides them for one
// launch. Settings are named as the Mac's command-line options without their dashes, with the
// same values (`dragon-hand=off`, `moon-phase=carman-di-cocco`, `sun-distance=40`), so a link
// reads like the Mac's command line, and each turns into the Mac's command for it
// (`dragon-hand off`), which the page runs through the same checks as a click.
//
// Kept between visits: every setting below, the Views drawer's plates, look, hidden hypotheticals
// and part stamps among them, as the Mac keeps them (step 78); not one train or Explode. The time is kept only as Faithful: a visitor who
// leaves it re-anchored is re-anchored to the day of each visit (docs/plan.md, batch 11), so the
// anchor's date is never kept. A link also carries the date shown, the face in view and the guide card.
//
// A link, and what a browser kept, are input someone else could have written (CLAUDE.md,
// "Exposure"): only the names below are read, each value must be short printable text, and its
// meaning is checked where the command runs (the core, or the page's `perform`). Nothing from
// either reaches the page as HTML. Pure functions: the page passes the address and the kept text
// in, so `Web/check-kept-settings.mjs` checks them in Node.

// The settings, in the order they're applied: the machine, then its calibration, then the look.
// `moon-phase` and `sun-distance` go together as one command.
export const SETTINGS = ['calendar-ring', 'moon-phase', 'sun-distance', 'moon-cylinder', 'dragon-hand', 'knob',
                         'planet-calibration', 'pointer-reset', 'leap-step', 'anchor', 'lettering', 'plates',
                         'colors', 'hypothetical', 'labels', 'shadows', 'occlusion', 'b1'];
// Carried only by a link: the date shown (`date` takes any form `DateEntry` reads), the face, and
// the guide card shown (step 80b; checked against the cards' names where the page runs it).
export const LINK_ONLY = ['date', 'view', 'guide'];
// The page's own switches, with no command in the core or the Mac (Settings' b1 angle).
const PAGE_ONLY = ['b1'];

// Long enough for every plate's name in one `plates` list (74 characters) and any date the date
// field writes; chosen (steps 77b, 78): the core's `anchor` refuses a date over 64 bytes anyway.
const LONGEST = 96;
const plain = value => typeof value === 'string' && value.length > 0 && value.length <= LONGEST
    && /^[\x20-\x7e]+$/.test(value) && value.trim() === value;

// The settings an address gives (`location.search`), known names only, each plain.
export function fromLink(search) {
    const query = new URLSearchParams(search);
    const values = {};
    for (const name of [...SETTINGS, ...LINK_ONLY]) {
        const value = query.get(name);
        if (plain(value)) values[name] = value;
    }
    return values;
}

// The address without the settings a link carried, keeping anything else (the test settings,
// bench.js), so a reload doesn't override again what the visitor has changed since.
export function withoutLink(search) {
    const query = new URLSearchParams(search);
    for (const name of [...SETTINGS, ...LINK_ONLY]) query.delete(name);
    const rest = query.toString();
    return rest ? `?${rest}` : '';
}

// The settings a browser kept (the JSON `remembered` makes), known names only; anything damaged
// is left out, as the Mac falls back to the default for a saved value it refuses.
export function fromKept(text) {
    let kept;
    try { kept = JSON.parse(text ?? '{}'); } catch { return {}; }
    if (!kept || typeof kept !== 'object' || Array.isArray(kept)) return {};
    const values = {};
    for (const name of SETTINGS) if (plain(kept[name])) values[name] = kept[name];
    if (values.anchor !== undefined && values.anchor !== 'faithful') delete values.anchor;
    return values;
}

// What a visit opens with: the kept settings, each replaced by the link's where it gives one. The
// Sun's distance belongs to its Moon phase: a link's Moon phase replaces the kept distance too,
// and a link's distance alone goes with the kept Moon phase.
export function opening(kept, link) {
    const values = { ...kept };
    if ('moon-phase' in link) delete values['sun-distance'];
    return { ...values, ...link };
}

// The commands for the settings given, in `SETTINGS`' order: the Mac's command words. The date,
// the face and the page's own switches aren't among them: the page sets those itself.
export function commands(values) {
    const lines = [];
    for (const name of SETTINGS) {
        const value = values[name];
        if (value === undefined || name === 'sun-distance' || PAGE_ONLY.includes(name)) continue;
        if (name === 'moon-phase' && value === 'carman-di-cocco' && values['sun-distance'] !== undefined) {
            lines.push(`moon-phase carman-di-cocco ${values['sun-distance']}`);
        } else {
            lines.push(`${name} ${value}`);
        }
    }
    return lines;
}

// The kept settings after a command the visitor gave was taken (`dragon-hand off`); a command
// that sets nothing kept (a date, `reset`) leaves them. `defaults` forgets them all; re-anchoring
// forgets the time, so the next visit is re-anchored to its own day.
export function remembered(kept, line) {
    const [word, ...rest] = line.trim().split(/\s+/);
    const argument = rest.join(' ');
    const values = { ...kept };
    if (word === 'defaults') return {};
    if (word === 'moon-phase') {
        values['moon-phase'] = rest[0];
        if (rest[1] !== undefined) values['sun-distance'] = rest[1];
        else delete values['sun-distance'];
    } else if (word === 'anchor') {
        if (argument === 'faithful') values.anchor = 'faithful';
        else delete values.anchor;
    } else if (SETTINGS.includes(word) && word !== 'sun-distance' && plain(argument)) {
        values[word] = argument;
    }
    return values;
}

// The address of a link to the settings given (`?dragon-hand=off&date=…`): each one that differs
// from `defaults`, in `SETTINGS`' order, then the date and the face if given.
export function linkFor(values, defaults) {
    const query = new URLSearchParams();
    for (const name of [...SETTINGS, ...LINK_ONLY]) {
        if (values[name] !== undefined && values[name] !== defaults[name]) query.set(name, values[name]);
    }
    const text = query.toString();
    return text ? `?${text}` : '';
}

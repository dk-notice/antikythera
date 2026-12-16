// Checks the web viewer's kept and shared settings (Web/kept-settings.js, step 77b) in Node with
// no packages, from the repository's root:
//
//   node Web/check-kept-settings.mjs
//
// Prints `same` or `DIFFERS` for each check and exits 1 if any differs. What the commands then
// do is the core's and the page's checks; this covers which settings a link or a browser's kept
// text gives, and what Copy Link writes.
import { fromLink, withoutLink, fromKept, opening, commands, remembered, linkFor } from './kept-settings.js';
import { PLATES } from './core/core.js';

let differing = 0;
function check(what, got, wanted) {
    const same = JSON.stringify(got) === JSON.stringify(wanted);
    if (!same) differing++;
    console.log(`${what.padEnd(64)} ${same ? 'same' : 'DIFFERS'}${same ? '' : `  got ${JSON.stringify(got)}, wanted ${JSON.stringify(wanted)}`}`);
}

// A link: known names only, each short printable text; the date's spaces arrive as `+`.
check('a link gives its known settings, date and face',
      fromLink('?dragon-hand=off&date=205+BC+May+12&view=back&shadows=off'),
      { 'dragon-hand': 'off', shadows: 'off', date: '205 BC May 12', view: 'back' });
check('a link\'s unknown names are ignored', fromLink('?colour=red&bench&dpr=1.5'), {});
check('a link\'s empty, long, padded or control-character values are ignored',
      fromLink(`?knob=&anchor=${'9'.repeat(97)}&lettering=%20english&shadows=off%0Areset&dragon-hand=%3Cb%3E`),
      { 'dragon-hand': '<b>' });
check('the address keeps the test settings when the link\'s are taken out',
      withoutLink('?dragon-hand=off&bench&dpr=1.5&date=2026-12-15'), '?bench=&dpr=1.5');
check('an address with only a link\'s settings comes back empty', withoutLink('?view=back'), '');

// What a browser kept: damaged text gives nothing; a re-anchored date is never read back.
check('kept settings come back', fromKept('{"knob":"wood","lettering":"english"}'), { knob: 'wood', lettering: 'english' });
check('damaged kept text gives nothing', fromKept('{"knob":'), {});
check('kept text that isn\'t an object gives nothing', fromKept('["knob"]'), {});
check('nothing kept gives nothing', fromKept(null), {});
check('a kept date, face, number or anchor date is left out',
      fromKept('{"date":"2026-12-15","view":"back","knob":3,"anchor":"2026-12-15"}'), {});
check('a kept Faithful comes back', fromKept('{"anchor":"faithful"}'), { anchor: 'faithful' });

// A visit opens with the kept settings, the link's winning; the Moon phase pair goes as one.
check('the link wins over the kept', opening({ knob: 'wood', shadows: 'off' }, { knob: 'bronze' }),
      { knob: 'bronze', shadows: 'off' });
check('a link\'s Moon phase replaces the kept Sun distance',
      opening({ 'moon-phase': 'carman-di-cocco', 'sun-distance': '40' }, { 'moon-phase': 'differential' }),
      { 'moon-phase': 'differential' });

check('a link\'s Sun distance alone goes with the kept Moon phase',
      commands(opening({ 'moon-phase': 'carman-di-cocco', 'sun-distance': '40' }, { 'sun-distance': '100' })),
      ['moon-phase carman-di-cocco 100']);

// The commands, in the order applied; the Sun distance joins its Moon phase.
check('the commands come in the settings\' order, the Mac\'s words',
      commands({ shadows: 'off', 'sun-distance': '40', 'moon-phase': 'carman-di-cocco', anchor: 'faithful', b1: 'on', date: 'x', view: 'back' }),
      ['moon-phase carman-di-cocco 40', 'anchor faithful', 'shadows off']);
check('a Sun distance without Carman & Di Cocco sends nothing', commands({ 'sun-distance': '40' }), []);

// What is kept after each of the visitor's commands.
check('a setting is kept', remembered({}, 'dragon-hand off'), { 'dragon-hand': 'off' });
check('Carman & Di Cocco keeps its Sun distance', remembered({}, 'moon-phase carman-di-cocco 40'),
      { 'moon-phase': 'carman-di-cocco', 'sun-distance': '40' });
check('the differential forgets the Sun distance',
      remembered({ 'moon-phase': 'carman-di-cocco', 'sun-distance': '40' }, 'moon-phase differential'),
      { 'moon-phase': 'differential' });
check('Faithful is kept; re-anchoring forgets it',
      [remembered({}, 'anchor faithful'), remembered({ anchor: 'faithful' }, 'anchor AD 2026 Dec 15 13:21:00')],
      [{ anchor: 'faithful' }, {}]);
check('a date, a reset or a face keeps nothing new', ['date 2026-12-15', 'reset', 'view back', 'step-ring']
      .reduce(remembered, { knob: 'wood' }), { knob: 'wood' });
check('Restore Defaults forgets everything', remembered({ knob: 'wood', anchor: 'faithful' }, 'defaults'), {});

// Copy Link: only what differs from the defaults, in order, the date and face last.
check('a link holds only what differs from the defaults',
      linkFor({ 'dragon-hand': 'off', knob: 'bronze', view: 'back', date: '205 BC May 12', lettering: 'english' },
              { 'dragon-hand': 'on', knob: 'bronze', lettering: 'greek' }),
      '?dragon-hand=off&lettering=english&date=205+BC+May+12&view=back');
check('the defaults give an empty link', linkFor({ knob: 'bronze' }, { knob: 'bronze' }), '');
check('a link read back gives what was written',
      fromLink(linkFor({ anchor: 'AD 2026 Dec 15 13:21:00', 'sun-distance': '40' }, {})),
      { 'sun-distance': '40', anchor: 'AD 2026 Dec 15 13:21:00' });

// The Views drawer's choices (step 78): kept and linked as the Mac keeps them; one train isn't.
// Every plate, from core.js's list (held to Swift's `Plate` by CoreLayoutTests), so a new plate
// that makes the longest list pass the values' length cap fails here (fresh-eyes review, step 79).
const everyPlate = [...PLATES].sort().join(',');
check('a link carries the views, every plate\'s name in one list',
      fromLink(`?plates=${everyPlate}&colors=evidence&hypothetical=hidden&labels=on&train=saros`),
      { plates: everyPlate, colors: 'evidence', hypothetical: 'hidden', labels: 'on' });
check('the views are kept; one train isn\'t', ['plates none', 'colors marked', 'labels on', 'train saros']
      .reduce(remembered, {}), { plates: 'none', colors: 'marked', labels: 'on' });
check('the views come after the dial text, as the Mac\'s words',
      commands({ labels: 'on', plates: 'none', lettering: 'english', colors: 'evidence', hypothetical: 'hidden' }),
      ['lettering english', 'plates none', 'colors evidence', 'hypothetical hidden', 'labels on']);

// The guide card (step 80b): carried by a link, never kept, written last by Copy Link.
check('a link carries the guide card', fromLink('?guide=saros&view=back'), { view: 'back', guide: 'saros' });
check('the guide card isn\'t kept', [fromKept('{"guide":"saros"}'), remembered({}, 'guide saros')], [{}, {}]);
check('the guide card comes last in a link', linkFor({ guide: 'moon', date: '2026-12-15', knob: 'bronze' }, {}),
      '?knob=bronze&date=2026-12-15&guide=moon');
check('the guide card sends no command of its own', commands({ guide: 'saros' }), []);

process.exit(differing ? 1 : 0);

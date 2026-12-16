// Checks an assembled site (Web/assemble-site.sh) in Node with no packages, before it is
// published: every JavaScript file, and the page's own module script, parses; every module
// they import is in the site; and so is every file the page fetches. A syntax error or a module the assembly didn't copy would
// otherwise publish a blank page with every other check passing (fresh-eyes review, step 79).
// The shaders are compiled only by a browser: Web/renderer/check.py, by hand.
//
//   node Web/check-site.mjs <folder>       e.g. node Web/check-site.mjs build/site
//
// Prints `same` or `DIFFERS` for each check and exits 1 if any differs.
import { readFileSync, readdirSync, existsSync, writeFileSync, mkdtempSync, rmSync } from 'node:fs';
import { join, dirname, relative, resolve } from 'node:path';
import { tmpdir } from 'node:os';
import { execFileSync } from 'node:child_process';

const site = resolve(process.argv[2] ?? '');
if (!process.argv[2] || !existsSync(join(site, 'index.html'))) {
    console.error('usage: node Web/check-site.mjs <assembled site folder>');
    process.exit(2);
}

let differing = 0;
function report(what, problems) {
    console.log(`${what.padEnd(60)} ${problems.length ? 'DIFFERS' : 'same'}`);
    for (const problem of problems) console.log(`    ${problem}`);
    if (problems.length) differing += 1;
}

function filesIn(folder) {
    return readdirSync(folder, { withFileTypes: true }).flatMap(entry =>
        entry.isDirectory() ? filesIn(join(folder, entry.name)) : [join(folder, entry.name)]);
}

// The page's module scripts, each written out as a module of its own beside the page, so its
// imports resolve as the browser resolves them.
const page = readFileSync(join(site, 'index.html'), 'utf8');
const inline = [...page.matchAll(/<script type="module">([\s\S]*?)<\/script>/g)].map(m => m[1]);
const scratch = mkdtempSync(join(tmpdir(), 'check-site-'));
const sources = filesIn(site).filter(f => f.endsWith('.js'))
    .map(file => ({ name: relative(site, file), file, text: readFileSync(file, 'utf8') }));
inline.forEach((text, i) => sources.push({ name: `index.html, module script ${i + 1}`, file: join(site, 'index.html'), text }));

// Parses: `node --check` on each, as a module.
const unparsed = [];
for (const [i, source] of sources.entries()) {
    const copy = join(scratch, `${i}.mjs`);
    writeFileSync(copy, source.text);
    try {
        execFileSync(process.execPath, ['--check', copy], { stdio: 'pipe' });
    } catch (error) {
        unparsed.push(`${source.name}: ${String(error.stderr).split('\n').find(line => /Error/.test(line)) ?? 'does not parse'}`);
    }
}
rmSync(scratch, { recursive: true, force: true });
report(`every script parses: ${sources.length}`, unparsed);

// Every relative import, static or dynamic, names a file in the site.
const missing = [];
for (const source of sources) {
    // Comments out first, so a path named in one isn't taken for an import.
    const code = source.text.replace(/\/\*[\s\S]*?\*\//g, '').replace(/(^|[^:'"`])\/\/.*$/gm, '$1');
    const imports = [...code.matchAll(/(?:\bfrom\s*|\bimport\s*\(\s*|\bimport\s+)['"](\.{1,2}\/[^'"]+)['"]/g)];
    for (const [, path] of imports) {
        const file = path.replace(/[?#].*$/, '');
        if (!existsSync(join(dirname(source.file), file))) missing.push(`${source.name} imports ${path}`);
    }
}
report('every module imported is in the site', missing);

// Every file the page's own scripts fetch by a written path (the core, the guide's cards file:
// step 80b) is in the site: a fetch resolves against the page's address, so beside index.html.
const unfetched = [];
for (const text of inline) {
    for (const [, path] of text.matchAll(/\bfetch\(\s*['"]([^'"]+)['"]/g)) {
        if (!existsSync(join(site, path.replace(/[?#].*$/, '')))) unfetched.push(`index.html fetches ${path}`);
    }
}
report('every file the page fetches is in the site', unfetched);

process.exit(differing ? 1 : 0);

// Runs the WebAssembly probe through wasi.js (the page's own shim) for a set of dates and compares
// each readout with the Mac app's `--readout`, line for line. Node only, no packages:
//
//   node Web/readout-probe/compare.mjs [<probe.wasm>] [<Antikythera binary>]
//
// Defaults: Web/readout-probe/.build/probe.wasm (from build.sh) and .build/release/Antikythera,
// both built first (docs/features/web-core.md). Exits 1 if any date differs.
import { readFile } from 'node:fs/promises';
import { execFileSync } from 'node:child_process';
import { runCommand } from './wasi.js';

const [wasmPath = 'Web/readout-probe/.build/probe.wasm',
       appPath = '.build/release/Antikythera'] = process.argv.slice(2);
// The epoch, an eclipse in the Saros dial's first cycle, J2000, a recent date, and both ends of
// the range the app accepts (state.md, "Dates run from 4713 BC to the end of AD 999,999").
const dates = ['-204-05-12', '-207-02-16T19:14', '2000-01-01T12:00', '2026-12-14',
               '-4712-01-01', '999999-12-31T23:59'];

const module = await WebAssembly.compile(await readFile(wasmPath));
let differing = 0;
for (const date of dates) {
    const mac = execFileSync(appPath, ['--readout', '--date', date], { encoding: 'utf8' });
    const { stdout } = await runCommand(module, [date]);
    // The probe adds one ModernSky line after the readout; the rest must match exactly.
    const lines = stdout.trimEnd().split('\n');
    const modernSky = lines.pop();
    const web = lines.join('\n') + '\n';
    const same = web === mac;
    if (!same) differing++;
    console.log(`${date.padEnd(20)} ${same ? 'same' : 'DIFFERS'} (${mac.trimEnd().split('\n').length} lines)  ${modernSky}`);
    if (!same) {
        const macLines = mac.split('\n');
        web.split('\n').forEach((line, i) => {
            if (line !== macLines[i]) console.log(`  mac: ${macLines[i]}\n  web: ${line}`);
        });
    }
}
process.exit(differing ? 1 : 0);

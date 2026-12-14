// Just enough of WASI (preview 1, the system interface Swift's WebAssembly programs call) to run
// the readout probe: arguments in, standard output and standard error out, the clock and random
// bytes. Every other call (files, directories, polling) answers "not supported", so the probe can
// read nothing from the machine it runs on. Shared by index.html (the browser) and compare.mjs
// (Node), so the comparison checks the same code the page runs. No libraries.

const SUCCESS = 0, BADF = 8, NOSYS = 52;

class Exit extends Error {
    constructor(code) { super(`exit ${code}`); this.code = code; }
}

// Runs one instance of `module` (a compiled WebAssembly.Module) with `args` (argv[1...]) and
// returns what it printed: { stdout, stderr, code }.
export async function runCommand(module, args) {
    const argv = ['ReadoutProbe', ...args].map(a => new TextEncoder().encode(a + '\0'));
    const out = { 1: [], 2: [] };
    let memory;
    const view = () => new DataView(memory.buffer);
    const bytes = () => new Uint8Array(memory.buffer);

    const calls = {
        args_sizes_get(countPtr, sizePtr) {
            view().setUint32(countPtr, argv.length, true);
            view().setUint32(sizePtr, argv.reduce((n, a) => n + a.length, 0), true);
            return SUCCESS;
        },
        args_get(pointersPtr, bufferPtr) {
            for (const [i, a] of argv.entries()) {
                view().setUint32(pointersPtr + 4 * i, bufferPtr, true);
                bytes().set(a, bufferPtr);
                bufferPtr += a.length;
            }
            return SUCCESS;
        },
        environ_sizes_get(countPtr, sizePtr) {
            view().setUint32(countPtr, 0, true);
            view().setUint32(sizePtr, 0, true);
            return SUCCESS;
        },
        environ_get() { return SUCCESS; },
        fd_write(fd, iovsPtr, iovsCount, writtenPtr) {
            if (!(fd in out)) return BADF;
            let written = 0;
            for (let i = 0; i < iovsCount; i++) {
                const start = view().getUint32(iovsPtr + 8 * i, true);
                const length = view().getUint32(iovsPtr + 8 * i + 4, true);
                out[fd].push(bytes().slice(start, start + length));
                written += length;
            }
            view().setUint32(writtenPtr, written, true);
            return SUCCESS;
        },
        fd_fdstat_get(fd, statPtr) {
            if (fd > 2) return BADF;
            bytes().fill(0, statPtr, statPtr + 24);
            view().setUint8(statPtr, 2); // a character device, as a terminal is
            return SUCCESS;
        },
        fd_prestat_get() { return BADF; }, // no folders are opened to the program
        clock_time_get(_clock, _precision, timePtr) {
            view().setBigUint64(timePtr, BigInt(Math.round(Date.now() * 1e6)), true);
            return SUCCESS;
        },
        clock_res_get(_clock, resolutionPtr) {
            view().setBigUint64(resolutionPtr, 1000000n, true);
            return SUCCESS;
        },
        random_get(bufferPtr, length) {
            crypto.getRandomValues(bytes().subarray(bufferPtr, bufferPtr + length));
            return SUCCESS;
        },
        proc_exit(code) { throw new Exit(code); },
    };
    // Whatever else the module imports answers "not supported".
    const wasi = {};
    for (const { module: from, name } of WebAssembly.Module.imports(module)) {
        if (from === 'wasi_snapshot_preview1') wasi[name] = calls[name] ?? (() => NOSYS);
    }

    const instance = await WebAssembly.instantiate(module, { wasi_snapshot_preview1: wasi });
    memory = instance.exports.memory;
    let code = 0;
    try {
        instance.exports._start();
    } catch (error) {
        if (!(error instanceof Exit)) throw error;
        code = error.code;
    }
    const text = chunks => new TextDecoder().decode(
        chunks.reduce((all, c) => { const joined = new Uint8Array(all.length + c.length); joined.set(all); joined.set(c, all.length); return joined; }, new Uint8Array()));
    return { stdout: text(out[1]), stderr: text(out[2]), code };
}

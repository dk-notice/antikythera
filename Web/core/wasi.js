// Just enough of WASI (preview 1, the system interface Swift's WebAssembly programs call) for the
// portable core: standard output and standard error collected, the clock and random bytes. Every
// other call (files, directories, polling) is refused, so the core can read nothing from the
// machine it runs on. Grown from step 68's readout probe, which ran a program once; the core is
// loaded once and called many times (core.js). No libraries.

const SUCCESS = 0, BADF = 8, NOSYS = 52;

export class Exit extends Error {
    constructor(code) { super(`exit ${code}`); this.code = code; }
}

// The imports `module` asks of WASI, answered against the memory `memory()` returns (known
// only once the instance exists). What the core prints is appended to `output[1]` (standard
// output) and `output[2]` (standard error), as text.
export function wasiImports(module, memory, output) {
    const view = () => new DataView(memory().buffer);
    const bytes = () => new Uint8Array(memory().buffer);
    const decoder = new TextDecoder();

    const calls = {
        args_sizes_get(countPtr, sizePtr) {
            view().setUint32(countPtr, 0, true);
            view().setUint32(sizePtr, 0, true);
            return SUCCESS;
        },
        args_get() { return SUCCESS; },
        environ_sizes_get(countPtr, sizePtr) {
            view().setUint32(countPtr, 0, true);
            view().setUint32(sizePtr, 0, true);
            return SUCCESS;
        },
        environ_get() { return SUCCESS; },
        fd_write(fd, iovsPtr, iovsCount, writtenPtr) {
            if (!(fd in output)) return BADF;
            let written = 0;
            for (let i = 0; i < iovsCount; i++) {
                const start = view().getUint32(iovsPtr + 8 * i, true);
                const length = view().getUint32(iovsPtr + 8 * i + 4, true);
                output[fd] += decoder.decode(bytes().slice(start, start + length));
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
        fd_prestat_get() { return BADF; }, // no folders are opened to the core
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
    return { wasi_snapshot_preview1: wasi };
}

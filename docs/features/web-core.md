# The core in WebAssembly

## What it does

Mechanism and ModernSky, the modules that compute every reading, build to WebAssembly and run in
a browser. A probe page shows the readout for a typed date, the same text the Mac app's
`--readout --date` prints, computed by the same Swift code. This is the first part of the web
version (`docs/plan.md`, batches 10 and 11). Geometry and the scene follow in steps 69 to 73.

## How to use it

Install the toolchain once ([howto.md](../howto.md#webassembly-toolchain)), then from the
repository root:

```
Web/readout-probe/build.sh                     # Web/readout-probe/.build/probe.wasm
swift build -c release                         # the Mac app, to compare with
node Web/readout-probe/compare.mjs             # each date's readout against --readout
python3 -m http.server 8765 --bind 127.0.0.1 --directory Web/readout-probe
```

Then open `http://127.0.0.1:8765/` and type a date in the app's form (`-204-05-12`,
`2000-01-01T12:00`). Node has to be installed, but no npm packages are used.
`compare.mjs` prints `same` or `DIFFERS` for each of six dates: the epoch, an eclipse in the
Saros dial's first cycle, J2000, a recent date, and both ends of the date range. It also prints
the probe's one ModernSky line (ΔT) and exits 1 if any date differs.

## How it works

- **The probe** (`Web/readout-probe/`) is a separate Swift package that uses the main package's
  `Mechanism` and `ModernSky` library products, so the Mac app's package gains no target. Its
  `main.swift` prints `Readout.text` for its argument's date, then one line from `DeltaT`.
- **`Readout` lives in Mechanism**, not the App, so both builds print exactly the same text. The
  one App-only part, turning the system clock's date into a moment, is in the App's
  `MomentFromClock.swift`.
- **No Foundation** in Mechanism or ModernSky: only the C library's math functions, imported as
  `Darwin` on the Mac, `Glibc` on Linux and `WASILibc` in WebAssembly. `Readout` writes its
  decimals itself: an exact whole count of the last decimal place, written out with the point
  (`Readout.written`).
- **`wasi.js`** is our own small WASI layer (WASI is the system interface Swift's WebAssembly
  programs call). It passes the date in, collects what the program prints, and gives the clock
  and random bytes. Every file or directory call is refused, so the probe can read
  nothing from the machine. The page and `compare.mjs` share it, so the comparison checks the
  same code the page runs.
- **Measured sizes** (Swift 6.4.2, `-c release`, debug info stripped by `build.sh`):

  | Build | Raw | gzip -9 | Brotli 11 |
  |---|---|---|---|
  | With full Foundation (before this step) | 61.1 MB | 20.3 MB | 13.3 MB |
  | No Foundation (now) | 10.2 MB | 2.75 MB | 1.9 MB |
  | An empty Swift program, for scale | 7.2 MB | 1.9 MB | |

  The 18 MB difference is Foundation's international-text data, pulled in by
  `String(format:)` alone. `FoundationEssentials` measured the same as no Foundation (2.75 MB),
  but it lacks `String(format:)` too, so it saved no work.
- **First load:** compiling takes 18 ms in Node and under 0.1 s in Chrome (fetch and compile of
  the unstripped 61 MB file from this Mac), so the download is what counts: 2.75 MB is about
  0.9 s at 25 Mbit/s. The studio light (`studio_small_09_2k.hdr`, 4.6 MB gzipped) adds about
  1.5 s when step 75 loads it. No font file is loaded: since step 70 the letters ship as baked
  outlines compiled into Geometry, whole character ranges ([lettering.md](lettering.md)) but far
  smaller than Aegean's 1.3 MB gzipped.

## Files

- `Web/readout-probe/Package.swift`, `Web/readout-probe/Sources/ReadoutProbe/main.swift`: the
  probe.
- `Web/readout-probe/build.sh`: builds with the pinned toolchain and strips debug info.
- `Web/readout-probe/wasi.js`: the WASI layer; `index.html`: the page; `compare.mjs`: the
  comparison with `--readout`.
- `Sources/Mechanism/Readout.swift`: the readout's text and its decimal writing.
- `Sources/AntikytheraApp/MomentFromClock.swift`: the system clock's date as a moment.
- `Package.swift`: the `Mechanism` and `ModernSky` library products.
- `Tests/ArchitectureTests/ArchitectureTests.swift` (no Foundation in Mechanism, ModernSky, Geometry or Scene),
  `Tests/MechanismTests/ReadoutDecimalsTests.swift`, `Tests/AppTests/ReadoutTests.swift`.

## Known limits

- The comparison with the Mac is run by hand. No test runs the WebAssembly build. Step 73 makes
  it part of a check and step 76 runs it in CI.
- The probe prints the default options only. Re-anchoring needs the App's `Anchoring`, which
  step 73's exports take over.
- Mechanism, ModernSky, Geometry (since step 70) and Scene (since step 71) build without
  Foundation or `simd`; only Mechanism and ModernSky run in WebAssembly so far. Scene, with
  Geometry, was built to WebAssembly by hand at step 72 and compiled; nothing runs it there
  until step 73, and no test builds it.
- Load times are estimates from size and a local fetch, not a measurement over a real network.

## Decisions

- **No Foundation, only the C library's math, in Mechanism and ModernSky** (owner, 2026-12-14,
  step 68): full Foundation made the WebAssembly file 20.3 MB gzipped, over the 10 MB limit.
  `FoundationEssentials` was rejected: it is no smaller, and it doesn't exist on the Mac, so a
  Foundation-only call would pass the Mac build unseen. Done in this step rather than an
  inserted one, as the change was small (owner, 2026-12-14).
- **Exact decimals, not `printf`** (step 68): the Julian day and turns since the epoch are now
  rounded from their exact fractions, a half rounding up. On 2 of 300 sampled dates (a Julian
  day exactly halfway at the fifth decimal) this prints one digit higher than `printf` did,
  which rounded the nearest binary number, a hair below. The dials' readings are cut, as
  before, and unchanged.
- **The probe is its own package** (step 68), not a target of the main package, so the Mac app's
  `Package.swift` gains no target and `ArchitectureTests`' folder check is untouched.
- **Scene, a sixth module** (step 71; split in two, recommended, owner OK'd, 2026-12-14): what
  is drawn, between Geometry and the Renderer. Its own `Transform` stores the sixteen Floats of
  a part's place and is copied to and from Apple's `simd_float4x4` exactly. The camera's
  matrices stay in the Renderer (`CameraMatrices.swift`), as their depth range is Metal's.
- **The cut's normals through Geometry's `normalize`** (step 71), not Apple's: in a quarter
  cutaway seen from the side, 313 of 480,000 pixels along edges lying on the cut plane changed,
  by up to 34 of 255, and no test's tolerance noticed. Matching Apple's last bit would mean
  copying its chip's square-root estimate.
- **The parts placed in Scene** (step 72): every part's place for a moment, the exploded view,
  the labels and the design manifest moved from the App, so the web version places the same
  parts with the same code. Scene builds every mesh into a numbered list (`MeshList`); the Mac's
  renderer copies what was added since its last frame to the GPU, so a handle names the same
  mesh on both sides, and anything that measures meshes (the manifest, the exploded view, the
  labels) needs no GPU. `--design-manifest` now builds no renderer at all.
- **Apple's turns to the last bit** (step 72): `Transform`'s turns and products copy `simd`'s
  header formulas with the multiply-adds Apple's compiler fuses, found once by comparing 20,000
  random quaternions entry by entry; plain Swift arithmetic differed in about 40% of turns.
  `TransformTests` holds it on the Mac: 1,457 angles about each axis, their products and a point
  carried, bit for bit. With them, ten `--render` pictures (front, back, side, exploded, cutaway, labels,
  English, evidence, one train, Carman & Di Cocco with Wright's cylinder) and the design manifest
  came out byte for byte as before the move. The inverse (`PartLabels` only) is our own.
- **Toolchain:** the open-source Swift 6.4.2 through swiftly, the version Xcode 27.2 ships,
  with swift.org's WebAssembly SDK for the same version (step 68). Xcode's `swift` stays the
  default, so `scripts/test.sh` is unaffected.

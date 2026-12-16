# The Linux CI and the published site

## What it does

Every push to GitHub runs a check on GitHub's Linux machines: the portable modules' tests, the
docs and test-count checks, and the WebAssembly core built and compared with the Mac's results.
Each push to `main` that passes publishes the web viewer
([web-viewer.md](web-viewer.md)) to GitHub Pages:
**https://dk-notice.github.io/antikythera/**.

The Mac side has no CI: `scripts/test.sh` on a Mac gates every merge into `main`
([testing.md](../testing.md#ci)).

## How to use it

- See a run: the repository's Actions tab, or `gh run list --limit 5`. A session's start reports
  the last run on `main` (`scripts/session-start.py`).
- See exactly what will be published, on the Mac:

  ```
  Web/core/build.sh
  Web/assemble-site.sh build/site
  node Web/check-site.mjs build/site
  python3 -m http.server 8766 --bind 127.0.0.1 --directory build/site
  ```

  then open `http://localhost:8766` (or the desktop app's launch configuration "site").

## How it works

`.github/workflows/ci.yml` has four jobs:

| Job | Runs | On |
|---|---|---|
| `portable-tests` | `swift test` on Mechanism, ModernSky, Geometry, Scene, WebCore and `ArchitectureTests`, optimized with `assert` kept, as `scripts/test.sh` builds them | every push and pull request |
| `checks` | `scripts/check-docs.py`; `scripts/check-tests.py` against the push's previous commit (where the branch left `main` for a new branch or a pull request) | every push and pull request |
| `web` | `Web/core/build.sh`, `node Web/core/check.mjs`, `node Web/check-kept-settings.mjs`, `Web/assemble-site.sh`, `node Web/check-site.mjs` | every push and pull request |
| `deploy` | GitHub's `deploy-pages` with the assembled site | a push to `main`, once the other three passed |

- **Linux builds the package without the Mac's parts.** `Package.swift` adds Renderer, the App
  and `AppTests` only on macOS, so on Linux the package is the five portable modules and their
  tests. Their code already picks Glibc's math where Darwin's isn't there.
- **The core's check needs no Mac.** `check.mjs` compares the core's readout with the Mac's
  `--readout` stored in `Web/core/readouts.txt`; `StoredReadoutTests` (AppTests) runs each case
  through the App's own `--readout` path, so the file can't drift from the Mac app. The design
  manifest it compares with is `SceneTests`' stored one, kept true by `DesignLockTests`.
- **The toolchain is the Mac's.** Apple's official image `swift:6.4.2-noble` and swift.org's
  Swift SDK for WebAssembly, checked by the same checksum as on the Mac
  ([howto.md](../howto.md#webassembly-toolchain)). Node 24 comes from GitHub's `setup-node`: Ubuntu's own (18) reads `core.js` as CommonJS.
- **The site** is `Web/index.html` and every module beside it (`kept-settings.js`, `bench.js`), `Web/core/` (`core.js`, `wasi.js`, `core.wasm`) and
  `Web/renderer/`'s scripts and shaders, with the studio image copied in place of its link to
  `Sources/Renderer/Resources/`, and the guide's cards file, `guide.md`, likewise in place of its
  link to the Mac app's (step 80b). The checks and probe pages stay out. Before it is handed on,
  `Web/check-site.mjs` checks that every script in it, the page's own included, parses, that
  every module they import is there, and that every file the page fetches is; nothing compiles the shaders, which only a browser
  can (`Web/renderer/check.py`, by hand).
- **Analytics.** The published page counts visits with GoatCounter (dashboard:
  dk-notice.goatcounter.com). Two script tags at the top of `Web/index.html`: a setting that
  names each visit's page by `location.pathname` alone, so a shared link's settings
  ([web-viewer.md](web-viewer.md)) don't split one page into many, and GoatCounter's
  count.v5.js, pinned by its integrity hash so the browser refuses it if it ever changes. The
  script still sends the query in a field of its own (`q`, for campaign tags; it has no setting
  to stop that), with the title, referrer, screen size and a bot flag; GoatCounter's server
  sees the browser and works out the rough country from the request. It sets no cookies. It
  ignores visits from localhost, so
  local runs and the checks aren't counted, and a visitor's blocker that stops it changes
  nothing else on the page. To stop counting your own visits, open the site once with
  `#toggle-goatcounter` at the end of the address: GoatCounter keeps that one flag in the
  browser's storage, its only use of it (the same address again turns counting back on).
- **No secret is stored.** Publishing uses the job's own short-lived permission (`pages: write`,
  `id-token: write`), given only to `deploy`; the other jobs can only read the repository.

## Files

- `.github/workflows/ci.yml`: the jobs.
- `Web/assemble-site.sh`: what is published.
- `Web/core/readouts.txt` and `StoredReadoutTests`: the Mac's readouts the core is checked
  against.
- `Package.swift`: the Mac-only targets added on macOS only.

## Known limits

- The CI runs on Linux only. What needs Metal or AppKit (AppTests: rendering, the window, the
  control channel, `UniformLayoutTests`) runs only in `scripts/test.sh` on a Mac, which every
  merge requires. The tests that only read the scene's parts are in `SceneTests` since step 76c,
  so the CI covers where every part goes; how the parts look drawn it doesn't.
- `Web/renderer/check.py` (the web renderer against the Mac's pictures) needs the Mac app and
  Chrome with a GPU, so the CI doesn't run it.
- A run's result isn't waited for: sessions merge after the Mac's checks, and the next session
  reads the result when it starts. A red `main` keeps the last good site published, since
  `deploy` runs only when every check passed.
- The site needs a browser with WebGPU ([web-viewer.md](web-viewer.md#known-limits)).

## Decisions

- **Linux only** (owner, 2026-12-10): GitHub's Macs are slow and virtual with no real GPU;
  the Mac's own `scripts/test.sh` stays the gate on every merge.
- **`UniformLayoutTests` stays out of the CI** (recommended, owner OK'd, 2026-12-14): it compares
  with the Metal side's own layouts, which Linux lacks, and the Mac's run covers every merge.
- **The Mac's readouts are stored, not run** (step 76b): the Linux machine can't run the Mac app;
  a Mac test keeps the stored file true, so the check stays as strict as the live comparison.
- **GitHub's own actions, pinned to a commit**, and Apple's official image (step 76b): no
  third-party action; a moved tag can't change what runs.

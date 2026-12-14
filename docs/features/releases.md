# Releases

## What it does

Turns a tagged version into a download that opens on any Mac with Apple silicon running the app's minimum macOS (15 from v0.7.1; 27 for v0.7 and earlier):
`Antikythera-v0.5.zip`, holding `Antikythera.app` signed with a Developer ID, notarized by Apple
and stapled. The app carries its own icon (the front dial at the epoch) and its version, and a
second script puts the zip on GitHub as a draft release.

![The app icon](app-icon.png)

(A 256-pixel copy of the icon, last made before v0.6: `scripts/make-app.sh` makes the real icon
afresh at every run, in `build/icon/`, so a change to the front view needs this copy made again
from it: `sips -z 256 256 build/icon/icon.png --out docs/features/app-icon.png`.)

## How to use it

```
# 1. the version: AboutPanel.version in Sources/AntikytheraApp/AboutPanel.swift says "0.5",
#    CHANGELOG.md has a "## v0.5" section saying what it adds, and the README's Status line
#    says "(v0.5)" (scripts/check-docs.py fails until it does)
git tag -a v0.5 -m "Antikythera 0.5"     # 2. tag the commit to release
scripts/make-release.sh v0.5             # 3. build, sign, notarize, staple, check, zip
git push origin v0.5                     # 4. the tag on GitHub
scripts/publish-release.sh v0.5          # 5. a draft release: the zip, its checksum, the notes
gh release edit v0.5 --draft=false       # 6. publish it (or the Edit button on GitHub)
```

`make-release.sh` writes `build/release/Antikythera-v0.5.zip`, its `.sha256`, and a `.commit` file
naming the commit it was built from. It takes a few minutes, most of it Apple's notary service.

Once per Mac, it needs:

- a **Developer ID Application** certificate in the login keychain (Xcode → Settings →
  Accounts);
- the notary service's login saved in the keychain, by default under the profile name
  `lepine-notary` (`NOTARY_PROFILE` names another):

  ```
  xcrun notarytool store-credentials lepine-notary
  ```

  It asks for each value in turn: press Return at the key-file question to use an Apple ID and an
  app-specific password and the Team ID instead. Nothing secret
  is in the scripts or the repository: they name the profile, and `notarytool` reads it from the
  keychain;
- for `publish-release.sh`, the GitHub command-line tool `gh`, signed in.

## How it works

- **The build.** `make-release.sh` checks out the tag into a scratch git worktree
  (`build/release/v0.5-source`) and runs that tag's own `scripts/make-app.sh`, so the zip is the
  tagged code and nothing uncommitted. The worktree is removed at the end, even on failure.
- **The version** is written once, `AboutPanel.version`. `make-app.sh` copies it into the
  Info.plist, the About panel and `--version` show it, and `make-release.sh` refuses a tag that
  isn't `v` plus that version. `make-app.sh` also writes the commit it builds from into the
  Info.plist (`AntikytheraCommit`, marked `+uncommitted` when the checkout had changes), which
  every exported picture's record names ([export-credit.md](export-credit.md)). The build number
  (`CFBundleVersion`) is the count of commits (`git rev-list --count HEAD`; 1 without git
  history, as in GitHub's "Download ZIP"), and the copyright
  line Finder's Get Info shows (`NSHumanReadableCopyright`) is `AboutPanel.copyright`, the About
  panel's.
- **The target check.** Before signing, `make-app.sh` refuses an app whose program isn't arm64
  only (`lipo -archs`), whose shaders aren't a 64-bit macOS library, or whose program or shaders need a macOS newer than
  `LSMinimumSystemVersion` (15.0): the program's `minos` from `otool -l`, the shader library's
  platform version from `xcrun metal-readobj --file-headers`. An SDK or Xcode update can raise
  either without a warning, and the app would then refuse to open on an older Mac.
- **The icon.** `make-app.sh` renders the front at the epoch (`--render --view front --size
  2048x2048 --date -204-05-12T13:21 --credit off`); `scripts/make-icon.swift` cuts out the dial as a disc on
  the window's dark background, inside macOS's 824-point rounded square on a 1024 canvas; `sips`
  and `iconutil` make `AppIcon.icns`. A disc, because the plate around the dial is a trapezoid in
  the front view's perspective. The square cut out of the render is measured on it (center 0.5,
  0.467 of the width from the top left, half-width 0.43): a change to the front camera moves it.
- **Signing.** Every resource bundle first (the renderer's, Geometry's font), then the app, which seals it, with the
  hardened runtime (which notarization requires) and a secure timestamp. The certificate is chosen
  by its hash, so a renewed certificate with the same name as the old one is not ambiguous;
  `IDENTITY` picks one when there are several. The signed app must pass `codesign --verify --strict
  --deep` and must not carry `get-task-allow` (debuggers allowed), which notarization refuses. The app needs no entitlements: Metal, the local
  control socket and writing movies are all allowed under the hardened runtime.
- **Notarizing and stapling.** The app is zipped under a temporary name and sent to Apple with
  `notarytool submit --wait`; Apple's report is printed either way. Once accepted, the approval
  ticket is stapled to the app, so it opens offline too, and only then is the release zip made.
- **The check a stranger's Mac makes.** The finished zip is unpacked, every file is given the
  quarantine flag a browser sets on a download, and `spctl --assess` must name its source as
  `Notarized Developer ID`. Otherwise the zip is deleted.
- **Publishing.** `publish-release.sh` checks that the zip was built from the commit the tag names
  here, and that the tag on GitHub names the same commit, then makes a draft release with the zip
  and its checksum (`gh release create --draft --verify-tag`, so `gh` never makes a tag of its
  own). Its notes are a line naming the version, the version's section of `CHANGELOG.md` as the tag
  has it, not the working copy (from the line that is exactly `## v0.5` to the next `## ` heading), the install instructions and the
  SHA-256. A draft is seen only by people with write access to the repository until it is
  published. It refuses when the zip, its `.sha256` or its `.commit` file is missing, or
  the tag's `CHANGELOG.md` has no section for it, or an empty one.

## Files

- `scripts/make-release.sh`, `scripts/publish-release.sh`
- `CHANGELOG.md` (each version's notes)
- `scripts/make-app.sh` (the bundle, the icon, the version), `scripts/make-icon.swift`
- `Sources/AntikytheraApp/AboutPanel.swift` (the version and credits)

- Tests: `LaunchOptionsTests/versionStandsAlone` and `ControlChannelTests` (`about`): the version
  and credits text. The scripts themselves have no automated test.

## Known limits

- Apple silicon only, M1 and later from v0.7 on; macOS 15 or later from v0.7.1 (v0.7 and
  earlier need macOS 27). v0.8 was seen working on an M1 with macOS 15 (2026-12-13); the tests
  run only on an M4 with macOS 27, so a later change that breaks the M1 or macOS 15 is caught
  only by trying a release there.
- The icon's crop is measured on today's front view, not derived from the layout.
- A downloaded copy still gets macOS's one-time "downloaded from the internet" question on first
  opening, as every notarized app does.
- Not tested by a script: opening the download on a Mac that never built it (done by hand on an M1
  with macOS 15 for v0.8, 2026-12-13, and v1.0, 2026-12-14, and again for each release); the quarantine check
  stands in between.
- Not checked: how the icon looks in the Dock and Finder at every size.

## Decisions

- Steps 13 and 14 split the release: step 13 builds the pipeline and checks it end to end on a
  local tag; the first GitHub release was step 14's `v0.2`, published as a draft first. The
  README's Download section came with it, so it never pointed at an empty releases page (owner,
  2026-12-08).
- The icon is the front dial at the epoch, rendered by the app itself (owner, 2026-12-08); the back
  gearing was the other candidate, striking large but busy when small.
- The notary login is Lepine's `lepine-notary` profile: the same Apple team, so the same login, and
  no setup (owner, 2026-12-08).
- The release is built from a tag in a scratch worktree, not from the working copy, as in Lepine:
  the zip is always a commit that GitHub has.
- What a version adds is written in `CHANGELOG.md`, the common place for it, and
  `publish-release.sh` copies that section into the notes; text in the script itself would repeat
  in every release (step 14).
- v0.7 is published as a GitHub pre-release (`gh release edit v0.7 --draft=false --prerelease`),
  for testers with M1 and M2 Macs before v1.0; the README's "latest release" link still opens
  v0.6 until a full release follows (recommended, owner OK'd, 2026-12-13). v0.7.1, the first
  built for macOS 15, is a pre-release too, for an M1 on macOS 15 (owner, 2026-12-13); so is
  v0.8, which the README's Download section links to directly, since "latest" skips
  pre-releases (recommended, owner OK'd, 2026-12-13). Since v1.0 (2026-12-14), the first full
  release, the Download section links to it.
- macOS 15 is the oldest supported, set in `Package.swift` and the app's `LSMinimumSystemVersion`
  (`scripts/make-app.sh`), so an M1 running macOS 15 can test it (owner, 2026-12-13). The only
  code newer than that was the movie writer's macOS 26 pixel-buffer receiver and the read-back's
  output provider, replaced by `AVAssetWriterInputPixelBufferAdaptor` and
  `AVAssetReaderTrackOutput.copyNextSampleBuffer`; a build at 15 is what checks it (an API newer than 15 fails to compile).
- The build number is the count of commits (step 65, from the outside review of 2026-12-10): it
  rises with every release built from a later commit, needs nothing kept by hand, and a release
  built again from the same tag gets the same number. Deriving it from the version ("1.0" → 100)
  was the alternative, but 1.1 and 1.10 would both be 110.

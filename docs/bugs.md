# Bugs

<!-- template:start intro -->
Known faults that are not fixed yet. A small one can be fixed in a `/light-step` session; a
bigger one gets a `/next-step` session of its own ("Kind of session" there). An entry says what
was seen, where and when, whether it has been reproduced, and a first guess at the cause. A
fixed bug is deleted from here in the commit that fixes it. Limits accepted on purpose are not
bugs: they are under "Known limits" on the feature's page in
[features/](features/).
<!-- template:end intro -->

- **A GPU error once failed two rendering tests** (2026-12-07, `scripts/test.sh` on `main` after
  step 7a's merge, run while another program was building): `ReferenceImageTests` (front-quarter-year)
  and `ControlChannelTests/refusesWhatItCantRunAndKeepsListening` threw "The GPU couldn't finish
  the frame: Discarded (victim of GPU error/recovery)" (`kIOGPUCommandBufferCallbackErrorInnocentVictim`).
  The next run passed all 202 tests; not reproduced. First guess: another process's GPU work faulted
  and macOS reset the GPU, discarding our command buffer. If it recurs, consider having
  `scripts/test.sh` say so plainly, or retrying a frame discarded as an "innocent victim".

From an outside review by Gemini (of commit ca73a00), each checked against the code on
2026-12-13. Planned: the renderer light session before step 64 (`docs/plan.md`):

- **Specular occlusion stops at 45°** (`AmbientOcclusion.metal`, the reflection cone's
  `acos(saturate(dot(reflected, toCamera)))`): `saturate` also clamps the low end, so a
  polished part seen at a slant misses occluders farther back and its reflection stays lit.
  Fix: `clamp(…, -1, 1)`; the reference pictures that change are shown to the owner.
- **The Renderer uses four features WebGPU lacks**, against `CLAUDE.md`'s rule:
  `address::clamp_to_zero` (`AmbientOcclusion.metal`, use a bounds check); an `rg16Float`
  storage texture (`StudioEnvironment.swift`, written in `Environment.metal`: use
  `rgba16Float`); `dfgTable.sample` (`Shaders.metal`) and `maps.sample_compare`
  (`CastShadows.h`, since step 60) with implicit level of detail inside branches, which WGSL
  refuses (give the level: the pictures stay the same).
- **The supersampling passes reuse one occlusion pattern**: the spin and jitter come from the
  half-size pixel, and a pass's shift is a quarter of one, so only the blur averages the
  pattern; `Supersampling.swift`'s comment says the passes smooth it. Fix: add the pass index
  to the spin and jitter, as `ShadowUniforms.seed` does.
- **The shadow maps stay in memory after Shadows is turned off** (`FrameRenderer.swift`,
  `shadowMaps`, 192 MB): a lot on an 8 GB M1. Release them when Shadows goes off.
- **The window never reports a GPU error** (`MechanismView.swift`, `WindowRenderer.draw`):
  only encoding errors are logged, so a faulted frame is dropped silently. Add a completed
  handler that logs `commandBuffer.error`.
- **The crown gears' tooth flanks share one normal per quad** (`CrownGearShape.swift`): the
  quad isn't flat, so q1's flanks light up to 14° off, a1's less. A normal per triangle keeps
  the triangle count, so the design-lock manifest stays the same.

Planned: the hardening light session before step 64:

- **The About panel credits "A. Iversen and A. Jones"** (`AboutPanel.swift`, also `--version`):
  IJ2019's first author is Paul Iversen ("P. Iversen").
- **The license line says plain MIT** (`AboutPanel.swift`, `LICENSE`), though the app compiles
  in IAM2016's CC BY-NC 4.0 translations and IJ2019's CC BY 4.0 one. Decided (recommended,
  owner OK'd, 2026-12-13): MIT for the code, the translations' licenses stated as exceptions:
  a note appended to `LICENSE`; the About panel's line "Code: MIT License. Inscription
  translations: CC BY 4.0 (Iversen & Jones 2019) and CC BY-NC 4.0 (Almagest 2016); see
  credits."; IJ2019's text named in the README's license paragraph and both texts in
  `ASSETS.md`'s "In the repository" table.
- **The control channel runs a partial line and can be held by a slow client**
  (`ControlChannel.swift`): the read loop stops alike on a newline, end of file or the 5 s
  timeout and runs what it has; the timeout restarts at every byte, so a client sending one
  byte every 4 s holds the channel (it reads on the accept thread) for hours. Fix: one deadline
  per line, a line without its newline dropped, `EINTR` retried; make the timeout settable so
  a test can check both in a fraction of a second. `CLAUDE.md`'s Exposure line ("dropped after
  5 s") is wrong until then: correct it in the same commit.
- **`video cancel` replies "canceling…" for a movie that then finishes**
  (`MovieWriter.finish`): a cancel during the last frames' read-back or the finish still
  replaces the file and ends finished. Check cancellation before `replaceItemAt`.
- **The `video` command can't take a path with a space** (`ControlCommand.swift`, it splits
  on spaces; `capture` takes the rest of the line), and `scripts/control.sh` exits 0 on an
  empty reply (a dropped connection).
- **Hiding hypothetical parts greys out "Mark Hypothetical" while it's chosen**
  (`AntikytheraApp.swift`, `SettingsPanel.swift`): the code assumes Mark Hypothetical with
  hypothetical parts hidden looks like Bronze, but it still draws the inferred gears (m3, n1,
  n3) pale and leaves out the restored letters; the legend says the same for both, and
  `evidence-view.md` ("nothing pale left") is wrong. Keep the choice enabled and the legend
  and page true.
- **The lunar ring's readout calls the wrong month "(repeated)"** (`LunarRing.isRepeatedMonth`,
  354-day ring only): ring months start up to half a mark from the new moon, so for up to about
  12 h at each end of an intercalary month the readout names the neighbor month "(repeated)"
  (about 9 times in 25 years; text readout only). Gate it on the ring's month being the civil
  month that repeats.

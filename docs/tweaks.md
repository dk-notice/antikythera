# Tweaks

<!-- template:start intro -->
Tiny changes noticed while using or reading the project: a default, a label, a range, a stale
comment. They are done together in a `/light-step` session. An entry says what was seen, where and when, and what to do. A finished tweak is deleted from here in the
commit that makes it. Bugs are in [bugs.md](bugs.md); bigger ideas in [ideas.md](ideas.md).
<!-- template:end intro -->

- **UK spellings to US** (**Planned: the light session before step 58**; owner, 2026-12-10: fix all, no automated check): about 140 places in
  code, tests and docs: moulding (also the part name "Front Cover moulding" and the identifiers
  `frontCoverMoulding`, `mouldingDepth`…), labelled, cancelled and cancelling (also the replies
  "cancelled …" and "Cancelled: nothing was kept."), greyed, licence, colour; `CLAUDE.md`'s own
  "labelled" too. Leave `docs/research.md` and quotations from the papers (F2021's "centre") as
  they are. A part name is a key in the code: rename with a script over quoted names, as step
  20a did, and run the full tests. The design manifest (step 53) lists parts by name, so the
  rename fails its test: re-approve the manifest for the renamed names only, after checking
  that no size, place, triangle count or volume in it changed.
- **Small hardening, from an outside review** (**Planned: the light session before step 58**; 2026-12-10, each checked in the code; none seen
  failing):
  - `Shaders.metal`: `max(fwidth(c), 1e-6)` before the cut-face `smoothstep` (undefined when its
    edges are equal) and `1 / max(dfg.y, 1e-4)`.
  - Typed dates: `CalendarDate` accepts "T2026-12-06" and "2026-12-06TTT" as midnight (empty
    pieces dropped), and `DateEntry` takes "+5:+3" as 05:03 and "+6" as a day (`Int("+5")`):
    refuse them.
  - `ControlChannel`: a line over `maxLineLength` is cut and still run; refuse it instead. Add a
    send timeout (`SO_SNDTIMEO`) so a client that never reads can't tie up a thread.
  - `VideoExportSheet`'s save panel offers only .mp4 for H.264 and HEVC, though `Movie` writes
    .mov too.
  - Tests: `CutawayTests` (an `Issue.record` in the `guard case .video` else, and wait for the
    cancelled video's task), `try!` to `try` in `FrontDialTests` and `CutawayTests`,
    `MovieTests` removes its temp folder, `ModernSkyTests` `#require`s rows before indexing,
    `ControlChannelTests`' fixed 200 ms sleep.
  - Scripts: `relight-ptm.swift` checks the file's length against its header and the result of
    `CGImageDestinationFinalize`; `control.sh` refuses `--socket` without a value and makes
    `video`'s path absolute as `capture`'s is; `make-release.sh` removes its temporary files in
    the `EXIT` trap.
- **Lighter docs, as the template now asks** (**Planned: the light session before step 58**;
  2026-12-11, the template update to 896cfda): trim `docs/testing.md` to what each suite covers
  and doesn't, not each test's assertions; cut finished-step detail from `state.md`'s "Now" to
  one line a step at most, after checking each fact is on its feature page or in
  `docs/plan.md`; then lower `STATE_LIMIT` in `scripts/check-docs.py` from 28,000 towards the
  template's 16,000, once the file fits.
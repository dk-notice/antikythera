# Tweaks

<!-- template:start intro -->
Tiny changes noticed while using or reading the project: a default, a label, a range, a stale
comment. They are done together in a `/light-step` session. An entry says what was seen, where and when, and what to do. A finished tweak is deleted from here in the
commit that makes it. Bugs are in [bugs.md](bugs.md); bigger ideas in [ideas.md](ideas.md).
<!-- template:end intro -->

- **`ControlChannelTests`' fixed 200 ms sleep** (2026-12-10, outside review; left in the light
  session of 2026-12-13): it waits for the reply to a client that hung up to be written, so a
  SIGPIPE would fail the test. Nothing signals that write, so replacing the sleep needs a hook
  in `ControlChannel` (a count of replies written) only for the test: worth it only if the test
  turns flaky.
- **`scripts/count-chosen.py` doesn't read `.h` files** (2026-12-13, step 59): the `// chosen`
  tags in `Sources/Renderer/AmbientOcclusion.h` (three) and any in `MeshShading.h` go uncounted.
  Add `.h` to the extensions it scans; the count rises by those tags. Also (Gemini review,
  2026-12-13): `DesignManifest.swift`, `ExportCredit.swift` and `PictureCaption.swift` are
  missing from `APP_OWN`, so their four tags count as unsorted.
- **Shared howto text to fix in the template** (2026-12-14, step 67's docs audit): the guard's
  table in "Guards" leaves out that `scripts/land.py` followed by `|`, `&&`, `;` or a new line is
  blocked too (guard.py's header says so); "Docs for a step" and "Helpers" each keep a sentence
  of history ("in the project this workflow came from…", "cost 57% less…"). The block is
  shared, so `scripts/check-docs.py` refuses an edit here: the fix goes to the template, with
  the owner's OK, and comes back with `/update-from-template`.
- **A stale name in a test comment** (2026-12-14, docs rewrite): `CoverClearanceTests.swift`
  line 38 says `FrameRenderer.reach`; since step 72 it is `MeshList.reach(of:)`. Change the
  comment.
- **Check the mean Sun at the epoch against the paper** (2026-12-14, docs rewrite):
  `back-gearing.md`'s accuracy table cites [F2014-SI Table S5] for the model's 46.53° and
  [F2014-SI Note S5] for the sky's 46.75°, as the code does; nobody has read both in
  `reference/papers/F2014-SI.pdf`. Confirm each number is where it is cited, or fix the tag.

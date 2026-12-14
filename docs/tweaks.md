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
- **`ExportCreditTests` leaves its temporary folder** (Planned: step 66; 2026-12-13, code review of the light
  session): `antikythera-credit-tests-<pid>` is never removed; give it `MovieTests`' cleanup (a
  class whose `deinit` removes the folder).
- **`scripts/count-chosen.py` doesn't read `.h` files** (2026-12-13, step 59): the `// chosen`
  tags in `Sources/Renderer/AmbientOcclusion.h` (three) and any in `MeshShading.h` go uncounted.
  Add `.h` to the extensions it scans; the count rises by those tags. Also (Gemini review,
  2026-12-13): `DesignManifest.swift`, `ExportCredit.swift` and `PictureCaption.swift` are
  missing from `APP_OWN`, so their four tags count as unsorted.
- **`scripts/test.sh` names a class suite `?`** (Planned: step 66; Gemini review, 2026-12-13): its target lookup
  greps `struct` only, so `final class MovieTests` shows `?` in the timing summary when it
  finishes first. Match `class` too.

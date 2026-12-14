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
- **`ExportCreditTests` leaves its temporary folder** (2026-12-13, code review of the light
  session): `antikythera-credit-tests-<pid>` is never removed; give it `MovieTests`' cleanup (a
  class whose `deinit` removes the folder).
- **`scripts/count-chosen.py` doesn't read `.h` files** (2026-12-13, step 59): the `// chosen`
  tags in `Sources/Renderer/AmbientOcclusion.h` (three) and any in `MeshShading.h` go uncounted.
  Add `.h` to the extensions it scans; the count rises by those tags. Also (Gemini review,
  2026-12-13): `DesignManifest.swift`, `ExportCredit.swift` and `PictureCaption.swift` are
  missing from `APP_OWN`, so their four tags count as unsorted.
- **`scripts/test.sh` names a class suite `?`** (Gemini review, 2026-12-13): its target lookup
  greps `struct` only, so `final class MovieTests` shows `?` in the timing summary when it
  finishes first. Match `class` too.
- **The docs pictures show step 1's bronze** (2026-12-13, step 61): every picture under
  `docs/features/` (the README's is a reference picture, already re-drawn) was drawn before the lightly toned bronze and the iron pins.
  Re-make them once the look settles, after step 62's finishes and step 63's age. Planned:
  step 64.
- **Inscription comments and one unread trace** (Gemini review, checked on the papers
  2026-12-13). Planned: the hardening light session before step 64. Back Cover II line 14
  (`BackCoverInscription.swift`) lacks the trailing `·` of IAM2016's unread trace (`v ε ̣[`,
  p. 235): add it (it draws nothing; recommended, owner OK'd, 2026-12-13) and undot the ε in its
  comment. `IAM2016Translations.swift`'s note on dropped "…" says "at a line's end": make it
  "either end". `BackDialInscriptions.swift`'s `readMonthLines` comment says every surviving
  cell keeps the edition's line breaks: only cell 226 does. `BackPlateInscription.swift` line
  8's comment dots μ, which IJ2019 undots.
- **The control socket takes the umask's permissions** (Gemini review, 2026-12-13): with
  `--control /tmp/…` the socket file isn't `0600`. Planned: the hardening light session
  before step 64: `chmod` it after `bind`; `close()` uses `stat` where `init` uses `lstat`.
- **README's download advice and settings lists** (Gemini review, 2026-12-13). Planned:
  step 64. "Latest" is v0.6, which needs macOS 27, and only macOS 15 or M1/M2 users are sent to
  v0.7.1, so a macOS 26 user on an M3 or M4 gets an app that won't run. The README's Settings
  and saved-settings lists, and `window-and-commands.md`'s opening sentence, leave out
  occlusion, shadows, finishes, age and hiding hypothetical parts.
- **Stale doc lines** (Gemini review, 2026-12-13). Planned: step 64. `howto.md` ~402 ("Step 50
  rescores…", done) and ~435 (points at a removed `bugs.md` entry); `accuracy.md` ~5 and ~90
  (steps 50 and 52 in the future tense); `research.md` ~603 names
  `PartLabelTests/everyListedFaceIsLabelled`, renamed `everyListedFaceIsLabeled`.

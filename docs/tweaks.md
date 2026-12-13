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
- **Lighter docs, as the template now asks** (**Planned: the light session before step 58**;
  2026-12-11, the template update to 896cfda): trim `docs/testing.md` to what each suite covers
  and doesn't, not each test's assertions; cut finished-step detail from `state.md`'s "Now" to
  one line a step at most, after checking each fact is on its feature page or in
  `docs/plan.md`; then lower `STATE_LIMIT` in `scripts/check-docs.py` from 28,000 towards the
  template's 16,000, once the file fits.
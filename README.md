# Antikythera

A Mac app that shows the Antikythera Mechanism, the ancient Greek astronomical calculator, as a
working 3D model. Pick a date, or turn the crank, and every gear, pointer and dial moves to where
the real machine would put it: the Sun and Moon with the Moon's phase, the five planets known
then, the Egyptian and Greek calendars, the Olympic Games cycle, and the eclipse predictions on
the back. It's for anyone curious about the mechanism, and for checking a reconstruction against
the sky.

It follows the 2021 reconstruction by Freeth, Higgon, Dacanalis, MacDonald, Georgakopoulou and
Wojcik ("A Model of the Cosmos in the ancient Greek Antikythera Mechanism", *Scientific Reports*
11:5821), with the back-dial gearing of Freeth et al. 2006 and 2008 that it adopts. Every
position is computed from the published tooth counts as exact fractions, so the model is wrong in
exactly the ways the original was, no more and no less. Parts with no surviving evidence (the
planet gearing, the Dragon Hand) are labelled hypothetical. Every part is generated from code; no
outside models or images are included.

**Status:** being built; nothing to see yet. The plan is in [docs/plan.md](docs/plan.md).

## Requirements

- A Mac with Apple silicon, macOS 27 or later.
- Xcode 27 with its Metal toolchain (Xcode → Settings → Components).

## Build and run

From the repository root:

```
swift build -c release
.build/release/Antikythera
```

Until step 1 this only prints a line. Tests: `scripts/test.sh` ([docs/testing.md](docs/testing.md)).

## Documentation

- [Features](docs/features/README.md): one page per feature
- [How it works](docs/how-it-works.md): terms and how the code is laid out
- [Testing](docs/testing.md): what is tested and what isn't
- [Research](docs/research.md): the reconstruction, its gear trains, dials, open questions and
  every source the code cites
- [Assets and sources](ASSETS.md): outside material and its licenses

## Credits and license

The reconstruction and its numbers come from the papers listed in
[docs/research.md](docs/research.md#sources), above all the work of Tony Freeth and the
Antikythera Mechanism Research Project and of the UCL Antikythera Research Team. The rendering
and gear-engine approach come from [Lepine](https://github.com/dk-notice/lepine), a sister
project. Built with [Claude Code](https://claude.com/claude-code).

Code: MIT license ([LICENSE](LICENSE)).

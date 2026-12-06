# Testing

## Running them

`scripts/test.sh` (all), with a group or a single test as arguments; its header gives the forms.
The full log is `build/test.log`.

## No CI

There is no CI on GitHub (owner, 2026-12-06): GitHub's Macs are slow, virtual and have no real GPU,
so they could run only part of the tests. The full `scripts/test.sh` run on a Mac before each
merge is the check.

## Kinds of test

The plan is four layers, from cheapest to strongest ([research.md](research.md#testing)):

1. **Ratio facts:** each gear train's exact fraction equals its published period relation.
2. **Cycle closure:** each dial's cycle closes where the papers say (the Saros pointer after 223
   months, the Metonic calendar after 235).
3. **Known errors against the sky:** positions compared with JPL Horizons; the mechanism must be
   wrong in exactly its known ways, so the tolerance is two-sided.
4. **Eclipses:** the generated glyphs against the surviving ones and NASA's eclipse canon.

Besides these: **architecture** (which module may import what), **geometry** (no overlaps,
meshing distances), **reference images** of rendered frames, and the **commands** through the
control channel.

## What each area's tests cover

| Suite | Covers |
|---|---|
| `ArchitectureTests` | Each module imports only what `CLAUDE.md`'s table allows; Mechanism never reads the system clock; every folder under `Sources/` is in the table; the import reader understands every form of `import` |

Not tested yet: everything else; there is no app code until step 1.

## Opt-in tests

None yet.

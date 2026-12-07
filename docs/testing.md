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

Besides these: **architecture** (which module may import what), **geometry** (closed solids; in the layout, meshing distances and no overlaps; teeth that never cross), **reference images** of rendered frames, and the
**commands** through the control channel.

A reference image that no longer matches writes the new frame and a difference image to
`build/reference-images/`. Look at them; a stored image is replaced only after the owner has seen
the new one.

## What each area's tests cover

| Suite | Covers |
|---|---|
| `ArchitectureTests` | Each module imports only what `CLAUDE.md`'s table allows; Mechanism never reads the system clock; every folder under `Sources/` is in the table; the import reader understands every form of `import` |
| `MechanismTests` | `FractionTests` (exact arithmetic), `CalendarDateTests` (Meeus's examples both ways, every day from 600 BC to AD 2200, the 1582 reform, leap days, the written form), `MainDriveTests` (b1's turns and angle from the date), `BackGearingTests` (each back train's ratio against its period relation), `EpochTests` (the starting state the epoch check settled), `BackDialsTests` (each back dial's cycle closes; the two spirals stay in step), `MetonicCalendarTests` (the calendar's months against those surviving on the dial; the Games, Callippic and Exeligmos dials by name), `MoonTests` (the pin-and-slot's correction, the Moon's mean motion and phase), `MoonPhaseTests` (the phase gearing setting: Carman & Di Cocco's half moon 3° from quadrature at 19:1), `SunTests` (the true Sun's train and eccentre), `CalendarRingTests` (the Egyptian calendar's eras, the ring within half a day of the Egyptian date with the automatic step, 19 steps a Callippic cycle, the manual step falling behind), `LunarRingTests` (the 354-day ring: the lunar-day pointer's train gives twelve months a turn, months begin at mean new moons and take the civil month's name, the pointer at each month's start from 500 BC to AD 2100, the ring turned 29 and 30 holes at each intercalation, 8 or 9 intercalations in 25 civil years, the manual setting), `SkyTests` (the Sun and Moon against JPL Horizons' DE441 for 205–150 BC in `Tests/MechanismTests/Data/jpl-sun-moon.csv`: the residuals fitted to the mechanism's known errors, each at its computed size, two-sided), `PlanetTests` (each planet's train against its period relation, the pin geometry's distances, every ring on JPL's sky at the epoch with either calibration, whole-tooth within half a tooth of exact, the deferent and epicycle's greatest elongations and oppositions), `PlanetSkyTests` (the planets' synodic angles against JPL Horizons' DE441 in two windows, 205–150 BC and AD 1950–2004, in `Tests/MechanismTests/Data/jpl-planets.csv`: each drift at its computed size and each real orbit's equation of center left at full size, two-sided), `DragonHandTests` (the −5/93 train, the hand's ends on the Sun at the Eclipse Year Model's node points, its start and drift against the real mean node), `LunarTableTests` (the pin stays in k2's slot, b3 follows the Moon's longitude, e6's uneven turn, the table's meshes), `BackLayoutTests` (meshing distances, no gears colliding in a layer or across a shaft, layers apart front to back, the front plates in front of the pillars, everything on the plate, the spirals' slots), `BackScaleTests` (the spiral pointers' followers in the slot at the right turn and back on the inner end when a cycle ends, the cell lines across the scale clear of both slots, the spiral pointers reaching across their hubs), `PointerResetTests` (the manual pointer reset: free within the last reset's cycle, stopped at the slot's outer end after it and the inner end before it, a reset back to the gearing; automatic as the default), `BackPointerTests` (the back pointers' directions at the start of Metonic year 1 and on the fragments' date), `FrontLayoutTests` (the front rings' order and radii, the planets' and true Sun's rings marked hypothetical, the zodiac's place, the Date pointer on the mean Sun, the pillars on b1's rim, the Strap 11° anticlockwise of Spoke B, the plates inside the front plate), `FrontGearingTests` (Mercury's and Venus's pin gears at their period relations, the nodes' 48 at −5/93, the fixed gears still, each follower worked out from its pin keeping the same angle to its planet's ring at every date with either calibration, the Dragon Hand with the 48, the true Sun's 56 keeping its direction and its follower keeping the same angle to the true Sun's pointer, the superior planets' pin gears at their period relations and each output gear keeping the same angle to its planet's ring with either calibration), `CircularPlateLayoutTests` (the true Sun's 56 on Spoke D with the 52 beside it, the 64 at its measured place, the superior planets' slot gears on their spokes and pin gears the offset o away, the layers in front of and behind the Circular Plate, the true Sun's pin in its slot, the superior pins inside their gears and in their slots, nothing in front of the Strap touching what it shouldn't at 401 dates, everything on the plate), `FrontGearLayoutTests` (the front gears on their published bearings and pin distances, meshing distances, the layers inside the 15.0 mm between b1 and the Strap, the pins in their slots, Venus's arbors on the D-plate, nothing between b1 and the Strap touching what it shouldn't at 401 dates, every gear, disk, arbor and tube within b1's tip circle), `FrontDialTests` (the zodiac's and calendar's marks and names in their places, the ring's peg always in a hole and stepping one hole, each front pointer where Mechanism puts it, the Date pointer reading the ring's date; the 354 ring's holes, peg and lunar-day pointer; the eclipse-limit triangles at the glyphs' limits, the planets' stones inside their rings, the Dragon Hand reaching the triangles), `EclipseGlyphsTests` (the Eclipse Year Model gives F2014's 51 glyphs and index letters, and every surviving one), `EclipseRecordTests` (the first Saros cycle's glyphs against NASA's eclipse canon in `Tests/MechanismTests/Data/`, the one known miss in cell 125, the synchronizing eclipses) |
| `GeometryTests` | `GearShapeTests`: b1 is a closed solid with its published teeth, spokes and holes; `BackGearMeshTests`: the back gears' teeth, at their angles, never cross at 241 moments from 500 BC to AD 2097, including k1 and k2 where the e3/e4 table has carried them; k1, k2 and the pin hit nothing as the table turns; `BackPlateShapeTests`: the back plate is a closed solid, the rectangle less the slot to 0.2% of the slot's area; `GlyphMarkTests`: each glyph mark says what its glyph says and stays inside its Saros cell, clear of both slots; letters are closed solids of the asked height; `FrontGearMeshTests`: the front gears' teeth, carried round by b1, never cross at the same 241 moments; `FrontDialShapeTests`: the spheres and the planets' stones are closed and the right size, the Dragon Hand closed and reaching both ways, the sink floor is drilled where the holes are, the front names read clockwise, unmirrored, tops out, inside their scales |
| `AppTests` | `ReadoutTests`, `LaunchOptionsTests`, `LayoutDrawingTests` and `FrontLayoutDrawingTests` (the `--layout` SVGs of both faces), `ReferenceImageTests` (stored frames of the mechanism, front and back, the front with the 354 ring, and the front with the Dragon Hand at an eclipse, in `Tests/AppTests/References/`), `FrontDialStackTests` (the front's layers, stones to Moon pointer, clear of each other with every combination of the optional pointers; b0 clear of the hubs below it and under the Moon pointer; the hand, its tube and the triangles drawn only when fitted), `ControlChannelTests` (commands over a real socket, the plates shown and hidden, all three shown at first, the pointer reset switched and done, the leap step switched and the ring stepped, the Moon phase gearing switched, the calendar ring switched and the lunar ring read and set) |

`RendererTests` doesn't exist yet: the renderer is tested through `ReferenceImageTests`. Not
tested: how the window feels (dragging, zooming) and whether the look is right, which are
checked by hand ([howto.md](howto.md#checking-it-works)).

## Opt-in tests

None yet.

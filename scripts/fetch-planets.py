#!/usr/bin/env python3
"""Fetch the planets' and the Earth's heliocentric longitudes from JPL Horizons (DE441) in two
windows about 2,150 years apart, the planets' geocentric longitudes on the same days, and the
planets' places at the epoch, and write them to
Tests/MechanismTests/Data/, the reference the planet tests read.

    scripts/fetch-planets.py

Run once; the results are committed, and tests never touch the network (docs/howto.md, "Writing
a test"). Horizons is public: https://ssd.jpl.nasa.gov/horizons/ [JPL].

jpl-planets.csv: each row the Julian day (UT), then the heliocentric ecliptic longitude in degrees
(Horizons' quantity 18, referred to the ecliptic and equinox of J2000) of the Earth, Mercury,
Venus, Mars, Jupiter and Saturn, every 10 days at 12:00 UT, from 205 BC January 1 to the end of
150 BC (years -204 to -149, Julian calendar) and from AD 1950 January 1 to the end of AD 2004.
Mars, Jupiter and Saturn are their systems' barycenters (Horizons' 4, 5, 6), which DE441 covers
at every date; their moons move them by far less than the data's rounding.
The synodic angle, a planet's longitude less the Earth's, doesn't depend on the equinox.

jpl-planets-epoch.csv: for each planet at the epoch, FM1 (-204 May 12, 13:21 UT [F2014-SI Table
S6]), its synodic angle from quantity 18 and its apparent geocentric ecliptic longitude referred
to the ecliptic and equinox of date (quantity 31), as the Sun's and Moon's in jpl-sun-moon.csv.
These are the numbers the planets are calibrated to (Mechanism's `Planet`).

jpl-planets-geocentric.csv: the same days as jpl-planets.csv, each row the Julian day (UT), then
the apparent geocentric ecliptic longitude of Mercury, Venus, Mars, Jupiter and Saturn in degrees,
referred to the ecliptic and equinox of date (quantity 31): where each planet was in the sky seen
from the Earth, what its ring on the front dial points at.
"""
import csv
import pathlib
import urllib.parse
import urllib.request

WINDOWS = [(1646547.0, 1667000.0), (2433283.0, 2453371.0)]  # -204 Jan 1 .. -149 Dec 31; 1950 Jan 1 .. 2004 Dec 31
STEP = "10 d"
EPOCH_JD = 1646679.05625  # -204 May 12, 13:21 UT [F2014-SI Table S6]
BODIES = [("earth", "399"), ("mercury", "199"), ("venus", "299"), ("mars", "4"),
          ("jupiter", "5"), ("saturn", "6")]
DATA = pathlib.Path(__file__).resolve().parent.parent / "Tests/MechanismTests/Data"


def ephemeris(command, center, quantity, start, stop, step):
    query = {
        "format": "text", "COMMAND": f"'{command}'", "CENTER": f"'{center}'", "MAKE_EPHEM": "'YES'",
        "EPHEM_TYPE": "'OBSERVER'", "QUANTITIES": f"'{quantity}'", "START_TIME": f"'JD {start}'",
        "STOP_TIME": f"'JD {stop}'", "STEP_SIZE": f"'{step}'", "TIME_TYPE": "'UT'",
        "CAL_FORMAT": "'JD'", "CSV_FORMAT": "'YES'", "OBJ_DATA": "'NO'",
    }
    url = "https://ssd.jpl.nasa.gov/api/horizons.api?" + urllib.parse.urlencode(query)
    with urllib.request.urlopen(url, timeout=120) as response:
        text = response.read().decode("utf-8")
    if "{source: DE441}" not in text:
        raise SystemExit(f"Horizons didn't answer from DE441 for body {command}")
    rows = text.split("$$SOE")[1].split("$$EOE")[0].strip().splitlines()
    return [(float(r.split(",")[0]), float(r.split(",")[3])) for r in rows]


def heliocentric(command, start, stop, step=STEP):
    return ephemeris(command, "500@10", "18", start, stop, step)


def seen_from_earth(command, start, stop, step=STEP):
    return ephemeris(command, "500@399", "31", start, stop, step)


def write(name, header, rows):
    with (DATA / name).open("w", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(header)
        for row in rows:
            writer.writerow([f"{row[0]:.1f}"] + [f"{x:.4f}" for x in row[1:]])


def table(fetch, bodies):
    """Each window's rows for `bodies`, the Julian day first, checked to share their days."""
    rows = []
    for start, stop in WINDOWS:
        columns = [fetch(command, start, stop) for _, command in bodies]
        days = [jd for jd, _ in columns[0]]
        if any([jd for jd, _ in column] != days for column in columns):
            raise SystemExit("the bodies' rows don't match")
        rows += [[jd] + [column[i][1] for column in columns] for i, jd in enumerate(days)]
    return rows


def main():
    rows = table(heliocentric, BODIES)
    write("jpl-planets.csv", ["julian_day_ut"] + [name for name, _ in BODIES], rows)
    seen = table(seen_from_earth, BODIES[1:])
    if [row[0] for row in seen] != [row[0] for row in rows]:
        raise SystemExit("the geocentric rows' days don't match the heliocentric ones")
    write("jpl-planets-geocentric.csv", ["julian_day_ut"] + [name for name, _ in BODIES[1:]], seen)

    # One step past the epoch, since Horizons wants a stop after the start; only the first row is used.
    at_epoch = lambda values: values[0][1]
    earth = at_epoch(heliocentric("399", EPOCH_JD, EPOCH_JD + 1, "1 d"))
    with (DATA / "jpl-planets-epoch.csv").open("w", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(["planet", "synodic_angle", "geocentric_longitude"])
        for name, command in BODIES[1:]:
            synodic = (at_epoch(heliocentric(command, EPOCH_JD, EPOCH_JD + 1, "1 d")) - earth) % 360
            geocentric = at_epoch(ephemeris(command, "500@399", "31", EPOCH_JD, EPOCH_JD + 1, "1 d"))
            writer.writerow([name, f"{synodic:.4f}", f"{geocentric:.4f}"])
    print(f"{len(rows)} rows written to jpl-planets.csv and jpl-planets-geocentric.csv; "
          "the epoch's places to jpl-planets-epoch.csv")


if __name__ == "__main__":
    main()

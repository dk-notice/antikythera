#!/usr/bin/env python3
"""Fetch the Sun's and Moon's longitudes for 205-150 BC and for AD 1950-2004 from JPL Horizons
(DE441) and write them to Tests/MechanismTests/Data/jpl-sun-moon.csv and jpl-sun-moon-modern.csv,
the references the sky tests read (the modern window for Re-anchor, step 8d).

    scripts/fetch-sky.py

Run once; the result is committed, and tests never touch the network (docs/howto.md, "Writing a
test"). Horizons is public: https://ssd.jpl.nasa.gov/horizons/ [JPL].

Each row: the Julian day (UT), then the Sun's and the Moon's apparent geocentric ecliptic
longitude in degrees, referred to the ecliptic and equinox of date (Horizons' quantity 31), every
2 days at 12:00 UT from 205 BC January 1 (year -204) to the end of 150 BC (year -149), and from
AD 1950 January 1 to the end of AD 2004.
"""
import csv
import pathlib
import urllib.parse
import urllib.request

WINDOWS = [
    (1646547.0, 1667000.0, "jpl-sun-moon.csv"),         # -204 Jan 1 .. -149 Dec 31, 12:00 UT (Julian calendar)
    (2433283.0, 2453371.0, "jpl-sun-moon-modern.csv"),  # 1950 Jan 1 .. 2004 Dec 31, 12:00 UT
]
STEP = "2 d"
BODIES = [("sun", "10"), ("moon", "301")]
DATA = pathlib.Path(__file__).resolve().parent.parent / "Tests/MechanismTests/Data"


def longitudes(command, first_jd, last_jd):
    query = {
        "format": "text", "COMMAND": f"'{command}'", "CENTER": "'500@399'", "MAKE_EPHEM": "'YES'",
        "EPHEM_TYPE": "'OBSERVER'", "QUANTITIES": "'31'", "START_TIME": f"'JD {first_jd}'",
        "STOP_TIME": f"'JD {last_jd}'", "STEP_SIZE": f"'{STEP}'", "TIME_TYPE": "'UT'",
        "CAL_FORMAT": "'JD'", "CSV_FORMAT": "'YES'", "OBJ_DATA": "'NO'",
    }
    url = "https://ssd.jpl.nasa.gov/api/horizons.api?" + urllib.parse.urlencode(query)
    with urllib.request.urlopen(url, timeout=120) as response:
        text = response.read().decode("utf-8")
    if "{source: DE441}" not in text:
        raise SystemExit(f"Horizons didn't answer from DE441 for body {command}")
    rows = text.split("$$SOE")[1].split("$$EOE")[0].strip().splitlines()
    return [(float(r.split(",")[0]), float(r.split(",")[3])) for r in rows]


def main():
    for first_jd, last_jd, name in WINDOWS:
        sun, moon = (longitudes(command, first_jd, last_jd) for _, command in BODIES)
        if [jd for jd, _ in sun] != [jd for jd, _ in moon]:
            raise SystemExit("the Sun's and Moon's rows don't match")
        out = DATA / name
        with out.open("w", newline="") as f:
            writer = csv.writer(f, lineterminator="\n")
            writer.writerow(["julian_day_ut", "sun_longitude", "moon_longitude"])
            for (jd, s), (_, m) in zip(sun, moon):
                writer.writerow([f"{jd:.1f}", f"{s:.4f}", f"{m:.4f}"])
        print(f"{len(sun)} rows written to {out}")


if __name__ == "__main__":
    main()

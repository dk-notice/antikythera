#!/usr/bin/env python3
"""Fetch the Sun's and Moon's longitudes for 205-150 BC from JPL Horizons (DE441) and write them
to Tests/MechanismTests/Data/jpl-sun-moon.csv, the reference the sky tests read.

    scripts/fetch-sky.py

Run once; the result is committed, and tests never touch the network (docs/howto.md, "Writing a
test"). Horizons is public: https://ssd.jpl.nasa.gov/horizons/ [JPL].

Each row: the Julian day (UT), then the Sun's and the Moon's apparent geocentric ecliptic
longitude in degrees, referred to the ecliptic and equinox of date (Horizons' quantity 31), every
2 days at 12:00 UT from 205 BC January 1 (year -204) to the end of 150 BC (year -149).
"""
import csv
import pathlib
import urllib.parse
import urllib.request

FIRST_JD = 1646547.0  # -204 Jan 1, 12:00 UT (Julian calendar)
LAST_JD = 1667000.0   # -149 Dec 31, 12:00 UT
STEP = "2 d"
BODIES = [("sun", "10"), ("moon", "301")]
OUT = pathlib.Path(__file__).resolve().parent.parent / "Tests/MechanismTests/Data/jpl-sun-moon.csv"


def longitudes(command):
    query = {
        "format": "text", "COMMAND": f"'{command}'", "CENTER": "'500@399'", "MAKE_EPHEM": "'YES'",
        "EPHEM_TYPE": "'OBSERVER'", "QUANTITIES": "'31'", "START_TIME": f"'JD {FIRST_JD}'",
        "STOP_TIME": f"'JD {LAST_JD}'", "STEP_SIZE": f"'{STEP}'", "TIME_TYPE": "'UT'",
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
    sun, moon = (longitudes(command) for _, command in BODIES)
    if [jd for jd, _ in sun] != [jd for jd, _ in moon]:
        raise SystemExit("the Sun's and Moon's rows don't match")
    with OUT.open("w", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(["julian_day_ut", "sun_longitude", "moon_longitude"])
        for (jd, s), (_, m) in zip(sun, moon):
            writer.writerow([f"{jd:.1f}", f"{s:.4f}", f"{m:.4f}"])
    print(f"{len(sun)} rows written to {OUT}")


if __name__ == "__main__":
    main()

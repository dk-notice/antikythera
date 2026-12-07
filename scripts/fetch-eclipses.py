#!/usr/bin/env python3
"""Fetch the eclipses of 210-149 BC from NASA's Five Millennium Canon (Espenak & Meeus) and
write them to Tests/MechanismTests/Data/nasa-eclipses.csv, the reference the eclipse tests read.

    scripts/fetch-eclipses.py

Run once; the result is committed, and tests never touch the network (docs/howto.md, "Writing a
test"). The catalog pages are public: https://eclipse.gsfc.nasa.gov/ [NASA-EC].

Each row: kind (lunar or solar), the calendar date and time of greatest eclipse in Terrestrial
Dynamical Time (TD) as NASA publishes it (Julian calendar, astronomical years: 205 BC is -204),
Delta T in seconds (UT = TD - Delta T), and NASA's eclipse type (lunar: N penumbral, P partial,
T total; solar: P partial, A annular, T total, H hybrid; a second letter is a detail of the type).
"""
import csv
import html
import pathlib
import re
import urllib.request

FIRST_YEAR, LAST_YEAR = -209, -148  # 210 BC to 149 BC
PAGES = [
    ("lunar", "https://eclipse.gsfc.nasa.gov/LEcat5/LE-0299--0200.html"),
    ("lunar", "https://eclipse.gsfc.nasa.gov/LEcat5/LE-0199--0100.html"),
    ("solar", "https://eclipse.gsfc.nasa.gov/SEcat5/SE-0299--0200.html"),
    ("solar", "https://eclipse.gsfc.nasa.gov/SEcat5/SE-0199--0100.html"),
]
# A catalog row once the links are stripped: number, year, month, day, TD time, Delta T,
# lunation number, Saros number, type.
ROW = re.compile(r"^\s*\d{5}\s+(-?\d{4}) (\w{3}) (\d\d)\s+(\d\d:\d\d:\d\d)\s+(\d+)\s+-?\d+\s+\d+\s+(\S+)")
MONTHS = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()


def main():
    rows = []
    for kind, url in PAGES:
        with urllib.request.urlopen(url, timeout=60) as response:
            text = html.unescape(re.sub(r"<[^>]+>", "", response.read().decode("latin-1")))
        for line in text.splitlines():
            match = ROW.match(line)
            if not match:
                continue
            year, month, day, time, delta_t, kind_code = match.groups()
            if FIRST_YEAR <= int(year) <= LAST_YEAR:
                date = f"{int(year)}-{MONTHS.index(month) + 1:02d}-{day}T{time}"
                rows.append((kind, date, delta_t, kind_code))
    out = pathlib.Path(__file__).resolve().parent.parent / "Tests/MechanismTests/Data/nasa-eclipses.csv"
    out.parent.mkdir(parents=True, exist_ok=True)
    with out.open("w", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow(["kind", "td", "delta_t_s", "type"])
        writer.writerows(rows)
    print(f"{len(rows)} eclipses written to {out}")


if __name__ == "__main__":
    main()

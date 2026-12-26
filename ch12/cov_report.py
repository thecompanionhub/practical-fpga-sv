#!/usr/bin/env python3
"""cov_report.py - read Verilator coverage files and print the functional
coverage: every covergroup bin and cover property, with its hit count.
Give several files to add up the hits of several runs; --holes lists
only the bins that no run hit.

  python3 cov_report.py run1.dat [run2.dat ...] [--holes]
"""
import re
import sys


def records(path):
    """Yield (fields, count) for each 'C' line. Fields are separated by
    \\x01 and each is a one-letter (or longer) key, \\x02, then a value."""
    with open(path, encoding="latin-1") as f:
        for line in f:
            m = re.match(r"C '(.*)' (\d+)$", line.rstrip("\n"))
            if not m:
                continue
            fields = {}
            for item in m.group(1).split("\x01"):
                if "\x02" in item:
                    k, v = item.split("\x02", 1)
                    fields[k] = v
            yield fields, int(m.group(2))


def main():
    paths = [a for a in sys.argv[1:] if not a.startswith("--")]
    holes_only = "--holes" in sys.argv
    groups = {}                      # name -> {bin: count}
    for path in paths or ["coverage.dat"]:
        for f, n in records(path):
            kind = f.get("t", "")
            if kind == "covergroup":     # h = instance.group.point.bin
                name, _, binname = f.get("h", "?").rpartition(".")
            elif kind == "user":         # cover property
                name = "cover properties"
                binname = f.get("h", "?").split(".")[-1]
            else:
                continue
            bins = groups.setdefault(name, {})
            bins[binname] = bins.get(binname, 0) + n
    total = hit = 0
    for name in sorted(groups):
        bins = list(groups[name].items())
        got = sum(1 for _, n in bins if n > 0)
        total += len(bins)
        hit += got
        print(f"{name}: {got}/{len(bins)} bins")
        for b, n in bins:
            if n == 0 or not holes_only:
                print(f"    {'HOLE ' if n == 0 else '     '}{b:30s} {n}")
    pct = 100.0 * hit / total if total else 0.0
    print(f"TOTAL {hit}/{total} bins hit, {pct:.1f}%")


if __name__ == "__main__":
    main()

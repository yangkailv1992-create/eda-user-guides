#!/usr/bin/env python3
"""Collect per-stage FC runtime ("SV_INFO runtime <h>h") from the latest run
of each module.

Layout assumed:  <base>/<user>/<module>/<run>/.../fc_<stage>.log[.gz]
"latest run" = the run directory (direct child of <module>) with the newest
mtime. Use --run-glob to restrict which children count as runs.

Usage:
  runtime_report.py                         # default base + mapping below
  runtime_report.py --base /path --run-glob 'run_*'
  runtime_report.py --csv runtime.csv
"""
import argparse, glob, gzip, os, re, sys

BASE = "/networkpub/project/tx82c/work/wx"
MAPPING = [
    ("wx_lvyangkai",  ["noc_00", "noc_01"]),
    ("wx_zhangxinyu", ["noc_10", "noc_11"]),
    ("wx_xunjun",     ["noc_20", "noc_21"]),
    ("wx_lixuan",     ["noc_30", "noc_31"]),
]
# matches the printed value, not the `puts "SV_INFO runtime [expr ...]h"` echo
RT_RE = re.compile(r"^\s*SV_INFO runtime\s+([0-9.eE+-]+)\s*h\s*$")
LOG_RE = re.compile(r"^(?:fc_)?(.+?)\.log(?:\.gz)?$")


def latest_run(mod_dir, run_glob):
    runs = [d for d in glob.glob(os.path.join(mod_dir, run_glob)) if os.path.isdir(d)]
    if not runs:
        return None
    return max(runs, key=os.path.getmtime)


def read_runtime(path):
    opener = gzip.open if path.endswith(".gz") else open
    val = None
    try:
        with opener(path, "rt", errors="replace") as f:
            for line in f:
                if "SV_INFO runtime" in line:
                    m = RT_RE.match(line)
                    if m:
                        val = float(m.group(1))   # keep the last one
    except (OSError, EOFError) as e:
        sys.stderr.write("warning: cannot read %s: %s\n" % (path, e))
    return val


def stage_logs(run_dir):
    logs = []
    for root, _, files in os.walk(run_dir):
        for fn in files:
            m = LOG_RE.match(fn)
            if m:
                logs.append((os.path.getmtime(os.path.join(root, fn)), m.group(1),
                             os.path.join(root, fn)))
    logs.sort()                     # stage order = log finish order
    out = []
    for _, stage, path in logs:
        rt = read_runtime(path)
        if rt is not None:
            out.append((stage, rt, path))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--base", default=BASE)
    ap.add_argument("--run-glob", default="*", help="which children of <module> are runs")
    ap.add_argument("--csv", help="also write a module x stage CSV")
    a = ap.parse_args()

    results = []        # (user, module, run, [(stage, h, path)])
    for user, mods in MAPPING:
        for mod in mods:
            mdir = os.path.join(a.base, user, mod)
            if not os.path.isdir(mdir):
                print("%-14s %-7s  (missing dir %s)" % (user, mod, mdir))
                results.append((user, mod, None, []))
                continue
            run = latest_run(mdir, a.run_glob)
            results.append((user, mod, run, stage_logs(run) if run else []))

    for user, mod, run, st in results:
        print("\n== %s / %s  latest run: %s" % (user, mod, run or "-"))
        if not st:
            print("   (no SV_INFO runtime found)")
            continue
        for stage, h, _ in st:
            print("   %-20s %8.2f h" % (stage, h))
        print("   %-20s %8.2f h" % ("TOTAL", sum(h for _, h, _ in st)))

    # summary matrix
    stages = []
    for _, _, _, st in results:
        for s, _, _ in st:
            if s not in stages:
                stages.append(s)
    hdr = ["user", "module"] + stages + ["TOTAL"]
    rows = []
    for user, mod, run, st in results:
        d = dict((s, h) for s, h, _ in st)
        rows.append([user, mod] + ["%.2f" % d[s] if s in d else "-" for s in stages]
                    + ["%.2f" % sum(d.values()) if d else "-"])
    w = [max(len(str(r[i])) for r in [hdr] + rows) for i in range(len(hdr))]
    print("\n== summary (hours)")
    for r in [hdr] + rows:
        print("  ".join(str(c).rjust(w[i]) if i > 1 else str(c).ljust(w[i])
                        for i, c in enumerate(r)))
    if a.csv:
        with open(a.csv, "w") as f:
            for r in [hdr] + rows:
                f.write(",".join(r) + "\n")
        print("\ncsv written: %s" % a.csv)


if __name__ == "__main__":
    main()

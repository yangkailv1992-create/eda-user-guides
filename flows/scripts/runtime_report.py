#!/usr/bin/env python3
"""Collect per-stage FC runtime ("SV_INFO runtime <h>h") from the latest run
of each module.

Directory layout differs per user, so runs are discovered by searching
<base>/<user>/ recursively:
  - a "log dir" is any directory that directly contains fc_*.log[.gz]
  - the run dir is its parent when the log dir is named "logs", else itself
  - the run belongs to a module when some path component matches the module
    name with or without "_" (noc_00 matches noc_00, noc00, noc00_xxx)
  - latest run = run whose newest log file has the newest mtime
e.g. .../wx_lvyangkai/noc/noc00/works/1214_predft_bound/logs/fc_placeOpt.log.gz

Usage:
  runtime_report.py
  runtime_report.py --base /path --csv runtime.csv
  runtime_report.py --all-runs          # also list every run found, newest first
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


PRUNE_SUFFIX = (".nlib", ".ndm", ".dlib", ".tlup", ".gds", ".oas")


def _mod_re(mod):
    base = mod.replace("_", "")
    # noc_00 -> noc_?00 not followed by another digit
    pat = "_?".join([re.escape(base[:len(base.rstrip("0123456789"))]),
                     re.escape(base[len(base.rstrip("0123456789")):])])
    return re.compile(r"^%s(?!\d)" % pat, re.I)


def find_runs(user_dir, max_depth):
    """{run_dir: newest_log_mtime} for every run under user_dir."""
    runs = {}
    top = user_dir.rstrip(os.sep).count(os.sep)
    for root, dirs, files in os.walk(user_dir):
        logs = [f for f in files if f.startswith("fc_") and LOG_RE.match(f)]
        if logs:
            run = os.path.dirname(root) if os.path.basename(root) == "logs" else root
            mt = 0.0
            for f in logs:
                try:
                    mt = max(mt, os.path.getmtime(os.path.join(root, f)))
                except OSError:
                    pass
            runs[run] = max(runs.get(run, 0.0), mt)
        if root.count(os.sep) - top >= max_depth:
            dirs[:] = []
        else:
            dirs[:] = [d for d in dirs if not d.endswith(PRUNE_SUFFIX)
                       and not os.path.islink(os.path.join(root, d))]
    return runs


def runs_of_module(runs, user_dir, mod):
    rx = _mod_re(mod)
    out = []
    for run, mt in runs.items():
        rel = os.path.relpath(run, user_dir).split(os.sep)
        if any(rx.match(c) for c in rel):
            out.append((mt, run))
    out.sort(reverse=True)
    return out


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
    for d in (os.path.join(run_dir, "logs"), run_dir):
        if not os.path.isdir(d):
            continue
        for fn in os.listdir(d):
            m = LOG_RE.match(fn)
            if m and fn.startswith("fc_"):
                p = os.path.join(d, fn)
                logs.append((os.path.getmtime(p), m.group(1), p))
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
    ap.add_argument("--max-depth", type=int, default=8, help="search depth below <user>")
    ap.add_argument("--all-runs", action="store_true", help="list all runs found per module")
    ap.add_argument("--csv", help="also write a module x stage CSV")
    a = ap.parse_args()

    import time
    results = []        # (user, module, run, [(stage, h, path)])
    for user, mods in MAPPING:
        udir = os.path.join(a.base, user)
        if not os.path.isdir(udir):
            print("%-14s (missing dir %s)" % (user, udir))
            results += [(user, m, None, []) for m in mods]
            continue
        runs = find_runs(udir, a.max_depth)
        for mod in mods:
            cand = runs_of_module(runs, udir, mod)
            if a.all_runs:
                print("\n-- %s / %s : %d run(s)" % (user, mod, len(cand)))
                for mt, r in cand:
                    print("   %s  %s" % (time.strftime("%Y-%m-%d %H:%M", time.localtime(mt)), r))
            run = cand[0][1] if cand else None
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

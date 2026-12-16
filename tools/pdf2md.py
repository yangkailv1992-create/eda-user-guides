#!/usr/bin/env python3
"""Convert an EDA user guide PDF into per-chapter Markdown files plus an index.

Usage: python3 tools/pdf2md.py <pdf> <tool> <doc_name> [--split-level N]
Example: python3 tools/pdf2md.py icc2_ug.pdf icc2 user_guide
Output:  docs/<tool>/<doc_name>/NN_<chapter>.md, docs/<tool>/<doc_name>/index.md,
         and a refreshed top-level index.md.
"""
import argparse
import pathlib
import re

import fitz

ROOT = pathlib.Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"


def slug(text, limit=60):
    s = re.sub(r"[^\w\-]+", "_", text.strip().lower()).strip("_")
    return s[:limit] or "section"


def page_text(doc, pno):
    text = doc[pno].get_text("text")
    text = re.sub(r"[ \t]+\n", "\n", text)
    return re.sub(r"\n{3,}", "\n\n", text).strip()


def chapters(toc, page_count, level):
    tops = [(t, p) for lvl, t, p in toc if lvl == level and p > 0]
    if not tops:
        return [("full_document", 1, page_count)]
    out = []
    if tops[0][1] > 1:
        out.append(("front_matter", 1, tops[0][1] - 1))
    for i, (title, start) in enumerate(tops):
        end = tops[i + 1][1] - 1 if i + 1 < len(tops) else page_count
        out.append((title, start, max(start, end)))
    return out


def convert(pdf, tool, name, level):
    doc = fitz.open(pdf)
    toc = doc.get_toc(simple=True)
    out_dir = DOCS / tool / name
    out_dir.mkdir(parents=True, exist_ok=True)
    for old in out_dir.glob("*.md"):
        old.unlink()
    title = doc.metadata.get("title") or pathlib.Path(pdf).stem
    subject = doc.metadata.get("subject") or ""
    idx = [f"# {tool} / {name}\n", f"Source: `{pathlib.Path(pdf).name}` ({doc.page_count} pages). {title}. {subject}\n"]
    for n, (ctitle, start, end) in enumerate(chapters(toc, doc.page_count, level)):
        fname = f"{n:02d}_{slug(ctitle)}.md"
        body = [f"# {ctitle}\n"]
        for p in range(start - 1, end):
            body.append(f"\n<!-- page {p + 1} -->\n")
            body.append(page_text(doc, p))
        (out_dir / fname).write_text("\n".join(body) + "\n", encoding="utf-8")
        idx.append(f"\n## [{fname}]({fname}) — {ctitle} (p.{start}-{end})")
        for lvl, t, p in toc:
            if level < lvl <= level + 2 and start <= p <= end:
                idx.append(f"{'  ' * (lvl - level - 1)}- {t} (p.{p})")
    (out_dir / "index.md").write_text("\n".join(idx) + "\n", encoding="utf-8")
    print(f"wrote {out_dir}")


def refresh_root_index():
    lines = ["# EDA User Guides Index\n",
             "Search tip: `grep -rn -i '<command or option>' docs/<tool>/`; each chapter file marks pages with `<!-- page N -->`.\n",
             "Flow scripts: [flows/index.md](flows/index.md)\n",
             "| Tool | Document | Index |", "|---|---|---|"]
    for idx in sorted(DOCS.glob("*/*/index.md")):
        tool, name = idx.parent.parent.name, idx.parent.name
        lines.append(f"| {tool} | {name} | [{idx.relative_to(ROOT)}]({idx.relative_to(ROOT)}) |")
    (ROOT / "index.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("pdf")
    ap.add_argument("tool", help="e.g. icc2, fc, pt, starrc, icv")
    ap.add_argument("name", help="e.g. user_guide, cmd_ref, app_options")
    ap.add_argument("--split-level", type=int, default=1, help="TOC level that defines one output file")
    a = ap.parse_args()
    convert(a.pdf, a.tool, slug(a.name), a.split_level)
    refresh_root_index()

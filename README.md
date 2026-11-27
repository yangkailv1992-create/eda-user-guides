# eda-user-guides

EDA tool documentation (Synopsys ICC2 / Fusion Compiler / PrimeTime / StarRC, ...) converted to Markdown so Devin can grep it.
Used by the `icc2-pnr-flow` Devin skill.

## Layout
- `index.md`: list of all converted documents.
- `docs/<tool>/<doc>/index.md`: chapter table (file, page range, section titles).
- `docs/<tool>/<doc>/NN_<chapter>.md`: chapter text, with `<!-- page N -->` markers.
- Original PDFs are not committed (`.gitignore`).

## Add a document
```bash
pip install -r requirements.txt
python3 tools/pdf2md.py path/to/icc2_user_guide.pdf icc2 user_guide
```
Use `--split-level 2` when level-1 bookmarks are too coarse.

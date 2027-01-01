#!/usr/bin/env python3
"""Compare the figures this repository builds with the figures in the manuscript.

Reads ../figure_index.csv (one row per manuscript figure). For every row whose output
exists, it finds the manuscript's copy of that figure by file name in the folder you
give, then

  1. reports whether the two files are byte-identical (SHA-256);
  2. if not, renders both to the same size and reports the mean absolute pixel
     difference and the share of pixels that differ by more than 10 %;
  3. writes a side-by-side image (manuscript | repository | difference) per figure.

It ends with a Markdown table, one line per manuscript figure, including those the
repository does not build yet (their status comes from the index).

Usage (from PlotScripts/):

    python Tools/compare_with_submitted.py --submitted /path/to/manuscript/figures \
        --out /tmp/figure_comparison

--submitted is searched recursively, so a folder holding Main/ and SI/ works. Give it
more than once to search several folders; the first folder holding a file name wins.
Prefer full-resolution copies of the manuscript figures. Downsampled copies never
match byte for byte, but the pixel comparison still works.

Needs numpy, matplotlib and Pillow, plus pdftoppm (poppler) for PDF figures.
"""
import argparse
import csv
import hashlib
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
PLOTSCRIPTS = HERE.parent
WIDTH = 1400  # pixels; both images are rendered or resized to this width before comparing


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def load_grey(path, tmp):
    """Return the figure as a float array in [0, 1], WIDTH pixels wide (first page for PDFs)."""
    path = Path(path)
    if path.suffix.lower() == ".pdf":
        if shutil.which("pdftoppm") is None:
            raise RuntimeError("pdftoppm not found; install poppler to compare PDF figures")
        stem = Path(tmp) / (path.stem + "_" + hashlib.md5(str(path).encode()).hexdigest()[:8])
        subprocess.run(["pdftoppm", "-png", "-singlefile", "-f", "1", "-l", "1",
                        "-scale-to-x", str(WIDTH), "-scale-to-y", "-1", str(path), str(stem)],
                       check=True)
        path = stem.with_suffix(".png")
    img = Image.open(path)
    if img.mode in ("RGBA", "LA", "P"):
        img = img.convert("RGBA")
        white = Image.new("RGBA", img.size, (255, 255, 255, 255))
        img = Image.alpha_composite(white, img)
    img = img.convert("L")
    h = round(img.height * WIDTH / img.width)
    return np.asarray(img.resize((WIDTH, h), Image.LANCZOS), dtype=float) / 255.0


def compare_pixels(a, b):
    h = min(a.shape[0], b.shape[0])
    d = np.abs(a[:h] - b[:h])
    return d, float(d.mean()), float((d > 0.10).mean()), a.shape[0] != b.shape[0]


def side_by_side(a, b, d, title, out):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    fig, ax = plt.subplots(1, 3, figsize=(18, 6 * a.shape[0] / a.shape[1] + 0.8))
    for x, img, t, cmap in zip(ax, (a, b, d), ("manuscript", "repository", "abs difference"),
                               ("gray", "gray", "magma")):
        x.imshow(img, cmap=cmap, vmin=0, vmax=1)
        x.set_title(t)
        x.axis("off")
    fig.suptitle(title)
    fig.tight_layout()
    fig.savefig(out, dpi=100)
    plt.close(fig)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--submitted", required=True, type=Path, action="append",
                   help="folder holding the manuscript's figure files (searched recursively); "
                        "give it more than once to search several folders, earlier ones first")
    p.add_argument("--out", type=Path, default=None,
                   help="folder for side-by-side images (default: no images)")
    p.add_argument("--index", type=Path, default=PLOTSCRIPTS / "figure_index.csv")
    args = p.parse_args()

    if args.out:
        args.out.mkdir(parents=True, exist_ok=True)
    found = {}
    for folder in args.submitted:
        if not folder.is_dir():
            sys.exit(f"not a folder: {folder}")
        for f in sorted(folder.rglob("*")):
            if f.is_file():
                found.setdefault(f.name, f)

    rows = list(csv.DictReader(open(args.index, newline="")))
    table = ["| Figure | Manuscript file | Script | Status | Check |", "|---|---|---|---|---|"]
    with tempfile.TemporaryDirectory() as tmp:
        for r in rows:
            check = ""
            ours = PLOTSCRIPTS / r["output"] if r["output"] else None
            theirs = found.get(r["manuscript_file"])
            if ours is None:
                check = "not built here"
            elif not ours.exists():
                check = "output missing (run the script)"
            elif theirs is None:
                check = "manuscript file not found"
            elif sha256(ours) == sha256(theirs):
                check = "byte-identical"
            else:
                try:
                    a, b = load_grey(theirs, tmp), load_grey(ours, tmp)
                    d, mad, frac, hdiff = compare_pixels(a, b)
                    if mad < 1e-3 and frac < 1e-3 and not hdiff:
                        check = "pixel-identical (bytes differ)"
                    else:
                        check = f"pixels differ: mean abs diff {mad:.3f}, {100 * frac:.1f}% of pixels by >10%"
                    if hdiff:
                        check += " (aspect differs)"
                    if args.out:
                        side_by_side(a, b, d, f"{r['figure']}: {r['manuscript_file']}",
                                     args.out / (r["figure"].replace(" ", "") + "_compare.png"))
                except Exception as e:  # keep going; report the problem in the table
                    check = f"could not compare ({type(e).__name__}; is the file complete?)"
            script = f"`{r['script']}`" if r["script"] else ""
            table.append(f"| {r['figure']} | {r['manuscript_file']} | {script} | {r['status']} | {check} |")
            print(f"{r['figure']:7s} {r['status']:20s} {check}", file=sys.stderr)
    print("\n".join(table))


if __name__ == "__main__":
    main()

"""Supplementary figures on the robustness of the physical-state clustering.

Draws six Supplementary Figures from the stored clustering results, with no refitting:

    Supplementary Fig. 19  FigureS7_ClusterValidationMetrics.pdf   validation indices against k, CAM22 and WINTERC-G
    Supplementary Fig. 20  FigureS8_GMMvsKMeansComparison.pdf      GMM and K-means classes in feature space (CAM22)
    Supplementary Fig. 21  FigureS9_GMMvsAgglomerativeComparison.pdf  GMM and agglomerative classes in feature space (CAM22)
    Supplementary Fig. 22  FigureS10_TSNEComparisonWINTERC.pdf     the three algorithms in t-SNE space (WINTERC-G)
    Supplementary Fig. 23  FigureS11_TSNEComparisonCAM22.pdf       the three algorithms in t-SNE space (CAM22)
    Supplementary Fig. 24  FigureS12_ClusterNumberSensitivity.pdf  GMM at k = 4, 5, 6: t-SNE, contingency tables, adjusted Rand index

The file names are the ones the SI includes, so an output can replace the file in the SI's Figures/SI folder.

Inputs (written by ../../Data/MachineLearningData/rf_global_clustering/codes/main.py):
    results/clustered_data_Neg_{CAM22,WINT}.csv    labels for every algorithm and k, and the t-SNE coordinates
    results/clustering_metrics_Neg_{CAM22,WINT}.csv  silhouette, Davies-Bouldin and Calinski-Harabasz indices

Class names. The manuscript classes are the CAM22 GMM k = 4 labels: 2 -> C1, 3 -> C2, 0 -> C3, 1 -> C4 (see the
clustering README). Every other partition is named by matching its clusters to these classes with the assignment that
maximises the number of shared stations (Hungarian algorithm):
    - WINTERC-G GMM k = 4 is matched to the CAM22 classes (the same stations, fitted with the other thermal model);
    - K-means and agglomerative k = 4 are matched to the GMM k = 4 classes of the same thermal model;
    - GMM k = 5 and k = 6 are matched to the GMM k = 4 classes; the clusters left over become C5 and C6, in the
      order of their stored labels.

Run from this folder:
    python clustering_robustness_figures.py                 # writes to ../../Figures/SI_Clustering/
    python clustering_robustness_figures.py --outdir DIR
Dependencies: numpy, pandas, scipy, scikit-learn, matplotlib.
"""

import argparse
import os

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.lines import Line2D
from matplotlib.ticker import MultipleLocator
from scipy.optimize import linear_sum_assignment
from sklearn.metrics import adjusted_rand_score

HERE = os.path.dirname(os.path.abspath(__file__))
RESULTS = os.path.join(HERE, "..", "..", "Data", "MachineLearningData", "rf_global_clustering", "results")
DEFAULT_OUT = os.path.join(HERE, "..", "..", "Figures", "SI_Clustering")

# The manuscript classes: stored CAM22 GMM k = 4 label -> class number.
CAM22_GMM4_TO_CLASS = {2: 1, 3: 2, 0: 3, 1: 4}

CLASS_COLORS = {1: "#7b7fbf", 2: "#d48fb4", 3: "#4cb391", 4: "#e8904c", 5: "#d4af37", 6: "#7f7f7f"}
ALGO_STYLE = {  # validation-index curves
    "KMeans": dict(color="#7b7fbf", marker="o"),
    "GMM": dict(color="#c0392b", marker="s"),
    "Agglomerative": dict(color="#4cb391", marker="^"),
}
ALGO_TITLE = {"GMM": "GMM", "KMeans": "KMeans", "Agglomerative": "Agglomerative"}
MODEL_TITLE = {"CAM22": "CAM22", "WINT": "WINTERC-G"}
SELECTED_K = 4
TABLE_CMAP = LinearSegmentedColormap.from_list("table_blue", ["#ffffff", "#1f4fbf"])

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "axes.spines.top": False,
    "axes.spines.right": False,
    "pdf.fonttype": 42,
})


def font_sizes(scale):
    """Text sizes for one figure; `scale` 1 is the validation-index figure, the others use larger text."""
    return {"font.size": 12 * scale, "axes.labelsize": 13 * scale, "axes.titlesize": 13 * scale,
            "xtick.labelsize": 11 * scale, "ytick.labelsize": 11 * scale, "legend.fontsize": 12 * scale}


def fs(base):
    """A text size that follows the current figure's scale."""
    return base * plt.rcParams["font.size"] / 12


# ----------------------------------------------------------------------------------------------------------------
# Data and class names
# ----------------------------------------------------------------------------------------------------------------
def load_model(model):
    data = pd.read_csv(os.path.join(RESULTS, f"clustered_data_Neg_{model}.csv"))
    metrics = pd.read_csv(os.path.join(RESULTS, f"clustering_metrics_Neg_{model}.csv"))
    return data, metrics


def match_to_classes(labels, classes):
    """Map each stored label to a class, maximising the stations shared with `classes`.

    Labels left unmatched (when there are more clusters than classes) get new class numbers after the largest
    existing class, in the order of the stored labels.
    """
    table = pd.crosstab(labels, classes)
    rows, cols = linear_sum_assignment(-table.values)
    mapping = {table.index[r]: table.columns[c] for r, c in zip(rows, cols)}
    next_class = int(max(classes.max(), max(mapping.values()))) + 1
    for label in sorted(table.index):
        if label not in mapping:
            mapping[label] = next_class
            next_class += 1
    return labels.map(mapping)


def class_labels(cam, wint):
    """Class number of every station for each partition the figures use."""
    out = {}
    out["CAM22", "GMM", 4] = cam["GMM_k4"].map(CAM22_GMM4_TO_CLASS)
    out["WINT", "GMM", 4] = match_to_classes(wint["GMM_k4"], out["CAM22", "GMM", 4])
    for model, data in (("CAM22", cam), ("WINT", wint)):
        for algo in ("KMeans", "Agglomerative"):
            out[model, algo, 4] = match_to_classes(data[f"{algo}_k4"], out[model, "GMM", 4])
    for k in (5, 6):
        out["CAM22", "GMM", k] = match_to_classes(cam[f"GMM_k{k}"], out["CAM22", "GMM", 4])
    return out


# ----------------------------------------------------------------------------------------------------------------
# Shared drawing helpers
# ----------------------------------------------------------------------------------------------------------------
def panel_label(ax, letter, x=-0.12, y=1.08):
    ax.text(x, y, f"({letter})", transform=ax.transAxes, fontsize=fs(14), fontweight="bold", va="bottom", ha="left")


def light_grid(ax, style=":"):
    ax.grid(True, linestyle=style, linewidth=0.5, color="#cccccc", alpha=0.8)
    ax.set_axisbelow(True)


def class_legend(fig, classes, y=0.995):
    handles = [Line2D([], [], marker="o", linestyle="", markersize=7, markerfacecolor=CLASS_COLORS[c],
                      markeredgecolor="white", label=f"C{c}") for c in classes]
    fig.legend(handles=handles, loc="upper center", bbox_to_anchor=(0.5, y), ncol=len(classes), frameon=False,
               handletextpad=0.6, columnspacing=3.0)


def scatter_classes(ax, x, y, classes, size=22):
    for c in sorted(classes.unique()):
        sel = classes == c
        ax.scatter(x[sel], y[sel], s=size, color=CLASS_COLORS[c], edgecolor="white", linewidth=0.4, zorder=3)


# ----------------------------------------------------------------------------------------------------------------
# Supplementary Fig. 19: validation indices
# ----------------------------------------------------------------------------------------------------------------
def figure_validation_indices(metrics, outdir):
    indices = [("Silhouette", "Silhouette score"), ("Davies_Bouldin", "Davies-Bouldin index"),
               ("Calinski_Harabasz", "Calinski-Harabasz score")]
    fig, axes = plt.subplots(3, 2, figsize=(11, 11), sharex=True)
    letters = iter("abcdef")
    for row, (col, ylabel) in enumerate(indices):
        both = pd.concat([metrics["CAM22"][col], metrics["WINT"][col]])
        pad = 0.06 * (both.max() - both.min())
        for j, model in enumerate(("CAM22", "WINT")):
            ax = axes[row, j]
            m = metrics[model]
            for algo, style in ALGO_STYLE.items():
                sel = m[m["Algorithm"] == algo].sort_values("k")
                ax.plot(sel["k"], sel[col], color=style["color"], marker=style["marker"], markersize=7,
                        linewidth=1.8, label=algo, zorder=3)
            chosen = m[(m["Algorithm"] == "GMM") & (m["k"] == SELECTED_K)][col].iloc[0]
            ax.plot(SELECTED_K, chosen, marker="o", markersize=16, markerfacecolor="none",
                    markeredgecolor=ALGO_STYLE["GMM"]["color"], markeredgewidth=1.8, zorder=4)
            ax.axvline(SELECTED_K, color="#888888", linestyle="--", linewidth=0.9, zorder=1)
            ax.set_ylim(both.min() - pad, both.max() + pad)
            ax.set_xticks(range(3, 11))
            light_grid(ax)
            if j == 0:
                ax.set_ylabel(ylabel)
            if row == 0:
                ax.set_title(MODEL_TITLE[model], fontstyle="italic", color="#444444", pad=10)
            if row == 2:
                ax.set_xlabel("Number of clusters, k")
            panel_label(ax, next(letters))
    handles = [Line2D([], [], color=s["color"], marker=s["marker"], markersize=7, linewidth=1.8, label=a)
               for a, s in ALGO_STYLE.items()]
    handles.append(Line2D([], [], color="#555555", linestyle="--", linewidth=1.0, label=f"Selected k = {SELECTED_K}"))
    fig.legend(handles=handles, loc="upper center", bbox_to_anchor=(0.5, 1.0), ncol=4, frameon=False,
               columnspacing=2.5)
    fig.tight_layout(rect=(0, 0, 1, 0.965), h_pad=2.2, w_pad=2.5)
    save(fig, outdir, "FigureS7_ClusterValidationMetrics")


# ----------------------------------------------------------------------------------------------------------------
# Supplementary Figs. 20 and 21: GMM against another algorithm in feature space (CAM22)
# ----------------------------------------------------------------------------------------------------------------
def figure_feature_space(cam, labels, other):
    panels = [  # x column, y column, x label, y label, x tick step, y tick step
        ("Temperature_N_CAM22", "dVsCAM22RF_Neg", "Temperature (°C)", r"Velocity perturbation $dV_s$ (%)", 250, 2.5),
        ("Neg_Depth", "logS_AttenuationRF_Neg", "Depth (km)", r"Attenuation ln($Q^{-1}$)", 50, 0.5),
        ("Neg_Depth", "Temperature_N_CAM22", "Depth (km)", "Temperature (°C)", 50, 200),
    ]
    fig, axes = plt.subplots(2, 3, figsize=(15.5, 10))
    letters = iter("abcdef")
    for i, algo in enumerate(("GMM", other)):
        classes = labels["CAM22", algo, 4]
        for j, (xcol, ycol, xlabel, ylabel, xstep, ystep) in enumerate(panels):
            ax = axes[i, j]
            scatter_classes(ax, cam[xcol], cam[ycol], classes)
            ax.set_xlabel(xlabel)
            ax.set_ylabel(ylabel)
            light_grid(ax, "--")
            ax.xaxis.set_major_locator(MultipleLocator(xstep))
            ax.yaxis.set_major_locator(MultipleLocator(ystep))
            panel_label(ax, next(letters), x=-0.02)
    for j in range(3):  # each column plots one quantity pair: share its ranges across the two rows
        for get, put in ((lambda a: a.get_xlim(), lambda a, v: a.set_xlim(v)),
                         (lambda a: a.get_ylim(), lambda a, v: a.set_ylim(v))):
            lims = [get(axes[i, j]) for i in range(2)]
            for i in range(2):
                put(axes[i, j], (min(l[0] for l in lims), max(l[1] for l in lims)))
    class_legend(fig, [1, 2, 3, 4])
    fig.tight_layout(rect=(0.045, 0, 1, 0.96), h_pad=2.5, w_pad=3.0)
    for i, algo in enumerate(("GMM", other)):  # row names in the left margin, clear of the y-axis labels
        box = axes[i, 0].get_position()
        fig.text(0.012, (box.y0 + box.y1) / 2, ALGO_TITLE[algo], rotation=90, fontsize=fs(16), fontweight="bold",
                 ha="center", va="center")
    return fig


# ----------------------------------------------------------------------------------------------------------------
# Supplementary Figs. 22 and 23: the three algorithms in t-SNE space
# ----------------------------------------------------------------------------------------------------------------
def figure_tsne_algorithms(data, labels, model):
    fig, axes = plt.subplots(1, 3, figsize=(18, 6.3), sharex=True, sharey=True)
    for ax, algo, letter in zip(axes, ("GMM", "KMeans", "Agglomerative"), "abc"):
        scatter_classes(ax, data["tsne_1"], data["tsne_2"], labels[model, algo, 4])
        ax.set_title(ALGO_TITLE[algo], fontstyle="italic", color="#444444", pad=10)
        ax.set_xlabel("t-SNE 1")
        light_grid(ax, "--")
        panel_label(ax, letter, x=-0.14)
    axes[0].set_ylabel("t-SNE 2")
    class_legend(fig, [1, 2, 3, 4])
    fig.tight_layout(rect=(0, 0, 1, 0.93), w_pad=3.0)
    return fig


# ----------------------------------------------------------------------------------------------------------------
# Supplementary Fig. 24: sensitivity to the number of clusters (CAM22 GMM)
# ----------------------------------------------------------------------------------------------------------------
def contingency_panel(ax, rows, cols, letter, k):
    table = pd.crosstab(rows, cols).reindex(index=range(1, 5), columns=range(1, k + 1), fill_value=0)
    counts = table.values
    share = counts / counts.sum(axis=1, keepdims=True)
    ax.imshow(counts / counts.max(), cmap=TABLE_CMAP, vmin=0, vmax=1, aspect="auto")
    for i in range(counts.shape[0]):
        for j in range(counts.shape[1]):
            dark = counts[i, j] / counts.max() > 0.45
            colour = "white" if dark else "black"
            ax.text(j, i - 0.13, f"{counts[i, j]}", ha="center", va="center", fontsize=fs(12), fontweight="bold",
                    color=colour)
            ax.text(j, i + 0.25, f"{share[i, j]:.0%}", ha="center", va="center", fontsize=fs(9), color=colour)
    ax.set_xticks(range(k), [f"C{c}" for c in range(1, k + 1)])
    ax.set_yticks(range(4), [f"C{c}" for c in range(1, 5)])
    ax.set_xlabel(f"GMM k = {k} cluster")
    ax.set_ylabel("GMM k = 4 cluster")
    for s in ax.spines.values():
        s.set_visible(True)
        s.set_linewidth(0.8)
    panel_label(ax, letter, x=-0.14, y=1.03)


def figure_cluster_number(cam, labels, outdir):
    fig = plt.figure(figsize=(15, 11))
    grid = fig.add_gridspec(2, 3, height_ratios=(1, 1), hspace=0.42, wspace=0.28,
                            left=0.06, right=0.98, top=0.9, bottom=0.07)
    tsne_axes = [fig.add_subplot(grid[0, j]) for j in range(3)]
    for ax, k, letter in zip(tsne_axes, (4, 5, 6), "abc"):
        scatter_classes(ax, cam["tsne_1"], cam["tsne_2"], labels["CAM22", "GMM", k])
        ax.set_title(f"k = {k}", fontstyle="italic", color="#444444", pad=10)
        ax.set_xlabel("t-SNE 1")
        ax.set_ylabel("t-SNE 2")
        light_grid(ax, "--")
        panel_label(ax, letter, x=-0.14)
    contingency_panel(fig.add_subplot(grid[1, 0]), labels["CAM22", "GMM", 4], labels["CAM22", "GMM", 5], "d", 5)
    contingency_panel(fig.add_subplot(grid[1, 1]), labels["CAM22", "GMM", 4], labels["CAM22", "GMM", 6], "e", 6)

    ax = fig.add_subplot(grid[1, 2])
    pairs = [("k4 vs k5", "GMM_k4", "GMM_k5"), ("k4 vs k6", "GMM_k4", "GMM_k6"), ("k5 vs k6", "GMM_k5", "GMM_k6")]
    values = [adjusted_rand_score(cam[a], cam[b]) for _, a, b in pairs]
    ax.bar(range(3), values, width=0.6, color="#c0392b", edgecolor="black", linewidth=0.6, alpha=0.9, zorder=3)
    for x, v in enumerate(values):
        ax.text(x, v + 0.02, f"{v:.2f}", ha="center", va="bottom", fontsize=fs(13), fontweight="bold")
    ax.axhline(1.0, color="#888888", linestyle="--", linewidth=0.8)
    ax.set_xticks(range(3), [p[0] for p in pairs])
    ax.set_ylim(0, 1.0)
    ax.set_ylabel("Adjusted Rand Index")
    ax.grid(True, axis="y", linestyle="--", linewidth=0.6, color="#bbbbbb")
    ax.set_axisbelow(True)
    panel_label(ax, "f", x=-0.14, y=1.03)

    class_legend(fig, [1, 2, 3, 4, 5, 6])
    save(fig, outdir, "FigureS12_ClusterNumberSensitivity")
    return dict(zip([p[0] for p in pairs], values))


# ----------------------------------------------------------------------------------------------------------------
def save(fig, outdir, name):
    path = os.path.join(outdir, name + ".pdf")
    fig.savefig(path, bbox_inches="tight")
    fig.savefig(os.path.join(outdir, name + ".png"), dpi=200, bbox_inches="tight")
    plt.close(fig)
    print("wrote", os.path.relpath(path))


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--outdir", default=DEFAULT_OUT, help="folder for the PDF and PNG outputs")
    outdir = parser.parse_args().outdir
    os.makedirs(outdir, exist_ok=True)

    cam, cam_metrics = load_model("CAM22")
    wint, wint_metrics = load_model("WINT")
    if not (cam["StationName"].values == wint["StationName"].values).all():
        raise ValueError("the CAM22 and WINTERC-G tables list the stations in a different order")
    labels = class_labels(cam, wint)

    with plt.rc_context(font_sizes(1.0)):
        figure_validation_indices({"CAM22": cam_metrics, "WINT": wint_metrics}, outdir)
    with plt.rc_context(font_sizes(1.2)):
        for other, name in (("KMeans", "FigureS8_GMMvsKMeansComparison"),
                            ("Agglomerative", "FigureS9_GMMvsAgglomerativeComparison")):
            save(figure_feature_space(cam, labels, other), outdir, name)
        save(figure_tsne_algorithms(wint, labels, "WINT"), outdir, "FigureS10_TSNEComparisonWINTERC")
        save(figure_tsne_algorithms(cam, labels, "CAM22"), outdir, "FigureS11_TSNEComparisonCAM22")
    with plt.rc_context(font_sizes(1.15)):
        ari = figure_cluster_number(cam, labels, outdir)
    print("adjusted Rand index:", ", ".join(f"{k} {v:.2f}" for k, v in ari.items()))


if __name__ == "__main__":
    main()

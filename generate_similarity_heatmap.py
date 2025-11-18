#!/usr/bin/env python3
import sys
import os
import glob
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

# ------------------------------------------------------
# Usage: python generate_similarity_heatmap.py blast_dir/ output.png
# ------------------------------------------------------

if len(sys.argv) != 3:
    print("Usage: python generate_similarity_heatmap.py <blast_results_directory> <output_heatmap.png>")
    sys.exit(1)

blast_dir = sys.argv[1]
out_png = sys.argv[2]

blast_files = glob.glob(os.path.join(blast_dir, "*.tsv"))

if len(blast_files) == 0:
    print("No BLAST result files (*.tsv) found in directory.")
    sys.exit(1)

pairs = []
species = set()

# -----------------------------------------
# Extract PI (percent identity) from BLAST
# -----------------------------------------
for f in blast_files:
    base = os.path.basename(f).replace(".tsv", "")
    
    # Example: mouse_vs_human
    if "_vs_" not in base:
        continue

    s1, s2 = base.split("_vs_")
    species.update([s1, s2])

    df = pd.read_csv(f, sep="\t", header=None)
    if df.empty:
        mean_pid = 0
    else:
        mean_pid = df[2].mean()  # column 2 = pident

    pairs.append((s1, s2, mean_pid))

species = sorted(list(species))
N = len(species)

# Initialize similarity matrix
mat = np.zeros((N, N), dtype=float)

# Fill matrix (symmetrically)
for s1, s2, pid in pairs:
    i = species.index(s1)
    j = species.index(s2)
    mat[i, j] = pid
    mat[j, i] = pid

# -----------------------------------------
# Generate heatmap
# -----------------------------------------
plt.figure(figsize=(10, 8))
plt.imshow(mat, interpolation="nearest")
plt.title("BLAST Similarity Matrix (Mean Percent Identity)")
plt.colorbar(label="Percent Identity")
plt.xticks(range(N), species, rotation=45, ha="right")
plt.yticks(range(N), species)

plt.tight_layout()
plt.savefig(out_png, dpi=300)
print(f"Heatmap saved to {out_png}")

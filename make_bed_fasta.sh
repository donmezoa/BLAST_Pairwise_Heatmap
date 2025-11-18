#!/usr/bin/env bash
set -euo pipefail

# -------------------------------
# Usage: make_bed_fasta.sh bed.bed genome.fa output.fa
# Requires: bedtools (bedtools getfasta)
# -------------------------------

if [[ $# -ne 3 ]]; then
    echo "Usage: $0 <bed.bed> <genome.fasta> <output.fasta>"
    exit 1
fi

BED=$1
GENOME=$2
OUT=$3

if ! command -v bedtools &> /dev/null; then
    echo "ERROR: bedtools is required but not installed."
    exit 1
fi

echo "Extracting bed sequences..."
bedtools getfasta \
    -fi "$GENOME" \
    -bed "$BED" \
    -fo "$OUT" \
    -name # uses full BED names as FASTA headers

echo "Done. Wrote FASTA to: $OUT"

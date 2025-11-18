#!/usr/bin/env bash
set -euo pipefail

# -----------------------------------------
# Usage: run_pairwise_blast.sh fasta_list.txt output_directory/
# Requires: makeblastdb, blastn (BLAST+)
# bash run_pairwise_blast.sh fasta_list.txt blast_results/
# -----------------------------------------

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <fasta_list.txt> <output_dir>"
    exit 1
fi

LIST=$1
OUTDIR=$2

mkdir -p "$OUTDIR"

if ! command -v blastn &> /dev/null; then
    echo "ERROR: BLAST+ tools not installed."
    exit 1
fi

FASTAS=($(cat "$LIST"))
N=${#FASTAS[@]}

echo "Performing all pairwise BLAST comparisons among ${N} FASTA files..."

for ((i=0; i<$N; i++)); do
    for ((j=i+1; j<$N; j++)); do

        F1=${FASTAS[$i]}
        F2=${FASTAS[$j]}

        base1=$(basename "$F1" .fa)
        base2=$(basename "$F2" .fa)

        pair_out="${OUTDIR}/${base1}_vs_${base2}.tsv"

        echo "Indexing $F2 ..."
        makeblastdb -in "$F2" -dbtype nucl -out "$OUTDIR/db_${base2}" > /dev/null

        echo "BLAST: $base1 → $base2"
        blastn -query "$F1" \
               -db "$OUTDIR/db_${base2}" \
               -out "$pair_out" \
               -outfmt "6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore"

        echo "Wrote: $pair_out"
    done
done

echo "All pairwise BLAST comparisons completed."

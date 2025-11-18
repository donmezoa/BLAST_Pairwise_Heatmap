# Promoter BLAST Pipeline

A set of scripts for generating promoter FASTA files from BED coordinates, running pairwise BLAST comparisons, and producing similarity heatmaps.

These tools support comparative genomics workflows where promoter conservation across species is of interest. The scripts are modular, accept plain-text inputs, and avoid hard-coded paths.

---

## Overview

This repository includes three main components:

1. **FASTA generation script**  
   Extract promoter sequences from genome FASTA files using BED coordinates.

2. **Pairwise BLAST script**  
   Run nucleotide BLAST comparisons between multiple promoter FASTA files.

3. **Similarity heatmap generator**  
   Build a percent-identity matrix from BLAST results and plot a heatmap.

---

## Scripts

### 1. `make_bed_fasta.sh`

Converts promoter coordinates into FASTA sequences using `bedtools getfasta`.

**Inputs:**
- BED file  
- Genome FASTA  
- Output FASTA name

**Usage:**
```bash
./make_bed_fasta.sh promoters.bed genome.fa promoters.fa
```

### 2. `run_pairwise_blast.sh`

Runs pairwise BLAST comparisons for all FASTA files listed in a text file.

**Inputs:**
- Text file containing FASTA filenames (one per line)
- Output directory for BLAST results

**Usage:**
```bash
./run_pairwise_blast.sh fasta_list.txt blast_results/
```
For each FASTA file, the script:
- builds a BLAST database (makeblastdb)
- runs blastn against all other files
- writes results to .tsv files

### 3. `generate_similarity_heatmap.py`

Reads BLAST result files, computes mean percent identity values, and generates a heatmap.

**Inputs:**
- Directory containing BLAST .tsv files
- Output PNG filename

**Usage:**
```bash
python3 generate_similarity_heatmap.py blast_results/ similarity_matrix.png
```

The script:
- collects BLAST outputs with glob
- extracts percent identity values
- builds an n×n similarity matrix
- plots a heatmap using matplotlib




## Dependencies
### Command-line tools
- `bedtools`
- `makeblastdb` and `blastn` (NCBI BLAST+)
### Python libraries
`pandas`
`numpy`
`matplotlib`


## Example Workflow
1. Extract promoter sequences
```bash
./make_promoter_fasta.sh speciesA.bed speciesA.fa speciesA_promoters.fa
./make_promoter_fasta.sh speciesB.bed speciesB.fa speciesB_promoters.fa
```
2. List all promoter FASTA files
```bash
echo speciesA_promoters.fa > fasta_list.txt
echo speciesB_promoters.fa >> fasta_list.txt
```
3. Run pairwise BLAST
```bash
./run_pairwise_blast.sh fasta_list.txt blast_results/
```
4. Generate similarity heatmap
```bash
python3 generate_similarity_heatmap.py blast_results/ promoters_similarity.png
```



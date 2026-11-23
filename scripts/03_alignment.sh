
#!/usr/bin/env bash

# ==========================================================
# Project: WES Germline Variant Analysis
# Sample: NA12878
# Step 03: Read Alignment using BWA-MEM
# BAM processing using SAMtools
# Reference: GRCh37 chromosome 22
# ==========================================================

set -Eeuo pipefail

PROJECT_DIR="$HOME/WES_Project"
cd "$PROJECT_DIR"

echo "=========================================="
echo " STEP 03: READ ALIGNMENT"
echo "=========================================="

# Reference genome
REFERENCE="data/ref/chr22.fa"

# Trimmed paired-end reads
R1="data/trimmed/NA12878_R1_trimmed.fastq.gz"
R2="data/trimmed/NA12878_R2_trimmed.fastq.gz"

# Output BAM
OUTPUT_BAM="results/align/NA12878.sorted.bam"

# Read group information
RG='@RG\tID:NA12878_L1\tSM:NA12878\tPL:ILLUMINA\tLB:exome1\tPU:NA12878_L1'

# Create output directories
mkdir -p results/align logs

# Check required files
for file in "$REFERENCE" "$R1" "$R2"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Input file not found: $file"
        exit 1
    fi
done

# Check software
for tool in bwa samtools; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "ERROR: $tool is not installed or not in PATH."
        exit 1
    fi
done

# Check BWA index
if [[ ! -f "${REFERENCE}.bwt" ]]; then
    echo "ERROR: BWA index not found for $REFERENCE"
    exit 1
fi

echo "Running BWA-MEM alignment and SAMtools sorting..."

set -o pipefail

bwa mem -t 2 -R "$RG" \
    "$REFERENCE" \
    "$R1" \
    "$R2" \
    2> logs/bwa.log \
    | samtools sort -@ 2 -o "$OUTPUT_BAM" -

# Index sorted BAM
samtools index "$OUTPUT_BAM"

echo "=========================================="
echo " ALIGNMENT COMPLETED"
echo "=========================================="

echo "Sorted BAM: $OUTPUT_BAM"
echo "BAM index: ${OUTPUT_BAM}.bai"
echo "BWA log: logs/bwa.log"

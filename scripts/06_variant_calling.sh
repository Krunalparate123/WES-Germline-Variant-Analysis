
#!/usr/bin/env bash

# ==========================================================
# Project: WES Germline Variant Analysis
# Sample: NA12878
# Step 06: Germline Variant Calling
# Tools: GATK HaplotypeCaller and GenotypeGVCFs
# Reference: GRCh37 chromosome 22
# Target: 22:24000000-30200000
# ==========================================================

set -Eeuo pipefail

PROJECT_DIR="$HOME/WES_Project"
cd "$PROJECT_DIR"

echo "=========================================="
echo " STEP 06: GERMLINE VARIANT CALLING"
echo "=========================================="

# Reference genome
REFERENCE="data/ref/chr22.fa"

# Recalibrated BAM
INPUT_BAM="results/align/NA12878.recal.bam"

# Known sites
DBSNP="data/known/dbsnp_chr22.vcf.gz"

# Target region
REGION="22:24000000-30200000"

# Output files
GVCF="results/variants/NA12878.g.vcf.gz"
RAW_VCF="results/variants/NA12878.raw.vcf.gz"

mkdir -p results/variants

# Check input files
for file in "$REFERENCE" "$INPUT_BAM" "$DBSNP"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Input file not found: $file"
        exit 1
    fi
done

# Check GATK installation
if ! command -v gatk >/dev/null 2>&1; then
    echo "ERROR: GATK is not installed or not in PATH."
    exit 1
fi

# Step 1: HaplotypeCaller
echo "[1/2] Running GATK HaplotypeCaller..."

gatk --java-options "-Xmx2g" HaplotypeCaller \
    -R "$REFERENCE" \
    -I "$INPUT_BAM" \
    -L "$REGION" \
    -ERC GVCF \
    -O "$GVCF"

# Step 2: GenotypeGVCFs
echo "[2/2] Running GATK GenotypeGVCFs..."

gatk --java-options "-Xmx2g" GenotypeGVCFs \
    -R "$REFERENCE" \
    -V "$GVCF" \
    -D "$DBSNP" \
    -L "$REGION" \
    -O "$RAW_VCF"

echo "=========================================="
echo " VARIANT CALLING COMPLETED"
echo "=========================================="

echo "GVCF: $GVCF"
echo "Raw VCF: $RAW_VCF"



#!/usr/bin/env bash

# ==========================================================
# Project: WES Germline Variant Analysis
# Sample: NA12878
# Step 07: Variant Separation, Filtering and Normalization
# Tools: GATK and BCFtools
# ==========================================================

set -Eeuo pipefail

PROJECT_DIR="$HOME/WES_Project"
cd "$PROJECT_DIR"

echo "=========================================="
echo " STEP 07: VARIANT FILTERING"
echo "=========================================="

REFERENCE="data/ref/chr22.fa"
RAW_VCF="results/variants/NA12878.raw.vcf.gz"

VARIANT_DIR="results/variants"

SNP_VCF="$VARIANT_DIR/NA12878.snp.vcf.gz"
INDEL_VCF="$VARIANT_DIR/NA12878.indel.vcf.gz"

SNP_FILTERED="$VARIANT_DIR/NA12878.snp.filt.vcf.gz"
INDEL_FILTERED="$VARIANT_DIR/NA12878.indel.filt.vcf.gz"

FILTERED_VCF="$VARIANT_DIR/NA12878.filtered.vcf.gz"
FINAL_VCF="$VARIANT_DIR/NA12878.final.vcf.gz"

mkdir -p "$VARIANT_DIR"

# Check required inputs
for file in "$REFERENCE" "$RAW_VCF"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Input file not found: $file"
        exit 1
    fi
done

# Check required software
for tool in gatk bcftools; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "ERROR: $tool is not installed or not in PATH."
        exit 1
    fi
done

# Step 1: Separate SNPs and INDELs
echo "[1/5] Separating SNPs and INDELs..."

gatk SelectVariants \
    -R "$REFERENCE" \
    -V "$RAW_VCF" \
    --select-type-to-include SNP \
    -O "$SNP_VCF"

gatk SelectVariants \
    -R "$REFERENCE" \
    -V "$RAW_VCF" \
    --select-type-to-include INDEL \
    -O "$INDEL_VCF"

# Step 2: Filter SNPs
echo "[2/5] Filtering SNPs..."

gatk VariantFiltration \
    -R "$REFERENCE" \
    -V "$SNP_VCF" \
    --filter-name "SNP_FILTER" \
    --filter-expression "QD < 2.0 || QUAL < 30.0 || SOR > 3.0 || FS > 60.0 || MQ < 40.0 || MQRankSum < -12.5 || ReadPosRankSum < -8.0" \
    -O "$SNP_FILTERED"

# Step 3: Filter INDELs
echo "[3/5] Filtering INDELs..."

gatk VariantFiltration \
    -R "$REFERENCE" \
    -V "$INDEL_VCF" \
    --filter-name "INDEL_FILTER" \
    --filter-expression "QD < 2.0 || QUAL < 30.0 || FS > 200.0 || SOR > 10.0 || ReadPosRankSum < -20.0" \
    -O "$INDEL_FILTERED"

# Step 4: Merge filtered SNP and INDEL files
echo "[4/5] Merging filtered variants..."

bcftools concat -a -Oz \
    "$SNP_FILTERED" \
    "$INDEL_FILTERED" \
    -o "$FILTERED_VCF"

bcftools index -t "$FILTERED_VCF"

# Step 5: Apply PASS, depth and genotype quality filters
# Normalize variants against the reference genome
echo "[5/5] Creating final normalized VCF..."

bcftools view \
    -f PASS \
    -i 'FORMAT/DP>=10 && FORMAT/GQ>=20' \
    -Ou "$FILTERED_VCF" \
    | bcftools norm \
        -f "$REFERENCE" \
        -m -any \
        -Oz \
        -o "$FINAL_VCF"

bcftools index -t "$FINAL_VCF"

echo "=========================================="
echo " VARIANT FILTERING COMPLETED"
echo "=========================================="

echo "Final VCF: $FINAL_VCF"
echo "Final VCF index: ${FINAL_VCF}.tbi"

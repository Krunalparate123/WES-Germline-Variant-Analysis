
#!/usr/bin/env bash

# ==========================================================
# Project: WES Germline Variant Analysis
# Sample: NA12878
# Step 08: Variant Annotation using ClinVar
# Tool: BCFtools
# Reference: GRCh37 chromosome 22
# ==========================================================

set -Eeuo pipefail

PROJECT_DIR="$HOME/WES_Project"
cd "$PROJECT_DIR"

echo "=========================================="
echo " STEP 08: CLINVAR VARIANT ANNOTATION"
echo "=========================================="

# Input files
FINAL_VCF="results/variants/NA12878.final.vcf.gz"
CLINVAR_DB="data/clinvar/clinvar_chr22.vcf.gz"

# Output files
OUTPUT_VCF="results/annotated/NA12878.clinvar.vcf.gz"
OUTPUT_TSV="results/annotated/NA12878_table.tsv"

mkdir -p results/annotated

# Check input files
for file in "$FINAL_VCF" "$CLINVAR_DB"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Input file not found: $file"
        exit 1
    fi
done

# Check BCFtools installation
if ! command -v bcftools >/dev/null 2>&1; then
    echo "ERROR: BCFtools is not installed or not in PATH."
    exit 1
fi

# Step 1: Annotate variants using ClinVar
echo "[1/3] Annotating variants with ClinVar..."

bcftools annotate \
    -a "$CLINVAR_DB" \
    -c ID,INFO/CLNSIG,INFO/CLNDN,INFO/CLNREVSTAT,INFO/GENEINFO,INFO/MC \
    -Oz \
    -o "$OUTPUT_VCF" \
    "$FINAL_VCF"

# Step 2: Index annotated VCF
echo "[2/3] Indexing annotated VCF..."

bcftools index -t "$OUTPUT_VCF"

# Step 3: Generate annotation summary table
echo "[3/3] Creating annotation TSV table..."

printf "CHROM\tPOS\tREF\tALT\tCLINVAR_ID\tGENE\tCLNSIG\tDISEASE\tREVIEW\tGT\n" \
    > "$OUTPUT_TSV"

bcftools query \
    -f '%CHROM\t%POS\t%REF\t%ALT\t%ID\t%INFO/GENEINFO\t%INFO/CLNSIG\t%INFO/CLNDN\t%INFO/CLNREVSTAT[\t%GT]\n' \
    "$OUTPUT_VCF" >> "$OUTPUT_TSV"

echo "=========================================="
echo " CLINVAR ANNOTATION COMPLETED"
echo "=========================================="

echo "Annotated VCF: $OUTPUT_VCF"
echo "Annotation table: $OUTPUT_TSV"

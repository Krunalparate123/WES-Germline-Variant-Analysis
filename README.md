# 🧬 WES-Germline-Variant-Analysis 🧬

**Whole-exome germline variant calling on NA12878 (chromosome 22, GRCh37) using BWA, GATK4, BCFtools and ClinVar**

![Linux](https://img.shields.io/badge/Linux-Ubuntu%20WSL-orange)
![GATK](https://img.shields.io/badge/GATK-4.x-blue)
![BWA](https://img.shields.io/badge/BWA--MEM-alignment-green)
![BCFtools](https://img.shields.io/badge/BCFtools-VCF%20processing-purple)
![ClinVar](https://img.shields.io/badge/ClinVar-annotation-red)
![NGS](https://img.shields.io/badge/NGS-WES-lightgrey)

---

## 📌 Overview

An end-to-end, educational **germline whole-exome sequencing (WES)** pipeline that follows the logic of the GATK Best Practices workflow. Paired-end reads of the reference sample **NA12878** from a selected region of **chromosome 22 (GRCh37)** are quality-checked, trimmed, aligned, cleaned, recalibrated, used for variant calling, filtered, normalised and annotated with ClinVar. Selected variants are inspected visually in IGV.

The pipeline is executed with Bash commands in a Linux (Ubuntu on WSL) environment. All tools are installed in one conda environment.

> ⚠️ NA12878 is a healthy reference individual. The aim of this project is to **understand and demonstrate the workflow**, not to find a disease. This is **not** a clinical test.

---

## 🎯 Objectives

- Prepare paired-end sequencing reads for a selected genomic region.
- Assess raw read quality and remove low-quality bases and adapters.
- Align reads against the GRCh37 chromosome 22 reference.
- Sort, index, deduplicate and quality-check BAM files.
- Perform Base Quality Score Recalibration (BQSR).
- Call germline SNPs and INDELs with GATK HaplotypeCaller (GVCF mode).
- Apply hard filters, genotype filters and normalisation.
- Annotate variants with ClinVar and interpret clinical significance carefully.
- Visually validate selected variants in IGV.
- Report quality-control metrics and honest limitations.

---

## 🧬 Dataset Information

| Parameter | Description |
|---|---|
| Sample | NA12878 (1000 Genomes, CEU) |
| Analysis type | Germline variant analysis |
| Reference genome | GRCh37 (Ensembl release 87), contig named `22` |
| Region analysed | 22:24,000,000–30,200,000 (about 6.2 Mb) |
| Sequencing layout | Paired-end, 76 bp reads |
| Input format | FASTQ (reconstructed from a regional BAM) |
| Known sites | dbSNP b151 (chr22 region) |
| Annotation database | ClinVar (GRCh37 VCF) |
| Operating system | Ubuntu Linux (WSL) |

---

## ⚙️ Tools and Technologies

| Tool | Application |
|---|---|
| Linux / Bash | Command-line workflow execution |
| Conda (Miniforge) | Tool installation and environment management |
| FastQC / MultiQC | Read quality assessment and reporting |
| fastp | Adapter trimming and read filtering |
| BWA-MEM | Alignment to reference |
| SAMtools | BAM sorting, indexing, statistics, depth |
| GATK4 (Picard tools) | MarkDuplicates, BQSR, HaplotypeCaller, GenotypeGVCFs, filtering |
| BCFtools / Tabix | VCF filtering, normalisation, annotation, statistics |
| dbSNP | Known variant sites for BQSR and rs IDs |
| ClinVar | Clinical variant annotation |
| IGV | Visual inspection of alignments and variants |

---

## 🔬 Pipeline Workflow

```
FASTQ reads (R1 + R2)
 | FastQC               raw read quality check
 | fastp                adapter and low-quality base trimming
 | BWA-MEM              alignment to chr22 reference
 | samtools sort/index  coordinate sorting
 | GATK MarkDuplicates  flag PCR duplicates
 | QC metrics           flagstat, alignment metrics, depth
 | GATK BaseRecalibrator + ApplyBQSR   base quality recalibration
 | GATK HaplotypeCaller (-ERC GVCF)    per-site variant evidence
 | GATK GenotypeGVCFs   raw genotyped VCF
 | GATK SelectVariants  split SNPs and INDELs
 | GATK VariantFiltration   hard filters
 | GATK MergeVcfs, bcftools view/norm   PASS + DP/GQ filter + normalise
 | Variant statistics   CollectVariantCallingMetrics, bcftools stats
 | bcftools annotate    ClinVar fields
 | Table + IGV          final interpretation
```

---

## 🚀 Installation and Execution

### 1. Install tools (conda)

```bash
# Miniforge (only if conda is not installed)
U=https://github.com/conda-forge/miniforge/releases/latest/download
wget $U/Miniforge3-Linux-x86_64.sh
bash Miniforge3-Linux-x86_64.sh

# Create the environment
conda create -n wes -c conda-forge -c bioconda \
    gatk4 bwa samtools bcftools tabix fastqc fastp multiqc
conda activate wes

gatk --version
samtools --version | head -1
bcftools --version | head -1
```

| Parameter | Meaning |
|---|---|
| `-n wes` | Name of the environment |
| `-c conda-forge -c bioconda` | Channels used to download the tools |

### 2. Create the project folders

```bash
mkdir -p /mnt/d/WES_Project && cd /mnt/d/WES_Project
mkdir -p data/raw data/ref data/known data/clinvar scripts logs
mkdir -p results/fastqc results/trimmed results/align results/variants results/annotated
```

### 3. Run the pipeline

Run every command from inside `/mnt/d/WES_Project` with `conda activate wes` active. The commands are listed step by step below and collected in `scripts/`.

---

## 🧪 Pipeline Methodology and Commands

### Step 1: Reference genome (GRCh37, chromosome 22)

```bash
E=https://ftp.ensembl.org/pub/grch37/release-87/fasta/homo_sapiens/dna
wget -O data/ref/chr22.fa.gz $E/Homo_sapiens.GRCh37.dna.chromosome.22.fa.gz
gunzip data/ref/chr22.fa.gz
```

Reads, reference, dbSNP and ClinVar must all use **GRCh37** and the contig name **`22`** (not `chr22`).

### Step 2: Prepare regional FASTQ files from the NA12878 exome BAM

```bash
BASE=ftp://ftp.1000genomes.ebi.ac.uk/vol1/ftp/phase3/data/NA12878/exome_alignment
FILE=NA12878.mapped.ILLUMINA.bwa.CEU.exome.20121211.bam

samtools view -b -h $BASE/$FILE 22:24000000-30200000 -o data/raw/NA12878_chr22.bam
samtools sort -n -o data/raw/NA12878_chr22.nsort.bam data/raw/NA12878_chr22.bam
samtools fastq -F 0x900 -n \
    -1 data/raw/NA12878_chr22_R1.fastq.gz -2 data/raw/NA12878_chr22_R2.fastq.gz \
    -0 /dev/null -s /dev/null data/raw/NA12878_chr22.nsort.bam
```

| Parameter | Meaning |
|---|---|
| `view -b -h` | Output BAM, include header |
| `22:24000000-30200000` | Region to extract (uses the BAM index) |
| `sort -n` | Sort by read name so mates sit together |
| `fastq -F 0x900` | Drop secondary and supplementary alignments |
| `-1` / `-2` | Output R1 / R2 |
| `-0 /dev/null -s /dev/null` | Discard unpaired reads |

### Step 3: Raw read quality control

```bash
fastqc -t 2 data/raw/NA12878_chr22_R1.fastq.gz data/raw/NA12878_chr22_R2.fastq.gz \
    -o results/fastqc
```

Assessed: per-base quality, per-sequence quality, GC content, length distribution, adapter content, duplication levels. Raw reads were 76 bp with quality reduction towards the 3′ end, particularly in read 2.

### Step 4: Trimming and filtering with fastp

```bash
fastp \
    -i data/raw/NA12878_chr22_R1.fastq.gz -I data/raw/NA12878_chr22_R2.fastq.gz \
    -o results/trimmed/NA12878_R1.trim.fq.gz -O results/trimmed/NA12878_R2.trim.fq.gz \
    --detect_adapter_for_pe \
    -q 20 \
    --cut_right --cut_right_window_size 4 --cut_right_mean_quality 20 \
    -l 30 \
    -h results/trimmed/fastp.html -j results/trimmed/fastp.json 2> logs/fastp.log
```

| Parameter | Value |
|---|---|
| Qualified base quality (`-q`) | Q20 |
| Sliding window | 4 bases, mean quality Q20 |
| Minimum read length (`-l`) | 30 bp |
| Paired-end adapter detection | Enabled |

### Step 5: Reference indexing

```bash
bwa index data/ref/chr22.fa
samtools faidx data/ref/chr22.fa
gatk CreateSequenceDictionary -R data/ref/chr22.fa
```

### Step 6: dbSNP known sites (chr22 region)

```bash
D=https://ftp.ncbi.nlm.nih.gov/snp/organisms/human_9606_b151_GRCh37p13/VCF/GATK
bcftools view -r 22:24000000-30200000 $D/00-All.vcf.gz \
    | bcftools annotate -x INFO -Oz -o data/known/dbsnp_chr22.vcf.gz
bcftools index -t data/known/dbsnp_chr22.vcf.gz
```

### Step 7: Alignment with BWA-MEM and sorting

```bash
R1=results/trimmed/NA12878_R1.trim.fq.gz
R2=results/trimmed/NA12878_R2.trim.fq.gz
RG='@RG\tID:NA12878_L1\tSM:NA12878\tPL:ILLUMINA\tLB:exome1\tPU:NA12878_L1'

bwa mem -t 4 -R "$RG" data/ref/chr22.fa $R1 $R2 2> logs/bwa.log \
    | samtools sort -@ 2 -o results/align/NA12878.sorted.bam -
samtools index results/align/NA12878.sorted.bam
```

| Parameter | Meaning |
|---|---|
| `-t 4` | CPU threads |
| `-R "$RG"` | Read group: ID (lane), SM (sample), PL (platform), LB (library), PU (unit) |
| `sort -@ 2` | Extra sorting threads |

### Step 8: Mark duplicates

```bash
gatk --java-options "-Xmx3g" MarkDuplicates \
    -I results/align/NA12878.sorted.bam \
    -O results/align/NA12878.dedup.bam \
    -M results/align/NA12878.dup_metrics.txt \
    --CREATE_INDEX true
```

Duplicates are **marked** (flag 1024), not removed.

### Step 9: Alignment quality control

```bash
samtools flagstat results/align/NA12878.dedup.bam | tee results/align/flagstat.txt
gatk CollectAlignmentSummaryMetrics -R data/ref/chr22.fa \
    -I results/align/NA12878.dedup.bam -O results/align/align_metrics.txt
samtools depth -r 22:24000000-30200000 results/align/NA12878.dedup.bam \
    | awk '{n++; s+=$3; if($3>=10) t++} END{print "bases with reads:",n,
    "mean depth:",s/n, "percent >=10x:", 100*t/n}'
```

### Step 10: Base Quality Score Recalibration (BQSR)

```bash
gatk --java-options "-Xmx3g" BaseRecalibrator \
    -R data/ref/chr22.fa -I results/align/NA12878.dedup.bam \
    --known-sites data/known/dbsnp_chr22.vcf.gz \
    -L 22:24000000-30200000 \
    -O results/align/NA12878.recal.table

gatk --java-options "-Xmx3g" ApplyBQSR \
    -R data/ref/chr22.fa -I results/align/NA12878.dedup.bam \
    --bqsr-recal-file results/align/NA12878.recal.table \
    -L 22:24000000-30200000 \
    -O results/align/NA12878.recal.bam
```

| Parameter | Meaning |
|---|---|
| `--known-sites` | Positions ignored while learning sequencer errors |
| `-L` | Restrict work to the analysed region |
| `--bqsr-recal-file` | Recalibration table applied to the BAM |

### Step 11: Variant calling with HaplotypeCaller (GVCF mode)

```bash
gatk --java-options "-Xmx3g" HaplotypeCaller \
    -R data/ref/chr22.fa -I results/align/NA12878.recal.bam \
    -L 22:24000000-30200000 -ERC GVCF \
    -O results/variants/NA12878.g.vcf.gz
```

`-ERC GVCF` also records "no variant" blocks, so more samples can be added later.

### Step 12: Genotyping with GenotypeGVCFs

```bash
gatk --java-options "-Xmx3g" GenotypeGVCFs \
    -R data/ref/chr22.fa -V results/variants/NA12878.g.vcf.gz \
    -D data/known/dbsnp_chr22.vcf.gz -L 22:24000000-30200000 \
    -O results/variants/NA12878.raw.vcf.gz
```

### Step 13: Separate SNPs and INDELs

```bash
gatk SelectVariants -R data/ref/chr22.fa -V results/variants/NA12878.raw.vcf.gz \
    --select-type-to-include SNP -O results/variants/NA12878.snp.vcf.gz
gatk SelectVariants -R data/ref/chr22.fa -V results/variants/NA12878.raw.vcf.gz \
    --select-type-to-include INDEL -O results/variants/NA12878.indel.vcf.gz
```

### Step 14: Hard filtering (VariantFiltration)

```bash
# SNPs
gatk VariantFiltration -R data/ref/chr22.fa -V results/variants/NA12878.snp.vcf.gz \
    --filter-name "QD2"       --filter-expression "QD < 2.0" \
    --filter-name "QUAL30"    --filter-expression "QUAL < 30.0" \
    --filter-name "SOR3"      --filter-expression "SOR > 3.0" \
    --filter-name "FS60"      --filter-expression "FS > 60.0" \
    --filter-name "MQ40"      --filter-expression "MQ < 40.0" \
    --filter-name "MQRS-12.5" --filter-expression "MQRankSum < -12.5" \
    --filter-name "RPRS-8"    --filter-expression "ReadPosRankSum < -8.0" \
    -O results/variants/NA12878.snp.filt.vcf.gz

# INDELs
gatk VariantFiltration -R data/ref/chr22.fa -V results/variants/NA12878.indel.vcf.gz \
    --filter-name "QD2"     --filter-expression "QD < 2.0" \
    --filter-name "QUAL30"  --filter-expression "QUAL < 30.0" \
    --filter-name "FS200"   --filter-expression "FS > 200.0" \
    --filter-name "SOR10"   --filter-expression "SOR > 10.0" \
    --filter-name "RPRS-20" --filter-expression "ReadPosRankSum < -20.0" \
    -O results/variants/NA12878.indel.filt.vcf.gz
```

| Annotation | Meaning |
|---|---|
| QD | Quality divided by depth |
| QUAL | Variant confidence |
| SOR / FS | Strand bias |
| MQ | Mapping quality of reads |
| MQRankSum / ReadPosRankSum | ALT reads map worse, or sit only at read ends |

Single-sample data is too small for VQSR, so GATK-recommended hard filters were used.

### Step 15: Merge, keep PASS, genotype filter, normalise

```bash
gatk MergeVcfs -I results/variants/NA12878.snp.filt.vcf.gz \
    -I results/variants/NA12878.indel.filt.vcf.gz \
    -O results/variants/NA12878.filtered.vcf.gz

bcftools view -f PASS -i 'FORMAT/DP>=10 && FORMAT/GQ>=20' -Ou \
    results/variants/NA12878.filtered.vcf.gz \
    | bcftools norm -f data/ref/chr22.fa -m -any -Oz \
    -o results/variants/NA12878.final.vcf.gz
bcftools index -t results/variants/NA12878.final.vcf.gz
```

| Parameter | Meaning |
|---|---|
| `-f PASS` | Keep variants that passed all filters |
| `-i 'FORMAT/DP>=10 && FORMAT/GQ>=20'` | Keep genotypes with at least 10 reads and GQ of at least 20 |
| `norm -f ref -m -any` | Left-align indels, split multi-allelic sites |

### Step 16: Variant statistics

```bash
gatk CollectVariantCallingMetrics -I results/variants/NA12878.final.vcf.gz \
    --DBSNP data/known/dbsnp_chr22.vcf.gz -SD data/ref/chr22.dict \
    -O results/variants/NA12878.final
bcftools stats results/variants/NA12878.final.vcf.gz > results/variants/stats.txt
```

### Step 17: ClinVar annotation

```bash
bcftools view -r 22:24000000-30200000 -Oz -o data/clinvar/clinvar_chr22.vcf.gz \
    https://ftp.ncbi.nlm.nih.gov/pub/clinvar/vcf_GRCh37/clinvar.vcf.gz
bcftools index -t data/clinvar/clinvar_chr22.vcf.gz
date      # note the ClinVar download date

bcftools annotate -a data/clinvar/clinvar_chr22.vcf.gz \
    -c ID,INFO/CLNSIG,INFO/CLNDN,INFO/CLNREVSTAT,INFO/GENEINFO,INFO/MC \
    -Oz -o results/annotated/NA12878.clinvar.vcf.gz \
    results/variants/NA12878.final.vcf.gz
bcftools index -t results/annotated/NA12878.clinvar.vcf.gz
```

| Field | Meaning |
|---|---|
| CLNSIG | Clinical significance |
| CLNDN | Associated disease |
| CLNREVSTAT | Review status (star level) |
| GENEINFO | Gene |

### Step 18: Readable annotation table

```bash
printf "CHROM\tPOS\tREF\tALT\tCLINVAR_ID\tGENE\tCLNSIG\tDISEASE\tREVIEW\tGT\n" \
    > results/annotated/NA12878_table.tsv
Q='%CHROM\t%POS\t%REF\t%ALT\t%ID\t%INFO/GENEINFO'
Q="$Q"'\t%INFO/CLNSIG\t%INFO/CLNDN\t%INFO/CLNREVSTAT\t[%GT]\n'
bcftools query -f "$Q" results/annotated/NA12878.clinvar.vcf.gz \
    >> results/annotated/NA12878_table.tsv
```

### Step 19: Visual validation in IGV

1. Genomes → Load Genome from File → `data/ref/chr22.fa`
2. File → Load from File → `results/align/NA12878.recal.bam`
3. File → Load from File → `results/annotated/NA12878.clinvar.vcf.gz`
4. Type a variant position (for example `22:29091840`) in the locus box.

A heterozygous variant shows the alternate base in about half of the reads, and a homozygous variant in nearly all reads.

---

## 📊 Results

### Quality control and trimming

| Metric | Result |
|---|---|
| Reads before filtering | 543,568 |
| Reads after filtering | 461,808 |
| After-filter Q20 | 97.86% |
| After-filter Q30 | 88.32% |
| Retained read pairs | 230,904 |
| Mean R1 / R2 length | 71 bp / 69 bp |

### Alignment and duplicates

| Metric | Result |
|---|---|
| Read pairs examined | 230,715 |
| Duplicate read pairs | 16,720 |
| Estimated duplication | 7.26% |
| BWA mapping rate | about 99.96% |
| Properly paired reads | about 99.66% |
| Mean read length | about 70.81 bp |
| Mean depth over covered positions | 5.62× |

The mapping rate refers to alignment against a chromosome 22-only reference and is not a genome-wide mapping rate.

### Variants

| Stage | SNPs | INDELs | Total |
|---|---|---|---|
| Raw genotyped VCF | 3,162 | 351 | 3,514 records |
| After hard filters (PASS) | 3,019 | 349 | 3,368 |
| Final (PASS + DP ≥ 10 + GQ ≥ 20 + normalised) | 229 | 23 | 253 records |

The separated raw SNP + INDEL count (3,513) differs by one record from the raw VCF count (3,514), and the final SNP + INDEL counts (252) differ by one from the 253 records. These differences are reported as caveats and not assumed away.

### Additional metrics (add from your own output files)

| Metric | Result |
|---|---|
| Ti/Tv ratio | _add from `stats.txt`_ |
| Het/hom ratio | _add from CollectVariantCallingMetrics_ |
| dbSNP overlap (PCT_DBSNP) | _add from CollectVariantCallingMetrics_ |
| ClinVar download date | _add output of `date`_ |
| Variants with ClinVar classification | _add count_ |

### ClinVar interpretation

Some final variants carried a ClinVar identifier but no clinical significance, and others were classified (for example Benign). A missing classification does not mean a variant is benign or pathogenic. Classifications must be read together with review status and supporting evidence (gnomAD frequency, protein effect, gene–disease mechanism).

---

## 🖼️ IGV Visual Validation

### Homozygous variant
![Homozygous variant](docs/images/01_homozygous_C_G.png.png)

### Heterozygous variant
![Heterozygous variant](docs/images/02_heterozygous_G_A.png.png)

### BAM coverage and read alignment
![BAM coverage](docs/images/03_BAM_coverage_reads.png.png)

---

## 📂 Repository Structure

```
WES-Germline-Variant-Analysis/
│
├── README.md
├── .gitignore
│
├── scripts/                 # pipeline commands / shell scripts
│
├── docs/
│   ├── workflow_diagram.md
│   ├── project_documentation.md
│   ├── results_summary.md
│   ├── images/              # IGV screenshots, workflow diagram
│   └── results_summary/
│
└── results/                 # selected reports and small tables only
```

Large files (FASTQ, BAM, GVCF, reference, ClinVar and dbSNP downloads) are excluded using `.gitignore`.

---

## 🔍 Key Learning Outcomes

- Understanding the germline WES workflow end to end.
- Handling FASTQ, BAM, GVCF and VCF files.
- Quality control and trimming of sequencing reads.
- Alignment, BAM processing, duplicate marking and BQSR.
- GATK HaplotypeCaller (GVCF mode) and GenotypeGVCFs.
- SNP and INDEL hard filtering and variant normalisation.
- Working with ClinVar and dbSNP resources.
- Reading variants in IGV and judging read-level evidence.

---

## ⚠️ Limitations

- Only a 6.2 Mb region of chromosome 22 was analysed, using a chromosome-specific reference instead of the full genome.
- FASTQ files were reconstructed from a regional BAM, so some read pairs may have mates outside the interval.
- Mean depth over covered positions was about 5.62×, which is low. The DP ≥ 10 genotype filter likely explains the large drop from 3,368 PASS records to 253 final records.
- No capture-target (BED) file was used, so on-target metrics could not be calculated.
- Only dbSNP was used as known sites for BQSR (no known-indels file).
- Hard-filter thresholds are standard GATK starting points and were not tuned.
- INDEL ReadPosRankSum was unavailable for some records, so that filter could not be evaluated for them.
- ClinVar changes over time, and some variants had no classification.
- The workflow has not been clinically validated. Results must not be used for diagnosis or clinical decisions.

---

## 🔮 Future Enhancements

- Convert the pipeline to **Nextflow** (one process per step) for reproducibility.
- Compare calls with the **GIAB NA12878 (HG001) truth set** to report precision and recall.
- Add a known-indels resource for BQSR and a capture BED file for on-target metrics.
- Use higher-coverage data or a full exome.
- Add functional annotation with Ensembl VEP or GATK Funcotator, and gnomAD frequencies.
- Provide Conda or Docker environments with pinned versions.

---

## 📚 References and Resources

GATK documentation · BWA · SAMtools · BCFtools · FastQC · fastp · MultiQC · ClinVar · dbSNP · IGV · 1000 Genomes Project · Genome in a Bottle (GIAB)

---

## 👨‍🔬 Author

**Krunal Parate**
B.Tech Biomedical Engineering (Honors in Bioinformatics)
Bioinformatics | Genomics | NGS Data Analysis

GitHub: [Krunalparate123](https://github.com/Krunalparate123)

---

## 🤝 Contributions

Suggestions and improvements are welcome. Feel free to open an issue or submit a pull request.

## 📜 License

A repository license has not yet been specified.

## ⭐ Support

If you find this repository useful, consider giving it a star.

**Keywords:** WES, whole exome sequencing, germline variant calling, NA12878, GATK, HaplotypeCaller, BWA-MEM, SAMtools, BCFtools, ClinVar, dbSNP, IGV, SNP, INDEL, NGS, bioinformatics.

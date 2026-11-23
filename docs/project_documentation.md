# Detailed Project Documentation
# WES Germline Variant Analysis Pipeline

## 1. Introduction

Whole-Exome Sequencing (WES) is a sequencing approach that focuses on the protein-coding regions of the human genome.

This project demonstrates an educational germline variant analysis workflow using the NA12878 reference sample. The analysis was performed on a selected region of chromosome 22 using the GRCh37 reference genome.

The workflow includes sequencing quality control, read trimming, reference alignment, BAM processing, base quality score recalibration, variant calling, variant filtering, normalisation, and ClinVar annotation.

## 2. Project Information

| Parameter | Description |
|---|---|
| Project | WES Germline Variant Analysis |
| Sample | NA12878 |
| Analysis type | Germline variant analysis |
| Reference genome | GRCh37 |
| Chromosome | 22 |
| Analysed region | 22:24,000,000–30,200,000 |
| Input data | Regional BAM-derived paired-end FASTQ |
| Operating system | Ubuntu Linux (WSL) |

## 3. Software and Tools

| Tool | Purpose |
|---|---|
| FastQC | Raw and trimmed read quality assessment |
| fastp | Quality trimming and filtering |
| BWA-MEM | Sequence alignment |
| SAMtools | BAM sorting, indexing and statistics |
| GATK | Duplicate marking, BQSR and variant calling |
| BCFtools | Variant filtering, normalisation and statistics |
| ClinVar | Clinical variant annotation resource |
| dbSNP | Known variant database |
| IGV | Visual inspection of alignments and variants |

## 4. Reference Genome Preparation

A chromosome 22 reference sequence from the GRCh37 assembly was used.

The reference FASTA file was:

`data/ref/chr22.fa`

The reference was prepared for downstream analysis by generating:

- BWA index files
- SAMtools FASTA index (`.fai`)
- GATK sequence dictionary (`.dict`)

The chromosome name used in the reference was `22`.

## 5. Data Preparation

The project used NA12878 regional chromosome 22 sequencing data.

The regional BAM file was converted into paired-end FASTQ files:

- `data/raw/NA12878_R1.fastq.gz`
- `data/raw/NA12878_R2.fastq.gz`

These files were used as inputs for quality control and read trimming.

The paired FASTQ reconstruction excluded reads whose mates were outside the selected regional BAM data.

## 6. Quality Control Using FastQC

### Objective

To evaluate the quality of raw sequencing reads before trimming.

### Tool

FastQC

### Input

- NA12878_R1.fastq.gz
- NA12878_R2.fastq.gz

### Output

- `results/fastqc/NA12878_R1_fastqc.html`
- `results/fastqc/NA12878_R2_fastqc.html`

### Parameters inspected

- Per-base sequence quality
- Per-sequence quality scores
- GC content
- Sequence length distribution
- Adapter content
- Sequence duplication levels

### Observation

The raw reads were 76 bp long. The quality profile showed a reduction in quality towards the 3′ end, particularly in read 2.

The FastQC reports were reviewed to identify the need for read trimming.

## 7. Read Trimming Using fastp

### Objective

To remove low-quality bases and filter reads before alignment.

### Tool

fastp

### Command

```bash
fastp \
-i data/raw/NA12878_R1.fastq.gz \
-I data/raw/NA12878_R2.fastq.gz \
-o data/trimmed/NA12878_R1_trimmed.fastq.gz \
-O data/trimmed/NA12878_R2_trimmed.fastq.gz \
--qualified_quality_phred 20 \
--cut_front \
--cut_tail \
--cut_window_size 4 \
--cut_mean_quality 20 \
--length_required 30 \
--detect_adapter_for_pe \
--thread 2 \
--html results/fastp/NA12878_fastp.html \
--json results/fastp/NA12878_fastp.json
```

### Output

- Trimmed R1 FASTQ
- Trimmed R2 FASTQ
- fastp HTML report
- fastp JSON report

### Observations

| Metric | Result |
|---|---:|
| Reads before filtering | 543,568 |
| Reads after filtering | 461,808 |
| After-filter Q20 | 97.86% |
| After-filter Q30 | 88.32% |
| Retained read pairs | 230,904 |
| Mean R1 read length | 71 bp |
| Mean R2 read length | 69 bp |

The trimmed reads were used for downstream alignment.

## 8. Read Alignment Using BWA-MEM

### Objective

To align the trimmed sequencing reads against the chromosome 22 reference genome.

### Tool

BWA-MEM

### Input

- Trimmed R1 FASTQ
- Trimmed R2 FASTQ
- GRCh37 chromosome 22 reference

### Command

```bash
RG='@RG\tID:NA12878_L1\tSM:NA12878\tPL:ILLUMINA\tLB:exome1\tPU:NA12878_L1'

set -o pipefail

bwa mem -t 2 -R "$RG" \
data/ref/chr22.fa \
data/trimmed/NA12878_R1_trimmed.fastq.gz \
data/trimmed/NA12878_R2_trimmed.fastq.gz \
2> logs/bwa.log \
| samtools sort -@ 2 \
-o results/align/NA12878.sorted.bam -

samtools index results/align/NA12878.sorted.bam
```

### Output

- `NA12878.sorted.bam`
- `NA12878.sorted.bam.bai`

### Observation

The alignment reported approximately 99.96% mapping.

This percentage applies to alignment against the chromosome 22-only reference and should not be interpreted as a genome-wide mapping rate.

## 9. Duplicate Marking

### Objective

To identify duplicate sequencing reads that may have originated from the same original DNA fragment.

### Tool

GATK MarkDuplicates

### Output

- `NA12878.dedup.bam`
- `NA12878.dedup.bai`
- `NA12878.dup_metrics.txt`

### Observations

| Metric | Result |
|---|---:|
| Read pairs examined | 230,715 |
| Duplicate read pairs | 16,720 |
| Estimated duplication percentage | 7.26% |

Duplicates were marked rather than physically removed.

## 10. Alignment Quality Assessment

### Tools

- SAMtools
- GATK CollectAlignmentSummaryMetrics

### Objective

To assess alignment quality, mapped reads, properly paired reads, and sequencing depth.

### Output files

- `results/align/flagstat.txt`
- `results/align/dedup_flagstat.txt`
- `results/align/align_metrics.txt`
- `results/align/depth.txt`

### Observations

| Metric | Result |
|---|---:|
| Mapped reads | Approximately 99.96% |
| Properly paired | Approximately 99.66% |
| Mean read length | Approximately 70.81 bp |
| Mean depth over covered positions | 5.62× |

The depth value is calculated over covered positions using the default SAMtools depth behaviour. It is not the mean across the entire target interval including zero-coverage bases.

## 11. Base Quality Score Recalibration (BQSR)

### Objective

To model systematic errors in base quality scores using known variant sites.

### Tool

GATK

### Known-sites resource

A chromosome 22 dbSNP dataset compatible with the GRCh37 reference was used.

### Main steps

1. BaseRecalibrator generated a recalibration table.
2. ApplyBQSR applied the recalibration model to the BAM file.

### Output

- `NA12878.recal.table`
- `NA12878.recal.bam`
- `NA12878.recal.bam.bai`

The recalibrated BAM was used for variant calling.

## 12. Germline Variant Calling

### Objective

To identify candidate genetic variants from the recalibrated alignment data.

cd ~/WES_Project
nano docs/project_documentation.md### Tool

GATK HaplotypeCaller

### Command

```bash
gatk --java-options "-Xmx2g" HaplotypeCaller \
-R data/ref/chr22.fa \
-I results/align/NA12878.recal.bam \
-L 22:24000000-30200000 \
-ERC GVCF \
-O results/variants/NA12878.g.vcf.gz
```

### Genotyping

The resulting GVCF was processed using GATK GenotypeGVCFs.

```bash
gatk --java-options "-Xmx2g" GenotypeGVCFs \
-R data/ref/chr22.fa \
-V results/variants/NA12878.g.vcf.gz \
-D data/known/dbsnp_chr22.vcf.gz \
-L 22:24000000-30200000 \
-O results/variants/NA12878.raw.vcf.gz
```

### Output

- `NA12878.g.vcf.gz`
- `NA12878.raw.vcf.gz`

### Observation

The raw genotyped VCF contained 3,514 variant records.

## 13. SNP and INDEL Separation

The raw variant VCF was separated into SNP and INDEL files using GATK SelectVariants.

### Observed results

| Variant category | Count |
|---|---:|
| SNPs | 3,162 |
| INDELs | 351 |
| Total separated records | 3,513 |

The separated count differs by one from the raw VCF record count, indicating that one record was not included in these two categories.

## 14. Variant Quality Filtering

### Objective

To identify variants meeting the selected quality thresholds.

### Tool

GATK VariantFiltration

Separate filtering criteria were used for SNPs and INDELs.

### SNP filtering criteria

- QD < 2.0
- QUAL < 30.0
- SOR > 3.0
- FS > 60.0
- MQ < 40.0
- MQRankSum < -12.5
- ReadPosRankSum < -8.0

### INDEL filtering criteria

- QD < 2.0
- QUAL < 30.0
- FS > 200.0
- SOR > 10.0
- ReadPosRankSum < -20.0

### Results

| Category | PASS records |
|---|---:|
| SNPs | 3,019 |
| INDELs | 349 |
| Total | 3,368 |

The INDEL ReadPosRankSum annotation was unavailable for some records, so that particular filter could not be evaluated for those records.

## 15. Variant Merging and Normalisation

### Tools

- GATK MergeVcfs
- BCFtools

Filtered SNP and INDEL VCF files were merged.

BCFtools was then used to retain PASS variants, apply genotype depth and genotype quality thresholds, and normalise variant representation against the reference genome.

### Final filtering conditions

- FILTER = PASS
- FORMAT/DP >= 10
- FORMAT/GQ >= 20

### Final output

`results/variants/NA12878.final.vcf.gz`

### Observation

The final normalised VCF contained 253 records.

## 16. Variant Statistics

Variant statistics were collected using GATK CollectVariantCallingMetrics and BCFtools stats.

### BCFtools observations

| Metric | Result |
|---|---:|
| Total records | 253 |
| SNPs | 229 |
| INDELs | 23 |
| MNPs | 0 |
| Other variants | 0 |
| Multiallelic sites | 0 |

The GATK summary and BCFtools type counts are not identical. This should be considered when comparing metrics because tools can classify and count complex records differently.

## 17. Variant Annotation Using ClinVar

### Objective

To compare final candidate variants with known entries in ClinVar and retrieve available annotation information.

### Resource

ClinVar GRCh37 VCF

### Annotation fields

- Variant ID
- CLNSIG: clinical significance
- CLNDN: associated disease name
- CLNREVSTAT: review status
- GENEINFO: gene information
- MC: molecular consequence

### Output

- `results/annotated/NA12878.clinvar.vcf.gz`
- `results/annotated/NA12878_table.tsv`

ClinVar annotations are evidence-based database assertions. They should be interpreted alongside review status, evidence, and clinical context.

## 18. Visual Inspection Using IGV

### Tool

Integrative Genomics Viewer (IGV)

Selected variant positions and read alignments were visually inspected.

The project contains screenshots showing:

- A homozygous C>G example
- A heterozygous G>A example
- BAM read coverage

IGV was used to inspect read-level evidence and visualise the relationship between sequencing reads and candidate variants.

## 19. Final Project Results

The analysis produced a final set of 253 filtered and normalised VCF records from the selected chromosome 22 region.

The workflow covered read QC, trimming, alignment, BAM processing, BQSR, variant calling, filtering, normalisation, database annotation, and visual review.

## 20. Limitations

This project is an educational regional analysis, not a clinical-grade WES analysis.

Important limitations include:

1. Only a selected 6.2 Mb region of chromosome 22 was analysed.
2. A chromosome-specific GRCh37 reference was used instead of the complete human reference.
3. FASTQ reads were reconstructed from a regional BAM, so some read mates outside the interval were unavailable.
4. Mean depth over covered positions was approximately 5.62×, which is low for reliable clinical interpretation.
5. Variant calling and annotation results should not be used for medical diagnosis.

## 21. Conclusion

This project provided practical experience with the major stages of germline variant analysis using commonly used bioinformatics tools.

It strengthened understanding of sequencing quality control, read alignment, BAM processing, base quality recalibration, variant calling, filtering, normalisation, variant annotation, and visual inspection.

The project serves as an educational foundation for learning larger-scale WES and clinical genomics workflows.

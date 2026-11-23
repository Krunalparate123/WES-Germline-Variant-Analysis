# WES Germline Variant Analysis Pipeline

<p align="center">
  <img src="https://img.shields.io/badge/Domain-Bioinformatics-blue" />
  <img src="https://img.shields.io/badge/Analysis-Germline%20Variant%20Calling-green" />
  <img src="https://img.shields.io/badge/Reference-GRCh37-orange" />
  <img src="https://img.shields.io/badge/Platform-Linux-lightgrey" />
</p>

## 1. Project Overview

This project demonstrates an educational Whole-Exome Sequencing (WES) germline variant analysis workflow using the NA12878 reference sample.

The analysis focuses on a selected region of human chromosome 22 using the GRCh37 reference genome.

The main objective was to understand and implement the major stages of genomic data processing, including sequencing quality control, read trimming, reference alignment, BAM processing, base quality score recalibration, germline variant calling, variant filtering, normalisation, and ClinVar annotation.

The workflow was performed using commonly used bioinformatics tools in a Linux Ubuntu environment.

## 2. Project Objectives

- Perform quality assessment of raw sequencing reads.
- Remove low-quality bases and adapter contamination.
- Align paired-end sequencing reads against a reference genome.
- Process and assess BAM alignment files.
- Identify duplicate reads and perform base quality score recalibration.
- Identify germline SNPs and INDELs.
- Apply variant quality filtering and normalisation.
- Annotate candidate variants using ClinVar.
- Visually inspect selected variants using Integrative Genomics Viewer (IGV).

## 3. Dataset Information

| Parameter | Details |
|---|---|
| Sample | NA12878 |
| Analysis type | Germline variant analysis |
| Reference genome | GRCh37 |
| Chromosome | 22 |
| Analysed region | 22:24,000,000–30,200,000 |
| Region size | Approximately 6.2 Mb |
| Sequencing data | Paired-end reads |
| Input data | Regional BAM-derived FASTQ files |
| Operating system | Ubuntu Linux (WSL) |

## 4. WES Analysis Workflow

The project followed these major analysis stages:

1. Raw sequencing data preparation
2. Quality control using FastQC
3. Read trimming using fastp
4. Read alignment using BWA-MEM
5. BAM sorting and indexing using SAMtools
6. Duplicate marking using GATK MarkDuplicates
7. Alignment quality assessment
8. Base Quality Score Recalibration (BQSR)
9. Germline variant calling using GATK HaplotypeCaller
10. Genotyping using GATK GenotypeGVCFs
11. SNP and INDEL separation and filtering
12. Variant normalisation using BCFtools
13. Variant annotation using ClinVar
14. Visual inspection using IGV

## 5. Workflow Diagram

The following diagram illustrates the major stages of the germline variant analysis workflow.

```mermaid
flowchart TD
    A["Input Data<br/>NA12878 Paired-End FASTQ"] --> B["Quality Control<br/>FastQC"]
    B --> C["Read Trimming<br/>fastp"]
    C --> D["Read Alignment<br/>BWA-MEM"]
    D --> E["BAM Sorting and Indexing<br/>SAMtools"]
    E --> F["Duplicate Marking<br/>GATK MarkDuplicates"]
    F --> G["Alignment Quality Assessment<br/>SAMtools and GATK"]
    G --> H["Base Quality Score Recalibration<br/>GATK BaseRecalibrator"]
    H --> I["Apply Recalibration<br/>GATK ApplyBQSR"]
    I --> J["Variant Calling<br/>GATK HaplotypeCaller"]
    J --> K["Genotyping<br/>GATK GenotypeGVCFs"]
    K --> L["SNP and INDEL Separation<br/>GATK SelectVariants"]
    L --> M["Variant Quality Filtering<br/>GATK VariantFiltration"]
    M --> N["Variant Merging and Normalisation<br/>GATK and BCFtools"]
    N --> O["Variant Annotation<br/>ClinVar"]
    O --> P["Visual Review<br/>IGV"]
    P --> Q["Final Outputs<br/>Annotated VCF and TSV"]
```

## 6. Tools and Technologies

| Tool | Application |
|---|---|
| Linux / Ubuntu | Command-line environment |
| FastQC | Sequencing quality assessment |
| fastp | Read trimming and filtering |
| BWA-MEM | Sequence alignment |
| SAMtools | BAM sorting, indexing and alignment statistics |
| GATK | Duplicate marking, BQSR and variant calling |
| BCFtools | Variant filtering, normalisation and statistics |
| ClinVar | Clinical variant annotation resource |
| dbSNP | Known variant database |
| IGV | Visual inspection of alignments and variants |
| Bash | Command-line workflow execution |

## 7. Quality Control and Read Trimming

### FastQC

FastQC was used to evaluate raw sequencing reads based on:

- Per-base sequence quality
- Per-sequence quality scores
- GC content
- Sequence length distribution
- Adapter content
- Sequence duplication levels

The raw reads were 76 bp long. Quality reduction towards the 3′ end was observed, particularly in read 2.

### fastp

fastp was used to trim low-quality bases and filter sequencing reads before alignment.

**Trimming parameters included:**

- Qualified quality threshold: Q20
- Sliding window size: 4
- Mean window quality: Q20
- Minimum read length: 30 bp
- Paired-end adapter detection enabled

### Trimming Results

| Metric | Result |
|---|---:|
| Reads before filtering | 543,568 |
| Reads after filtering | 461,808 |
| After-filter Q20 | 97.86% |
| After-filter Q30 | 88.32% |
| Retained read pairs | 230,904 |
| Mean R1 length | 71 bp |
| Mean R2 length | 69 bp |

The trimmed reads were used for downstream alignment.

## 8. Read Alignment and BAM Processing

### BWA-MEM

BWA-MEM was used to align trimmed paired-end reads against the GRCh37 chromosome 22 reference sequence.

### SAMtools

SAMtools was used for:

- BAM sorting
- BAM indexing
- Alignment statistics
- Read depth assessment

### GATK MarkDuplicates

GATK MarkDuplicates was used to identify duplicate sequencing reads.

### Duplicate Marking Results

| Metric | Result |
|---|---:|
| Read pairs examined | 230,715 |
| Duplicate read pairs | 16,720 |
| Estimated duplication percentage | 7.26% |

Duplicates were marked rather than physically removed.

### Alignment Quality Results

| Metric | Result |
|---|---:|
| BWA mapping rate | Approximately 99.96% |
| Properly paired reads | Approximately 99.66% |
| Mean read length | Approximately 70.81 bp |
| Mean depth over covered positions | 5.62× |

The mapping percentage applies to alignment against the chromosome 22-only reference and should not be interpreted as a genome-wide mapping rate.

## 9. Base Quality Score Recalibration (BQSR)

GATK BaseRecalibrator and ApplyBQSR were used to model and apply base quality score recalibration.

A compatible chromosome 22 dbSNP known-sites resource was used during recalibration.

The recalibrated BAM file was used as input for downstream variant calling.

## 10. Germline Variant Calling

### GATK HaplotypeCaller

GATK HaplotypeCaller was used in GVCF mode to identify candidate variants.

### GATK GenotypeGVCFs

GenotypeGVCFs was used to generate genotyped variant calls from the GVCF.

### Raw Variant Results

The raw genotyped VCF contained:

**3,514 variant records.**

## 11. SNP and INDEL Separation

GATK SelectVariants was used to separate SNPs and INDELs.

| Variant Category | Count |
|---|---:|
| SNPs | 3,162 |
| INDELs | 351 |
| Total separated records | 3,513 |

The separated count differs by one record from the raw VCF count.

## 12. Variant Quality Filtering

GATK VariantFiltration was used to apply quality-based filtering criteria separately to SNPs and INDELs.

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

### Filtering Results

| Variant Category | PASS Records |
|---|---:|
| SNPs | 3,019 |
| INDELs | 349 |
| Total | 3,368 |

The INDEL ReadPosRankSum annotation was unavailable for some records, so that particular filter could not be evaluated for those records.

## 13. Variant Normalisation

GATK MergeVcfs was used to combine filtered SNP and INDEL files.

BCFtools was then used to:

- Retain PASS variants
- Apply genotype depth threshold (DP >= 10)
- Apply genotype quality threshold (GQ >= 20)
- Normalise variant representation against the reference genome

**Final output:** `NA12878.final.vcf.gz`

The final normalised VCF contained 253 records.

## 14. Variant Statistics

Variant statistics were collected using GATK CollectVariantCallingMetrics and BCFtools stats.

### BCFtools Results

| Metric | Result |
|---|---:|
| Total VCF records | 253 |
| SNPs | 229 |
| INDELs | 23 |
| MNPs | 0 |
| Other variants | 0 |
| Multiallelic sites | 0 |

The SNP and INDEL counts do not sum to the total record count. This difference is retained as a reporting caveat rather than assuming that all records belong to one of these two categories.

## 15. Variant Annotation Using ClinVar

ClinVar was used as a reference resource to retrieve available annotations for the final candidate variant set.

The annotation table contains fields such as:

- Chromosome
- Position
- Reference allele
- Alternate allele
- ClinVar identifier
- Gene information
- Clinical significance
- Associated disease information
- Review status
- Genotype

Some variants had identifiers but no clinical significance annotation. Other variants had available classifications, including Benign.

A missing ClinVar classification does not mean that a variant is benign or pathogenic. Clinical classifications should be interpreted with supporting evidence and review status.

## 16. IGV Visual Validation

Selected variants and sequencing alignments were visually inspected using Integrative Genomics Viewer (IGV).

### Homozygous Variant Example

![Homozygous variant](docs/images/01_homozygous_C_G.png.png)

### Heterozygous Variant Example

![Heterozygous variant](docs/images/02_heterozygous_G_A.png.png)

### BAM Coverage and Read Alignment

![BAM coverage](docs/images/03_BAM_coverage_reads.png.png)

These screenshots demonstrate visual inspection of selected variant positions, genotype examples, and read-level coverage.

## 17. Repository Structure

```text
WES-Germline-Variant-Analysis/
│
├── README.md
├── .gitignore
│
├── scripts/
│
├── docs/
│   ├── workflow_diagram.md
│   ├── project_documentation.md
│   ├── results_summary.md
│   ├── images/
│   └── results_summary/
│
└── results/
    └── Selected reports and analysis summaries
```

## 18. Key Learning Outcomes

- Understanding the WES germline analysis workflow.
- Handling FASTQ, BAM, GVCF and VCF files.
- Performing sequencing quality control and read trimming.
- Understanding sequence alignment and BAM processing.
- Applying duplicate marking and base quality score recalibration.
- Performing germline variant calling.
- Applying SNP and INDEL filtering.
- Normalising genetic variants.
- Working with ClinVar and dbSNP resources.
- Inspecting sequencing reads and variants using IGV.

## 19. Project Limitations

This is an educational, region-restricted analysis and not a complete clinical WES workflow.

- Only a selected 6.2 Mb region of chromosome 22 was analysed.
- A chromosome-specific GRCh37 reference was used instead of the complete human reference genome.
- FASTQ files were reconstructed from a regional BAM dataset, so some read pairs may have had mates outside the selected interval.
- Mean depth over covered positions was approximately 5.62×, which is limited for reliable clinical interpretation.
- Some ClinVar annotations were unavailable.
- The workflow has not been clinically validated.

The results should not be used for medical diagnosis or clinical decision-making.

## 20. Detailed Documentation

For further information, refer to:

- [Complete Project Documentation](docs/project_documentation.md)
- [Workflow Diagram and Description](docs/workflow_diagram.md)
- [Results Summary](docs/results_summary.md)

## 21. References

- [GATK Documentation](https://gatk.broadinstitute.org/)
- [SAMtools Documentation](https://www.htslib.org/)
- [BCFtools Documentation](https://samtools.github.io/bcftools/)
- [BWA](https://github.com/lh3/bwa)
- [FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/)
- [fastp](https://github.com/OpenGene/fastp)
- [ClinVar](https://www.ncbi.nlm.nih.gov/clinvar/)
- [dbSNP](https://www.ncbi.nlm.nih.gov/snp/)
- [IGV](https://igv.org/)

## Author

Bioinformatics project focused on germline variant analysis and genomic data processing.

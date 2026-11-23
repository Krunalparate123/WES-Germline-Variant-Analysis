# WES Germline Variant Analysis Workflow

## Project Workflow

The following diagram represents the complete workflow used for the educational NA12878 chromosome 22 germline variant analysis.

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

    M --> N["Merge and Normalisation<br/>GATK MergeVcfs and BCFtools"]

    N --> O["Variant Annotation<br/>ClinVar and dbSNP"]

    O --> P["Variant Review<br/>IGV"]

    P --> Q["Final Outputs<br/>Annotated VCF and TSV"]
```

## Workflow Description

| Stage | Tool | Purpose |
|---|---|---|
| Quality Control | FastQC | Evaluate raw read quality |
| Trimming | fastp | Remove low-quality bases and adapters |
| Alignment | BWA-MEM | Align reads against the reference genome |
| BAM Processing | SAMtools | Sort and index alignment files |
| Duplicate Marking | GATK | Identify duplicate reads |
| Recalibration | GATK | Recalibrate base quality scores |
| Variant Calling | HaplotypeCaller | Identify candidate genetic variants |
| Genotyping | GenotypeGVCFs | Generate genotyped variant calls |
| Filtering | GATK | Filter low-quality SNPs and INDELs |
| Normalisation | BCFtools | Standardise variant representation |
| Annotation | ClinVar | Retrieve available clinical variant annotations |
| Visual Review | IGV | Inspect read-level evidence |

**Note:** This workflow analyses a selected region of chromosome 22 using a chromosome-specific reference. It is an educational regional analysis, not a complete clinical WES workflow.

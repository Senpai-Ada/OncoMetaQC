# OncoMetaQC

**A developing R toolkit for quality-checking sample metadata in cancer gene-expression studies.**

Before expression data can be analysed or compared, sample information needs to be internally consistent and aligned with the expression matrix. OncoMetaQC is an independent prototype exploring lightweight, explicit checks for common metadata problems.

## Initial scope

- Missing required metadata columns and values
- Duplicate sample identifiers
- Missing or unexpected cancer annotation labels, using a vocabulary supplied by the analyst
- Sample identifiers present in metadata but absent from the expression matrix, or vice versa

The prototype uses base R and synthetic example data. It does not diagnose cancer, interpret patient outcomes, automatically correct annotations, or replace study-specific quality control.

## Status

This is an early research and learning prototype, not a validated clinical tool or an accepted Bioconductor package. The API may change. Compatibility with Bioconductor data structures and broader package validation remain planned steps.

## Installation from GitHub

```r
install.packages("devtools")
devtools::install_github("Senpai-Ada/OncoMetaQC")
```

## Quick example

```r
library(OncoMetaQC)

metadata <- data.frame(
  sample_id = c("BRCA_001", "BRCA_002", "BRCA_002", "BRCA_004"),
  cancer_type = c("BRCA", "BRCA", "BRCA", ""),
  tissue = c("tumour", "normal", "tumour", "normal")
)

check_missing_metadata(metadata,
  required_columns = c("sample_id", "cancer_type", "tissue"),
  sample_id_col = "sample_id")

check_duplicate_samples(metadata)

check_cancer_annotations(metadata,
  allowed_values = c("BRCA", "COAD", "LUAD"))

expression <- matrix(
  1:6, nrow = 2,
  dimnames = list(c("GENE_A", "GENE_B"),
                  c("BRCA_001", "BRCA_002", "BRCA_003"))
)
check_expression_samples(expression, metadata)
```

See the package help pages (for example, `?validate_cancer_metadata`) or the function documentation in `R/` for arguments and return values. Each check reports potential issues; it does not silently modify input data.

## Development roadmap

- [x] Define initial scope and package skeleton
- [x] Implement metadata completeness, duplicate-ID, annotation and sample-matching checks
- [x] Add synthetic example data and initial tests
- [x] Configure automated `R CMD check` workflow and resolve initial package checks
- [ ] Review use cases with cancer transcriptomics and Bioconductor contributors
- [ ] Assess interoperability with SummarizedExperiment and other Bioconductor data structures
- [ ] Expand tests, documentation and supported workflows

## Data safety and disclaimer

Use synthetic or appropriately de-identified data when sharing examples. Do not upload identifiable patient information or data you do not have permission to share. OncoMetaQC is for research and learning; it is not intended for diagnosis, treatment selection, clinical decisions or patient-level risk assessment.

## Contributing

Issues and suggestions are welcome, especially reproducible examples of metadata inconsistencies in public cancer gene-expression studies. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT. See [LICENSE](LICENSE).

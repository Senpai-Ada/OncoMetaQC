# Synthetic teaching fixture only. No patient or public-study data are used.
example_metadata <- data.frame(
  sample_id = sprintf("SYN_BRCA_%03d", 1:4),
  cancer_type = rep("BRCA", 4),
  tissue = c("tumour", "normal", "tumour", "normal"),
  study_id = rep("SYN_STUDY_01", 4),
  stringsAsFactors = FALSE
)
write.csv(example_metadata,
          "inst/extdata/example_cancer_metadata.csv",
          row.names = FALSE, quote = FALSE, na = "")

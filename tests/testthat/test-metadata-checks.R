test_that("missing columns and values are reported", {
  metadata <- data.frame(sample_id = c("S1", "S2"),
                         cancer_type = c("BRCA", ""),
                         stringsAsFactors = FALSE)
  result <- check_missing_metadata(
    metadata, c("sample_id", "cancer_type", "tissue"),
    sample_id_col = "sample_id"
  )
  expected <- data.frame(
    issue = c("missing_column", "missing_value"),
    sample_id = c(NA_character_, "S2"),
    column = c("tissue", "cancer_type"),
    stringsAsFactors = FALSE
  )
  expect_equal(result, expected)
})

test_that("blank factor values and Unicode whitespace are reported", {
  metadata <- data.frame(
    sample_id = c("S1", "S2", "S3"),
    tissue = factor(c("tumour", "", " ")),
    cancer_type = c("BRCA", "\u00a0", "LUAD"),
    stringsAsFactors = FALSE
  )
  missing_res <- check_missing_metadata(
    metadata, c("tissue", "cancer_type"), sample_id_col = "sample_id"
  )
  expect_equal(missing_res$sample_id, c("S2", "S3", "S2"))
  expect_equal(missing_res$column, c("tissue", "tissue", "cancer_type"))

  annot_res <- check_cancer_annotations(metadata)
  expect_equal(annot_res$sample_id, "S2")
  expect_equal(annot_res$issue, "missing_annotation")
})

test_that("matrix-valued metadata columns attribute missing cells to sample rows", {
  metadata <- data.frame(sample_id = c("S1", "S2"), stringsAsFactors = FALSE)
  metadata$qc_metrics <- I(matrix(c(1, 2, NA, 4), nrow = 2))
  result <- check_missing_metadata(
    metadata, "qc_metrics", sample_id_col = "sample_id"
  )
  expect_equal(result$sample_id, "S1")
  expect_equal(result$column, "qc_metrics")
})

test_that("duplicate sample IDs include all duplicated rows and ignore NaN or blanks", {
  metadata <- data.frame(sample_id = c("S1", "S2", "S1", "", " ", NA))
  result <- check_duplicate_samples(metadata)
  expect_equal(result$sample_id, c("S1", "S1"))
  expect_equal(result$row, c(1L, 3L))

  numeric_meta <- data.frame(sample_id = c(1, NaN, NaN))
  expect_equal(nrow(check_duplicate_samples(numeric_meta)), 0L)
})

test_that("cancer labels are checked against supplied vocabulary and keep character schema when empty", {
  metadata <- data.frame(sample_id = c("S1", "S2", "S3"),
                         cancer_type = c("BRCA", "UNKNOWN", ""))
  result <- check_cancer_annotations(
    metadata, allowed_values = c("BRCA", "LUAD")
  )
  expect_equal(result$sample_id, c("S2", "S3"))
  expect_equal(result$issue,
               c("unexpected_annotation", "missing_annotation"))

  clean <- data.frame(sample_id = "S1", cancer_type = "BRCA")
  clean_res <- check_cancer_annotations(clean, allowed_values = "BRCA")
  expect_equal(nrow(clean_res), 0L)
  expect_type(clean_res$issue, "character")
})

test_that("non-data-frame metadata is rejected", {
  expect_error(check_duplicate_samples(list(sample_id = "S1")),
               "data frame")
})

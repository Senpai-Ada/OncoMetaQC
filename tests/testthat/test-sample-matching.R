test_that("expression and metadata sample IDs are compared", {
  metadata <- data.frame(sample_id = c("S1", "S2"))
  expression <- matrix(1:4, nrow = 2,
    dimnames = list(c("G1", "G2"), c("S1", "S3")))
  result <- check_expression_samples(expression, metadata)
  expect_equal(result$matched, "S1")
  expect_equal(result$missing_from_expression, "S2")
  expect_equal(result$missing_from_metadata, "S3")
})

test_that("expression matrix must have column names when non-empty and handles zero columns", {
  metadata <- data.frame(sample_id = c("S1", "S2"))
  expression <- matrix(1:4, nrow = 2)
  expect_error(check_expression_samples(expression, metadata),
               "column names")

  empty_expression <- matrix(numeric(0), nrow = 2, ncol = 0)
  empty_res <- check_expression_samples(empty_expression, metadata)
  expect_equal(empty_res$missing_from_expression, c("S1", "S2"))
  expect_equal(empty_res$missing_from_metadata, character())
  expect_equal(empty_res$matched, character())
})

test_that("duplicate and blank expression sample IDs emit warnings", {
  metadata <- data.frame(sample_id = c("S1", "S2"))
  dup_expression <- matrix(1:6, nrow = 2,
    dimnames = list(c("G1", "G2"), c("S1", "S1", "S2")))
  expect_warning(
    check_expression_samples(dup_expression, metadata),
    "duplicated sample identifiers"
  )

  blank_expression <- matrix(1:4, nrow = 2,
    dimnames = list(c("G1", "G2"), c("S1", "")))
  expect_warning(
    res <- check_expression_samples(blank_expression, metadata),
    "missing or blank sample identifiers"
  )
  expect_equal(res$missing_from_metadata, character())
})

test_that("combined validation returns core check results and supports expression matching", {
  metadata <- data.frame(sample_id = c("S1", "S1"),
                         cancer_type = c("BRCA", "BRCA"))
  expression <- matrix(1:4, nrow = 2,
    dimnames = list(c("G1", "G2"), c("S1", "S2")))
  result <- validate_cancer_metadata(metadata, expression = expression)
  expect_named(result, c("missing_metadata", "duplicate_samples",
                         "cancer_annotations", "sample_matching"))
  expect_equal(nrow(result$missing_metadata), 0L)
  expect_equal(result$duplicate_samples$row, c(1L, 2L))
  expect_equal(nrow(result$cancer_annotations), 0L)
  expect_type(result$cancer_annotations$issue, "character")
  expect_equal(result$sample_matching$missing_from_metadata, "S2")
})

test_that("combined validation reports missing core columns without aborting", {
  no_cancer <- data.frame(sample_id = c("S1", "S2"))
  res_no_cancer <- validate_cancer_metadata(no_cancer)
  expect_equal(res_no_cancer$missing_metadata$issue, "missing_column")
  expect_equal(res_no_cancer$missing_metadata$column, "cancer_type")
  expect_equal(nrow(res_no_cancer$cancer_annotations), 0L)
  expect_type(res_no_cancer$cancer_annotations$issue, "character")

  no_id <- data.frame(cancer_type = c("BRCA", ""))
  expression <- matrix(1:4, nrow = 2,
    dimnames = list(c("G1", "G2"), c("S1", "S2")))
  res_no_id <- validate_cancer_metadata(no_id, expression = expression)
  expect_true("sample_id" %in% res_no_id$missing_metadata$column)
  expect_equal(nrow(res_no_id$duplicate_samples), 0L)
  expect_equal(res_no_id$cancer_annotations$sample_id, "2")
  expect_equal(res_no_id$sample_matching$missing_from_metadata, c("S1", "S2"))
})

test_that("combined validation derives default required columns from custom column names", {
  custom_meta <- data.frame(id = c("S1", "S2"), tumor = c("BRCA", "LUAD"))
  result <- validate_cancer_metadata(
    custom_meta, sample_id_col = "id", annotation_col = "tumor"
  )
  expect_equal(nrow(result$missing_metadata), 0L)
  expect_equal(nrow(result$duplicate_samples), 0L)
  expect_equal(nrow(result$cancer_annotations), 0L)
})

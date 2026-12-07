test_that("missing columns and values are reported", {
  metadata <- data.frame(sample_id = c("S1", "S2"),
                         cancer_type = c("BRCA", ""),
                         stringsAsFactors = FALSE)
  result <- check_missing_metadata(
    metadata, c("sample_id", "cancer_type", "tissue")
  )
  expect_true(any(result$issue == "missing_column"))
  expect_true(any(result$issue == "missing_value"))
})

test_that("duplicate sample IDs include all duplicated rows", {
  metadata <- data.frame(sample_id = c("S1", "S2", "S1"))
  result <- check_duplicate_samples(metadata)
  expect_equal(result$sample_id, c("S1", "S1"))
  expect_equal(result$row, c(1L, 3L))
})

test_that("cancer labels are checked against supplied vocabulary", {
  metadata <- data.frame(sample_id = c("S1", "S2", "S3"),
                         cancer_type = c("BRCA", "UNKNOWN", ""))
  result <- check_cancer_annotations(
    metadata, allowed_values = c("BRCA", "LUAD")
  )
  expect_equal(result$issue,
               c("unexpected_annotation", "missing_annotation"))
})

test_that("non-data-frame metadata is rejected", {
  expect_error(check_duplicate_samples(list(sample_id = "S1")),
               "data frame")
})

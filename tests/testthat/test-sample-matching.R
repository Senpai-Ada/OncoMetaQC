test_that("expression and metadata sample IDs are compared", {
  metadata <- data.frame(sample_id = c("S1", "S2"))
  expression <- matrix(1:4, nrow = 2,
    dimnames = list(c("G1", "G2"), c("S1", "S3")))
  result <- check_expression_samples(expression, metadata)
  expect_equal(result$matched, "S1")
  expect_equal(result$missing_from_expression, "S2")
  expect_equal(result$missing_from_metadata, "S3")
})

test_that("expression matrix must have column names", {
  metadata <- data.frame(sample_id = "S1")
  expression <- matrix(1:4, nrow = 2)
  expect_error(check_expression_samples(expression, metadata),
               "column names")
})

test_that("combined validation returns core check results", {
  metadata <- data.frame(sample_id = c("S1", "S1"),
                         cancer_type = c("BRCA", "BRCA"))
  result <- validate_cancer_metadata(metadata)
  expect_named(result, c("missing_metadata", "duplicate_samples",
                         "cancer_annotations"))
})

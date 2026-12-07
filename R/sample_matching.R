#' Compare metadata sample IDs with expression matrix columns
#'
#' Expression matrices are expected to store genes in rows and samples in
#' columns. Sample identifiers are read from column names.
#'
#' @param expression A two-dimensional matrix-like object with sample IDs
#'   as column names.
#' @param metadata Sample-level metadata data frame.
#' @param sample_id_col Name of the sample identifier column.
#' @return A named list with missing_from_expression, missing_from_metadata,
#'   and matched character vectors.
#' @export
check_expression_samples <- function(expression, metadata,
                                     sample_id_col = "sample_id") {
  .assert_metadata(metadata)
  .assert_column(metadata, sample_id_col)
  if (is.null(dim(expression)) || length(dim(expression)) != 2L) {
    stop("`expression` must be a two-dimensional matrix-like object.",
         call. = FALSE)
  }
  expression_ids <- colnames(expression)
  if (is.null(expression_ids)) {
    stop("`expression` must have sample identifiers as column names.",
         call. = FALSE)
  }

  metadata_ids <- as.character(metadata[[sample_id_col]])
  if (anyNA(metadata_ids) || any(!nzchar(trimws(metadata_ids)))) {
    warning("Metadata contains missing or blank sample identifiers.",
            call. = FALSE)
  }
  expression_ids <- unique(expression_ids)
  metadata_ids <- unique(metadata_ids[!is.na(metadata_ids) &
                                        nzchar(trimws(metadata_ids))])

  list(
    missing_from_expression = setdiff(metadata_ids, expression_ids),
    missing_from_metadata = setdiff(expression_ids, metadata_ids),
    matched = intersect(metadata_ids, expression_ids)
  )
}

#' Run the initial OncoMetaQC metadata checks
#'
#' @param metadata Sample-level metadata data frame.
#' @param expression Optional expression matrix with sample IDs in columns.
#' @param required_columns Required metadata columns.
#' @param sample_id_col Sample identifier column.
#' @param annotation_col Cancer annotation column.
#' @param allowed_cancer_types Optional accepted cancer labels.
#' @return A named list containing the results of each check.
#' @export
validate_cancer_metadata <- function(metadata, expression = NULL,
                                     required_columns = c("sample_id",
                                                          "cancer_type"),
                                     sample_id_col = "sample_id",
                                     annotation_col = "cancer_type",
                                     allowed_cancer_types = NULL) {
  .assert_metadata(metadata)
  results <- list(
    missing_metadata = check_missing_metadata(
      metadata, required_columns, sample_id_col
    ),
    duplicate_samples = check_duplicate_samples(metadata, sample_id_col),
    cancer_annotations = check_cancer_annotations(
      metadata, annotation_col, allowed_cancer_types, sample_id_col
    )
  )
  if (!is.null(expression)) {
    results$sample_matching <- check_expression_samples(
      expression, metadata, sample_id_col
    )
  }
  results
}

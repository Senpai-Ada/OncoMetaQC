#' Compare metadata sample IDs with expression matrix columns
#'
#' Compares sample identifiers in metadata with expression matrix column names.
#' The expected orientation is genes in rows and samples in columns.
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
  expression_ids <- .extract_expression_ids(expression)

  metadata_ids <- .as_character_preserve_na(metadata[[sample_id_col]])
  invalid_metadata_ids <- is.na(metadata_ids) |
    !nzchar(.trim_ws(metadata_ids))
  if (any(invalid_metadata_ids)) {
    warning("Metadata contains missing or blank sample identifiers.",
            call. = FALSE)
  }
  metadata_ids <- unique(metadata_ids[!invalid_metadata_ids])

  list(
    missing_from_expression = setdiff(metadata_ids, expression_ids),
    missing_from_metadata = setdiff(expression_ids, metadata_ids),
    matched = intersect(metadata_ids, expression_ids)
  )
}

#' Run the initial OncoMetaQC metadata checks
#'
#' Runs the package's initial metadata checks and optionally compares metadata
#' sample identifiers with an expression matrix.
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
  .assert_column_name(sample_id_col, "sample_id_col")
  .assert_column_name(annotation_col, "annotation_col")
  .assert_allowed_values(allowed_cancer_types)

  if (missing(required_columns)) {
    required_columns <- unique(c(sample_id_col, annotation_col))
  }

  has_sample_id <- sample_id_col %in% names(metadata)
  has_annotation <- annotation_col %in% names(metadata)

  results <- list(
    missing_metadata = check_missing_metadata(
      metadata, required_columns, sample_id_col
    ),
    duplicate_samples = if (has_sample_id) {
      check_duplicate_samples(metadata, sample_id_col)
    } else {
      data.frame(sample_id = character(), row = integer(),
                 stringsAsFactors = FALSE)
    },
    cancer_annotations = if (has_annotation) {
      check_cancer_annotations(
        metadata, annotation_col, allowed_cancer_types, sample_id_col
      )
    } else {
      data.frame(sample_id = character(), annotation = character(),
                 issue = character(), stringsAsFactors = FALSE)
    }
  )

  if (!is.null(expression)) {
    if (has_sample_id) {
      results$sample_matching <- check_expression_samples(
        expression, metadata, sample_id_col
      )
    } else {
      expression_ids <- .extract_expression_ids(expression)
      results$sample_matching <- list(
        missing_from_expression = character(),
        missing_from_metadata = expression_ids,
        matched = character()
      )
    }
  }

  results
}

.extract_expression_ids <- function(expression) {
  if (is.null(dim(expression)) || length(dim(expression)) != 2L) {
    stop("`expression` must be a two-dimensional matrix-like object.",
         call. = FALSE)
  }
  expression_ids <- colnames(expression)
  if (is.null(expression_ids)) {
    if (ncol(expression) == 0L) {
      return(character())
    }
    stop("`expression` must have sample identifiers as column names.",
         call. = FALSE)
  }

  expression_ids <- .as_character_preserve_na(expression_ids)
  invalid_expression_ids <- is.na(expression_ids) |
    !nzchar(.trim_ws(expression_ids))
  if (any(invalid_expression_ids)) {
    warning("Expression matrix contains missing or blank sample identifiers.",
            call. = FALSE)
  }
  valid_expression_ids <- expression_ids[!invalid_expression_ids]
  if (anyDuplicated(valid_expression_ids) > 0L) {
    warning("Expression matrix contains duplicated sample identifiers.",
            call. = FALSE)
  }
  unique(valid_expression_ids)
}

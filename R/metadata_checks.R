#' Check required metadata fields
#'
#' Reports missing required columns and missing or blank values without
#' modifying the input data.
#'
#' @param metadata A data frame containing sample-level metadata.
#' @param required_columns Character vector of required column names.
#' @param sample_id_col Optional sample identifier column used in the report.
#' @return A data frame with one row per missing column or missing value.
#'   An empty data frame means this check found no issue.
#' @export
check_missing_metadata <- function(metadata, required_columns,
                                   sample_id_col = NULL) {
  .assert_metadata(metadata)
  if (!is.character(required_columns) || length(required_columns) == 0L ||
      anyNA(required_columns) || any(!nzchar(required_columns))) {
    stop("`required_columns` must be a non-empty character vector.",
         call. = FALSE)
  }

  missing_columns <- setdiff(required_columns, names(metadata))
  rows <- lapply(missing_columns, function(column) {
    data.frame(issue = "missing_column", sample_id = NA_character_,
               column = column, stringsAsFactors = FALSE)
  })

  present_columns <- intersect(required_columns, names(metadata))
  ids <- .resolve_sample_ids(metadata, sample_id_col)

  for (column in present_columns) {
    values <- metadata[[column]]
    missing <- .is_missing_field(values, nrow(metadata))
    if (any(missing)) {
      rows[[length(rows) + 1L]] <- data.frame(
        issue = "missing_value", sample_id = ids[missing],
        column = column, stringsAsFactors = FALSE
      )
    }
  }

  .bind_issue_rows(rows)
}

#' Check for duplicated sample identifiers
#'
#' Finds repeated non-empty sample identifiers. Every row participating in a
#' duplicate is returned.
#'
#' @param metadata Sample-level metadata data frame.
#' @param sample_id_col Name of the sample identifier column.
#' @return A data frame containing duplicated identifiers and row positions.
#' @export
check_duplicate_samples <- function(metadata, sample_id_col = "sample_id") {
  .assert_metadata(metadata)
  .assert_column(metadata, sample_id_col)
  ids <- .as_character_preserve_na(metadata[[sample_id_col]])
  duplicated_id <- !is.na(ids) & nzchar(.trim_ws(ids)) &
    (duplicated(ids) | duplicated(ids, fromLast = TRUE))
  data.frame(sample_id = ids[duplicated_id],
             row = which(duplicated_id), stringsAsFactors = FALSE)
}

#' Check cancer annotation values
#'
#' Compares annotation values with a vocabulary supplied by the caller.
#' It does not infer biological correctness.
#'
#' @param metadata Sample-level metadata data frame.
#' @param annotation_col Name of the cancer annotation column.
#' @param allowed_values Optional character vector of accepted labels.
#' @param sample_id_col Sample identifier column, if available.
#' @return A data frame of missing or unexpected annotations.
#' @export
check_cancer_annotations <- function(metadata,
                                     annotation_col = "cancer_type",
                                     allowed_values = NULL,
                                     sample_id_col = "sample_id") {
  .assert_metadata(metadata)
  .assert_column(metadata, annotation_col)
  .assert_allowed_values(allowed_values)
  values <- .as_character_preserve_na(metadata[[annotation_col]])
  missing <- is.na(values) | !nzchar(.trim_ws(values))

  if (!is.null(allowed_values)) {
    unexpected <- !missing & !(values %in% allowed_values)
  } else {
    unexpected <- rep(FALSE, length(values))
  }

  flagged <- missing | unexpected
  ids <- .resolve_sample_ids(metadata, sample_id_col)
  issue <- ifelse(missing[flagged], "missing_annotation",
                  "unexpected_annotation")

  data.frame(
    sample_id = ids[flagged], annotation = values[flagged],
    issue = as.character(issue),
    stringsAsFactors = FALSE
  )
}

.assert_metadata <- function(metadata) {
  if (!is.data.frame(metadata)) {
    stop("`metadata` must be a data frame.", call. = FALSE)
  }
}

.assert_column_name <- function(column, arg_name = "column") {
  if (!is.character(column) || length(column) != 1L ||
      is.na(column) || !nzchar(column)) {
    stop(sprintf("`%s` must be a single non-empty character string.",
                 arg_name),
         call. = FALSE)
  }
}

.assert_column <- function(metadata, column) {
  if (!is.character(column) || length(column) != 1L ||
      is.na(column) || !column %in% names(metadata)) {
    stop("The requested column was not found in `metadata`.",
         call. = FALSE)
  }
}

.assert_allowed_values <- function(allowed_values) {
  if (!is.null(allowed_values) &&
      (!is.character(allowed_values) || anyNA(allowed_values))) {
    stop("`allowed_values` must be NULL or a character vector without NA.",
         call. = FALSE)
  }
}

.trim_ws <- function(x) {
  trimws(x, whitespace = "[\\h\\v]")
}

.as_character_preserve_na <- function(x) {
  na <- is.na(x)
  out <- as.character(x)
  out[na] <- NA_character_
  out
}

.resolve_sample_ids <- function(metadata, sample_id_col) {
  if (!is.null(sample_id_col) && is.character(sample_id_col) &&
      length(sample_id_col) == 1L && !is.na(sample_id_col) &&
      sample_id_col %in% names(metadata)) {
    .as_character_preserve_na(metadata[[sample_id_col]])
  } else {
    as.character(seq_len(nrow(metadata)))
  }
}

.is_missing_field <- function(values, n_rows) {
  if (!is.null(dim(values))) {
    cell_missing <- is.na(values)
    if (is.character(values)) {
      cell_missing <- cell_missing | !nzchar(.trim_ws(values))
    }
    return(rowSums(matrix(cell_missing, nrow = n_rows)) > 0L)
  }
  missing <- is.na(values)
  if (is.character(values) || is.factor(values)) {
    missing <- missing | !nzchar(.trim_ws(as.character(values)))
  }
  missing
}

.bind_issue_rows <- function(rows) {
  if (!length(rows)) {
    return(data.frame(issue = character(), sample_id = character(),
                      column = character(), stringsAsFactors = FALSE))
  }
  do.call(rbind, rows)
}

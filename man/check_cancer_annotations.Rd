\name{check_cancer_annotations}
\alias{check_cancer_annotations}
\title{Check cancer annotation values}
\usage{
check_cancer_annotations(metadata, annotation_col = "cancer_type",
  allowed_values = NULL, sample_id_col = "sample_id")
}
\arguments{
\item{metadata}{Sample-level metadata data frame.}
\item{annotation_col}{Name of the cancer annotation column.}
\item{allowed_values}{Optional character vector of accepted labels.}
\item{sample_id_col}{Sample identifier column, if available.}
}
\value{A data frame of missing or unexpected annotations.}
\description{Compares annotation values with a vocabulary supplied by the caller. It does not infer biological correctness.}

\name{validate_cancer_metadata}
\alias{validate_cancer_metadata}
\title{Run the initial OncoMetaQC metadata checks}
\usage{
validate_cancer_metadata(metadata, expression = NULL,
  required_columns = c("sample_id", "cancer_type"),
  sample_id_col = "sample_id", annotation_col = "cancer_type",
  allowed_cancer_types = NULL)
}
\arguments{
\item{metadata}{Sample-level metadata data frame.}
\item{expression}{Optional expression matrix with sample IDs in columns.}
\item{required_columns}{Required metadata columns.}
\item{sample_id_col}{Sample identifier column.}
\item{annotation_col}{Cancer annotation column.}
\item{allowed_cancer_types}{Optional accepted cancer labels.}
}
\value{A named list containing the results of each check.}
\description{Runs the package's initial metadata checks and optionally compares metadata sample identifiers with an expression matrix.}

\name{check_expression_samples}
\alias{check_expression_samples}
\title{Compare metadata sample IDs with expression matrix columns}
\usage{
check_expression_samples(expression, metadata, sample_id_col = "sample_id")
}
\arguments{
\item{expression}{A two-dimensional matrix-like object with sample IDs as column names.}
\item{metadata}{Sample-level metadata data frame.}
\item{sample_id_col}{Name of the sample identifier column.}
}
\value{A named list with missing_from_expression, missing_from_metadata, and matched character vectors.}
\description{Compares sample identifiers in metadata with expression matrix column names. The expected orientation is genes in rows and samples in columns.}

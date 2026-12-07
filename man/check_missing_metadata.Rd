\name{check_missing_metadata}
\alias{check_missing_metadata}
\title{Check required metadata fields}
\usage{
check_missing_metadata(metadata, required_columns, sample_id_col = NULL)
}
\arguments{
\item{metadata}{A data frame containing sample-level metadata.}
\item{required_columns}{Character vector of required column names.}
\item{sample_id_col}{Optional sample identifier column used in the report.}
}
\value{A data frame with one row per missing column or missing value. An empty data frame means this check found no issue.}
\description{Reports missing required columns and missing or blank values without modifying the input data.}

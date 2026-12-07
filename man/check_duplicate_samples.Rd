\name{check_duplicate_samples}
\alias{check_duplicate_samples}
\title{Check for duplicated sample identifiers}
\usage{
check_duplicate_samples(metadata, sample_id_col = "sample_id")
}
\arguments{
\item{metadata}{Sample-level metadata data frame.}
\item{sample_id_col}{Name of the sample identifier column.}
}
\value{A data frame containing duplicated identifiers and row positions.}
\description{Finds repeated non-empty sample identifiers. Every row participating in a duplicate is returned.}

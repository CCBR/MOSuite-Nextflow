#!/usr/bin/env Rscript

r_args <- jsonlite::read_json(commandArgs(trailingOnly = TRUE)[[1]])
r_string <- function(value) {
  if (is.null(value)) "null" else as.character(value)
}

library(MOSuite)

moo <- readr::read_rds(r_string(r_args[["moo"]]))
write_multiOmicDataSet_properties(
  moo = moo,
  output_dir = r_string(r_args[["output_dir"]])
)

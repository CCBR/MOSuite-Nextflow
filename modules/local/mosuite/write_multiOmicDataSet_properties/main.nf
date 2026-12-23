process write_multiOmicDataSet_properties {
	container "${params.containers.mosuite}"

	input:
	path(moo)
	val(output_dir)

	output:
	path("${output_dir}"), emit: properties

	script:
	"""
	#!/usr/bin/env Rscript

	library(MOSuite)

	moo <- readr::read_rds("$moo")
	write_multiOmicDataSet_properties(moo = moo, output_dir = "$output_dir")
	"""

	stub:
	"""
	mkdir -p ${output_dir}/counts ${output_dir}/analyses
	touch ${output_dir}/sample_metadata.csv ${output_dir}/feature_annotation.csv ${output_dir}/counts/raw_counts.csv
	"""
}

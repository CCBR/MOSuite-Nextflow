process plot_pca_3d {
	container "${params.containers.mosuite}"

	input:
	path(moo)
	tuple val(count_type), val(sub_count_type), val(feature_id_colname), val(sample_id_colname), val(samples_to_rename), val(group_colname), val(label_colname), val(principal_components), val(point_size), val(label_font_size), val(color_values), val(plot_title), val(log_transform), val(log_transform_pseudocount), val(log_transform_base)

	output:
	path("figures/pca/pca_3D.html"), emit: figures

	script:
	"""
	#!/usr/bin/env Rscript

	options(moo_save_plots = TRUE)
	library(MOSuite)

	true <- TRUE
	false <- FALSE
	null <- NULL

	sub_count_type <- if (stringr::str_detect("$sub_count_type", '^null\$')) { NULL } else { "$sub_count_type" }
	feature_id_colname <- if (stringr::str_detect("$feature_id_colname", '^null\$')) { NULL } else { "$feature_id_colname" }
	sample_id_colname <- if (stringr::str_detect("$sample_id_colname", '^null\$')) { NULL } else { "$sample_id_colname" }
	samples_to_rename <- if (stringr::str_detect("$samples_to_rename", '^null\$')) { NULL } else { parse_samples_to_rename("$samples_to_rename") }
	principal_components <- as.integer(stringr::str_split("$principal_components", ',')[[1]])
	color_values <- if (stringr::str_detect("$color_values", '^null\$')) { NULL } else { stringr::str_split("$color_values", ',')[[1]] }

	moo <- readr::read_rds("$moo")

	pca_args <- list(
		moo_counts = moo,
		count_type = "$count_type",
		sub_count_type = sub_count_type,
		feature_id_colname = feature_id_colname,
		sample_id_colname = sample_id_colname,
		samples_to_rename = samples_to_rename,
		group_colname = "$group_colname",
		label_colname = "$label_colname",
		principal_components = principal_components,
		point_size = $point_size,
		label_font_size = $label_font_size,
		color_values = color_values,
		plot_title = "$plot_title",
		log_transform = $log_transform,
		log_transform_pseudocount = $log_transform_pseudocount,
		log_transform_base = "$log_transform_base"
	)
	do.call(plot_pca_3d, pca_args)
	"""

	stub:
	"""
	mkdir -p figures/pca
	touch figures/pca/pca_3D.html
	"""
}

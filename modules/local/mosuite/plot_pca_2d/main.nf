process plot_pca_2d {
	container "${params.containers.mosuite}"

	input:
	path(moo)
	tuple val(count_type), val(sub_count_type), val(sample_id_colname), val(feature_id_colname), val(group_colname), val(label_colname), val(samples_to_rename), val(color_values), val(principal_components), val(legend_position), val(point_size), val(legend_font_size), val(label_font_size), val(label_offset_x_), val(label_offset_y_), val(log_transform), val(interactive_plots)

	output:
	path("figures/pca/pca_2D.png"), emit: figures
	path("figures/pca/pca_2D.html"), emit: html, optional: true

	script:
	"""
	#!/usr/bin/env Rscript

	options(moo_save_plots = TRUE)
	library(MOSuite)

	true <- TRUE
	false <- FALSE
	null <- NULL

	sub_count_type <- if (stringr::str_detect("$sub_count_type", '^null\$')) { NULL } else { "$sub_count_type" }
	sample_id_colname <- if (stringr::str_detect("$sample_id_colname", '^null\$')) { NULL } else { "$sample_id_colname" }
	feature_id_colname <- if (stringr::str_detect("$feature_id_colname", '^null\$')) { NULL } else { "$feature_id_colname" }
	label_colname <- if (stringr::str_detect("$label_colname", '^null\$')) { NULL } else { "$label_colname" }
	# "old:new,old2:new2" -> c("old:new", "old2:new2"), the format rename_samples() expects
	samples_to_rename <- if (stringr::str_detect("$samples_to_rename", '^(null)?\$')) { NULL } else { stringr::str_trim(stringr::str_split("$samples_to_rename", ',')[[1]]) }
	color_values <- if (stringr::str_detect("$color_values", '^null\$')) { NULL } else { stringr::str_split("$color_values", ',')[[1]] }
	principal_components <- as.integer(stringr::str_split("$principal_components", ',')[[1]])

	moo <- readr::read_rds("$moo")

	pca_args <- list(
		moo,
		count_type = "$count_type",
		sub_count_type = sub_count_type,
		sample_id_colname = sample_id_colname,
		feature_id_colname = feature_id_colname,
		group_colname = "$group_colname",
		label_colname = label_colname,
		samples_to_rename = samples_to_rename,
		color_values = color_values,
		principal_components = principal_components,
		legend_position = "$legend_position",
		point_size = $point_size,
		legend_font_size = $legend_font_size,
		label_font_size = $label_font_size,
		label_offset_x_ = $label_offset_x_,
		label_offset_y_ = $label_offset_y_,
		log_transform = $log_transform
	)

	# always render the static PNG; additionally save the plotly widget as HTML when requested
	do.call(plot_pca_2d, c(pca_args, list(interactive_plots = FALSE, plot_filename = "pca_2D.png")))
	if (isTRUE($interactive_plots)) {
		do.call(plot_pca_2d, c(pca_args, list(interactive_plots = TRUE, plot_filename = "pca_2D.html")))
	}
	"""

	stub:
	"""
	mkdir -p figures/pca
	touch figures/pca/pca_2D.png
	if [ "${interactive_plots}" = "true" ]; then
		touch figures/pca/pca_2D.html
	fi
	"""
}

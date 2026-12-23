process plot_volcano_enhanced {
	container "${params.containers.mosuite}"

	input:
	path(moo)
	tuple val(feature_id_colname), val(change_colname), val(signif_colname), val(signif_threshold), val(change_threshold), val(value_to_sort_the_output_dataset), val(num_features_to_label), val(label_features), val(custom_gene_list), val(label_significant_features_only), val(label_font_size), val(draw_connectors), val(change_sig_name), val(change_lfc_name), val(title), val(title_font_size), val(use_custom_lab), val(use_default_x_axis_limit), val(x_axis_limit), val(use_default_y_axis_limit), val(y_axis_limit), val(axis_lab_size), val(axis_tick_lab_size), val(point_size), val(default_label_color), val(custom_label_color), val(color_of_signif_threshold_line), val(color_of_non_significant_features), val(color_of_logfold_change_threshold_line), val(color_of_features_meeting_only_signif_threshold), val(color_for_features_meeting_pvalue_and_foldchange_thresholds), val(image_width), val(image_height), val(dpi), val(interactive_plots), val(plot_filename), val(use_default_grid_layout), val(number_of_rows_in_grid_layout), val(scale_image_to_grid)

	output:
	// MOSuite appends the contrast name to plot_filename when plotting more than one contrast
	path("figures/diff/*"), emit: figures
	path("volcano_enhanced_data.csv"), emit: data

	script:
	"""
	#!/usr/bin/env Rscript

	options(moo_save_plots = TRUE)
	library(MOSuite)

	true <- TRUE
	false <- FALSE
	null <- NULL

	feature_id_colname <- if (stringr::str_detect("$feature_id_colname", '^null\$')) { NULL } else { "$feature_id_colname" }
	change_colname <- if (stringr::str_detect("$change_colname", '^null\$')) { NULL } else { stringr::str_split("$change_colname", ',')[[1]] }
	signif_colname <- if (stringr::str_detect("$signif_colname", '^null\$')) { NULL } else { stringr::str_split("$signif_colname", ',')[[1]] }
	custom_gene_list <- if (stringr::str_detect("$custom_gene_list", '^null\$')) { "" } else { "$custom_gene_list" }

	moo <- readr::read_rds("$moo")

	volcano_args <- list(
		moo_diff = moo,
		feature_id_colname = feature_id_colname,
		change_colname = change_colname,
		signif_colname = signif_colname,
		signif_threshold = $signif_threshold,
		change_threshold = $change_threshold,
		value_to_sort_the_output_dataset = "$value_to_sort_the_output_dataset",
		num_features_to_label = $num_features_to_label,
		label_features = $label_features,
		custom_gene_list = custom_gene_list,
		label_significant_features_only = $label_significant_features_only,
		label_font_size = $label_font_size,
		draw_connectors = $draw_connectors,
		change_sig_name = "$change_sig_name",
		change_lfc_name = "$change_lfc_name",
		title = "$title",
		title_font_size = $title_font_size,
		use_custom_lab = $use_custom_lab,
		use_default_x_axis_limit = $use_default_x_axis_limit,
		x_axis_limit = $x_axis_limit,
		use_default_y_axis_limit = $use_default_y_axis_limit,
		y_axis_limit = $y_axis_limit,
		axis_lab_size = $axis_lab_size,
		axis_tick_lab_size = $axis_tick_lab_size,
		point_size = $point_size,
		default_label_color = "$default_label_color",
		custom_label_color = "$custom_label_color",
		color_of_signif_threshold_line = "$color_of_signif_threshold_line",
		color_of_non_significant_features = "$color_of_non_significant_features",
		color_of_logfold_change_threshold_line = "$color_of_logfold_change_threshold_line",
		color_of_features_meeting_only_signif_threshold = "$color_of_features_meeting_only_signif_threshold",
		color_for_features_meeting_pvalue_and_foldchange_thresholds = "$color_for_features_meeting_pvalue_and_foldchange_thresholds",
		image_width = $image_width,
		image_height = $image_height,
		dpi = $dpi,
		interactive_plots = $interactive_plots,
		plot_filename = "$plot_filename",
		use_default_grid_layout = $use_default_grid_layout,
		number_of_rows_in_grid_layout = if ("$number_of_rows_in_grid_layout" == "null") NULL else $number_of_rows_in_grid_layout,
		scale_image_to_grid = $scale_image_to_grid
	)
	volcano_dat <- do.call(plot_volcano_enhanced, volcano_args)

	readr::write_csv(volcano_dat, "volcano_enhanced_data.csv")
	"""

	stub:
	"""
	mkdir -p figures/diff
	touch figures/diff/${plot_filename} volcano_enhanced_data.csv
	"""
}

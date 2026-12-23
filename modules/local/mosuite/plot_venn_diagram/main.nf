process plot_venn_diagram {
	container "${params.containers.mosuite}"

	input:
	path(moo)
	tuple val(feature_id_colname), val(contrasts_colname), val(select_contrasts), val(plot_type), val(intersection_ids), val(venn_force_unique), val(venn_numbers_format), val(venn_significant_digits), val(venn_fill_colors), val(venn_fill_transparency), val(venn_border_colors), val(venn_font_size_for_category_names), val(venn_category_names_distance), val(venn_category_names_position), val(venn_font_size_for_counts), val(venn_outer_margin), val(intersections_order), val(display_empty_intersections), val(intersection_bar_color), val(intersection_point_size), val(intersection_line_width), val(table_font_size), val(table_content), val(image_width), val(image_height), val(dpi), val(plot_filename)

	output:
	path("venn_diagram_data.csv"), emit: data
	path("figures/diff/*"), emit: figures

	script:
	"""
	#!/usr/bin/env Rscript

	options(moo_save_plots = TRUE)
	library(MOSuite)

	true <- TRUE
	false <- FALSE
	null <- NULL

	parse_numeric <- function(x) {
		if (stringr::str_detect(x, '^(null)?\$')) { NULL } else { as.numeric(trimws(stringr::str_split(x, ',')[[1]])) }
	}

	feature_id_colname <- if (stringr::str_detect("$feature_id_colname", '^null\$')) { NULL } else { "$feature_id_colname" }
	select_contrasts <- if (stringr::str_detect("$select_contrasts", '^(null)?\$')) { NULL } else { stringr::str_split("$select_contrasts", ',')[[1]] }
	venn_fill_colors <- if (stringr::str_detect("$venn_fill_colors", '^(null)?\$')) { NULL } else { stringr::str_split("$venn_fill_colors", ',')[[1]] }
	intersection_ids <- parse_numeric("$intersection_ids")
	venn_category_names_distance <- parse_numeric("$venn_category_names_distance")
	venn_category_names_position <- parse_numeric("$venn_category_names_position")

	volcano_summary <- plot_volcano_summary(
		readr::read_rds("$moo"), print_plots = FALSE, save_plots = FALSE
	)

	venn_args <- list(
		moo_diff_summary_dat = volcano_summary,
		feature_id_colname = feature_id_colname,
		contrasts_colname = "$contrasts_colname",
		select_contrasts = select_contrasts,
		plot_type = "$plot_type",
		intersection_ids = intersection_ids,
		venn_force_unique = $venn_force_unique,
		venn_numbers_format = "$venn_numbers_format",
		venn_significant_digits = $venn_significant_digits,
		venn_fill_colors = venn_fill_colors,
		venn_fill_transparency = $venn_fill_transparency,
		venn_border_colors = "$venn_border_colors",
		venn_font_size_for_category_names = $venn_font_size_for_category_names,
		venn_category_names_distance = venn_category_names_distance,
		venn_category_names_position = venn_category_names_position,
		venn_font_size_for_counts = $venn_font_size_for_counts,
		venn_outer_margin = $venn_outer_margin,
		intersections_order = "$intersections_order",
		display_empty_intersections = $display_empty_intersections,
		intersection_bar_color = "$intersection_bar_color",
		intersection_point_size = $intersection_point_size,
		intersection_line_width = $intersection_line_width,
		table_font_size = $table_font_size,
		table_content = "$table_content",
		image_width = $image_width,
		image_height = $image_height,
		dpi = $dpi,
		plot_filename = "$plot_filename"
	)
	venn_dat <- do.call(plot_venn_diagram, venn_args)

	readr::write_csv(venn_dat, "venn_diagram_data.csv")
	"""

	stub:
	"""
	mkdir -p figures/diff
	touch venn_diagram_data.csv figures/diff/${plot_filename}
	"""
}

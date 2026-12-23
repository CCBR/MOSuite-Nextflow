process plot_expr_heatmap {
	container "${params.containers.mosuite}"

	input:
	path(moo)
	tuple val(count_type), val(sub_count_type), val(group_colname), val(label_colname), val(samples_to_include), val(color_values), val(include_all_genes), val(filter_top_genes_by_variance), val(top_genes_by_variance_to_include), val(specific_genes_to_include_in_heatmap), val(cluster_genes), val(gene_distance_metric), val(gene_clustering_method), val(display_gene_dendrograms), val(display_gene_names), val(center_and_rescale_expression), val(cluster_samples), val(arrange_sample_columns), val(order_by_gene_expression), val(gene_to_order_columns), val(gene_expression_order), val(smpl_distance_metric), val(smpl_clustering_method), val(display_smpl_dendrograms), val(reorder_dendrogram), val(reorder_dendrogram_order), val(display_sample_names), val(group_columns), val(assign_group_colors), val(assign_color_to_sample_groups), val(group_colors), val(heatmap_color_scheme), val(autoscale_heatmap_color), val(set_min_heatmap_color), val(set_max_heatmap_color), val(aspect_ratio), val(legend_font_size), val(gene_name_font_size), val(sample_name_font_size), val(display_numbers), val(sample_id_colname), val(feature_id_colname), val(image_width), val(image_height), val(dpi)

	output:
	path("moo_plot_expr_heatmap.rds"), emit: moo
	path("figures/heatmap/expr_heatmap.png"), emit: figures

	script:
	"""
	#!/usr/bin/env Rscript

	library(MOSuite)

	true <- TRUE
	false <- FALSE
	null <- NULL

	sub_count_type <- if (stringr::str_detect("$sub_count_type", '^null\$')) { NULL } else { "$sub_count_type" }
	label_colname <- if (stringr::str_detect("$label_colname", '^null\$')) { NULL } else { "$label_colname" }
	samples_to_include <- if (stringr::str_detect("$samples_to_include", '^null\$')) { NULL } else { stringr::str_split("$samples_to_include", ',')[[1]] }
	color_values <- if (stringr::str_detect("$color_values", '^null\$')) { NULL } else { stringr::str_split("$color_values", ',')[[1]] }
	reorder_dendrogram_order <- if (stringr::str_detect("$reorder_dendrogram_order", '^null\$')) { NULL } else { stringr::str_split("$reorder_dendrogram_order", ',')[[1]] }
	group_columns <- if (stringr::str_detect("$group_columns", '^null\$')) { NULL } else { stringr::str_split("$group_columns", ',')[[1]] }
	assign_color_to_sample_groups <- if (stringr::str_detect("$assign_color_to_sample_groups", '^null\$')) { NULL } else { stringr::str_split("$assign_color_to_sample_groups", ',')[[1]] }
	group_colors <- if (stringr::str_detect("$group_colors", '^null\$')) { NULL } else { stringr::str_split("$group_colors", ',')[[1]] }

	moo <- readr::read_rds("$moo")
	image_width <- $image_width
	image_height <- $image_height
	dpi <- $dpi
	sample_col <- if ("$sample_id_colname" == "null") NULL else "$sample_id_colname"
	plot_moo <- moo
	if (!is.null(sample_col)) {
		if (!sample_col %in% names(moo@sample_meta)) {
			stop("Heatmap sample ID column not found: ", sample_col)
		}
		# MOSuite 0.5.1's dataset method uses the first sample metadata column.
		plot_moo@sample_meta <- moo@sample_meta[, c(sample_col, setdiff(names(moo@sample_meta), sample_col)), drop = FALSE]
	}

	heatmap_args <- list(
		moo_counts = plot_moo,
		count_type = "$count_type",
		sub_count_type = sub_count_type,
		feature_id_colname = if ("$feature_id_colname" == "null") NULL else "$feature_id_colname",
		group_colname = "$group_colname",
		label_colname = label_colname,
		samples_to_include = samples_to_include,
		color_values = color_values,
		include_all_genes = $include_all_genes,
		filter_top_genes_by_variance = $filter_top_genes_by_variance,
		top_genes_by_variance_to_include = $top_genes_by_variance_to_include,
		specific_genes_to_include_in_heatmap = parse_vector_with_default("$specific_genes_to_include_in_heatmap", "None"),
		cluster_genes = $cluster_genes,
		gene_distance_metric = "$gene_distance_metric",
		gene_clustering_method = "$gene_clustering_method",
		display_gene_dendrograms = $display_gene_dendrograms,
		display_gene_names = $display_gene_names,
		center_and_rescale_expression = $center_and_rescale_expression,
		cluster_samples = $cluster_samples,
		arrange_sample_columns = $arrange_sample_columns,
		order_by_gene_expression = $order_by_gene_expression,
		gene_to_order_columns = "$gene_to_order_columns",
		gene_expression_order = "$gene_expression_order",
		smpl_distance_metric = "$smpl_distance_metric",
		smpl_clustering_method = "$smpl_clustering_method",
		display_smpl_dendrograms = $display_smpl_dendrograms,
		reorder_dendrogram = $reorder_dendrogram,
		reorder_dendrogram_order = reorder_dendrogram_order,
		display_sample_names = $display_sample_names,
		group_columns = group_columns,
		assign_group_colors = $assign_group_colors,
		assign_color_to_sample_groups = assign_color_to_sample_groups,
		group_colors = group_colors,
		heatmap_color_scheme = "$heatmap_color_scheme",
		autoscale_heatmap_color = $autoscale_heatmap_color,
		set_min_heatmap_color = $set_min_heatmap_color,
		set_max_heatmap_color = $set_max_heatmap_color,
		aspect_ratio = "$aspect_ratio",
		legend_font_size = $legend_font_size,
		gene_name_font_size = $gene_name_font_size,
		sample_name_font_size = $sample_name_font_size,
		display_numbers = $display_numbers,
		print_plots = FALSE,
		save_plots = FALSE
	)
	heatmap <- do.call(plot_expr_heatmap, heatmap_args)

	if (!is.finite(image_width) || image_width <= 0 || !is.finite(image_height) || image_height <= 0) {
		stop("image_width and image_height must be finite values greater than zero")
	}
	if (!is.finite(dpi) || dpi <= 0 || dpi != floor(dpi)) {
		stop("dpi must be an integer greater than zero")
	}
	dir.create("figures/heatmap", recursive = TRUE)
	grDevices::png(
		"figures/heatmap/expr_heatmap.png",
		width = image_width,
		height = image_height,
		res = dpi,
		units = "in"
	)
	tryCatch(ComplexHeatmap::draw(heatmap), finally = grDevices::dev.off())
	readr::write_rds(moo, "moo_plot_expr_heatmap.rds")
	"""

	stub:
	"""
	mkdir -p figures/heatmap
	touch moo_plot_expr_heatmap.rds figures/heatmap/expr_heatmap.png
	"""
}

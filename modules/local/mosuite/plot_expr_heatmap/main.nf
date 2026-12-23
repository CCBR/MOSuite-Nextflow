process plot_expr_heatmap {
	container 'nciccbr/mosuite:v0.5.1'

	input:
	path(moo)
	tuple val(count_type), val(sub_count_type), val(group_colname), val(label_colname), val(samples_to_include), val(color_values), val(include_all_genes), val(filter_top_genes_by_variance), val(top_genes_by_variance_to_include), val(specific_genes_to_include_in_heatmap), val(cluster_genes), val(gene_distance_metric), val(gene_clustering_method), val(display_gene_dendrograms), val(display_gene_names), val(center_and_rescale_expression), val(cluster_samples), val(arrange_sample_columns), val(order_by_gene_expression), val(gene_to_order_columns), val(gene_expression_order), val(smpl_distance_metric), val(smpl_clustering_method), val(display_smpl_dendrograms), val(reorder_dendrogram), val(reorder_dendrogram_order), val(display_sample_names), val(group_columns), val(assign_group_colors), val(assign_color_to_sample_groups), val(group_colors), val(heatmap_color_scheme), val(autoscale_heatmap_color), val(set_min_heatmap_color), val(set_max_heatmap_color), val(aspect_ratio), val(legend_font_size), val(gene_name_font_size), val(sample_name_font_size), val(display_numbers), val(sample_id_colname), val(feature_id_colname), val(image_width), val(image_height), val(dpi)

	output:
	path("moo_plot_expr_heatmap.rds"), emit: moo
	path("figures/heatmap/expr_heatmap.png"), emit: figures

	script:
    def scriptArgs = [
        moo: moo.toString(),
        count_type: count_type,
        sub_count_type: sub_count_type,
        group_colname: group_colname,
        label_colname: label_colname,
        samples_to_include: samples_to_include,
        color_values: color_values,
        include_all_genes: include_all_genes,
        filter_top_genes_by_variance: filter_top_genes_by_variance,
        top_genes_by_variance_to_include: top_genes_by_variance_to_include,
        specific_genes_to_include_in_heatmap: specific_genes_to_include_in_heatmap,
        cluster_genes: cluster_genes,
        gene_distance_metric: gene_distance_metric,
        gene_clustering_method: gene_clustering_method,
        display_gene_dendrograms: display_gene_dendrograms,
        display_gene_names: display_gene_names,
        center_and_rescale_expression: center_and_rescale_expression,
        cluster_samples: cluster_samples,
        arrange_sample_columns: arrange_sample_columns,
        order_by_gene_expression: order_by_gene_expression,
        gene_to_order_columns: gene_to_order_columns,
        gene_expression_order: gene_expression_order,
        smpl_distance_metric: smpl_distance_metric,
        smpl_clustering_method: smpl_clustering_method,
        display_smpl_dendrograms: display_smpl_dendrograms,
        reorder_dendrogram: reorder_dendrogram,
        reorder_dendrogram_order: reorder_dendrogram_order,
        display_sample_names: display_sample_names,
        group_columns: group_columns,
        assign_group_colors: assign_group_colors,
        assign_color_to_sample_groups: assign_color_to_sample_groups,
        group_colors: group_colors,
        heatmap_color_scheme: heatmap_color_scheme,
        autoscale_heatmap_color: autoscale_heatmap_color,
        set_min_heatmap_color: set_min_heatmap_color,
        set_max_heatmap_color: set_max_heatmap_color,
        aspect_ratio: aspect_ratio,
        legend_font_size: legend_font_size,
        gene_name_font_size: gene_name_font_size,
        sample_name_font_size: sample_name_font_size,
        display_numbers: display_numbers,
        sample_id_colname: sample_id_colname,
        feature_id_colname: feature_id_colname,
        image_width: image_width,
        image_height: image_height,
        dpi: dpi,
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('plot_expr_heatmap.R').text.indent(4)}
    RSCRIPT
    """

	stub:
	"""
	mkdir -p figures/heatmap
	touch moo_plot_expr_heatmap.rds figures/heatmap/expr_heatmap.png
	"""
}

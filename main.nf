
include { MOSUITE } from './workflows/mosuite'

// plugins
include { validateParameters; paramsSummaryLog } from 'plugin/nf-schema'

workflow LOG {
    log.info """\
        MOSuite-nxf $workflow.manifest.version
        =============
        NF version   : $nextflow.version
        runName      : $workflow.runName
        username     : $workflow.userName
        configs      : $workflow.configFiles
        profile      : $workflow.profile
        cmd line     : $workflow.commandLine
        start time   : $workflow.start
        projectDir   : $workflow.projectDir
        launchDir    : $workflow.launchDir
        workDir      : $workflow.workDir
        homeDir      : $workflow.homeDir
        samplesheet  : ${params.samplesheet}
        counts       : ${params.counts}
        """
        .stripIndent()

    log.info paramsSummaryLog(workflow)
}


workflow {
    main:
    LOG()
    validateParameters()

    ch_input = channel.fromPath(file(params.samplesheet, checkIfExists: true))
        .combine(channel.fromPath(file(params.counts, checkIfExists: true)))

    MOSUITE(
        ch_input,
        [
            params.aggregate_rows_with_duplicate_gene_names,
            params.cleanup_column_names,
            params.split_gene_name,
            params.gene_name_column_to_use_for_collapsing_duplicates
        ],
        [
            params.filter_group_colname,
            params.filter_label_colname,
            params.filter_minimum_count_value_to_be_considered_nonzero,
            params.filter_minimum_number_of_samples_with_nonzero_counts_in_total,
            params.filter_minimum_number_of_samples_with_nonzero_counts_in_a_group,
            params.filter_use_cpm_counts,
            params.filter_use_group_based
        ],
        [
            params.norm_group_colname,
            params.norm_label_colname,
            params.norm_input_in_log_counts,
            params.voom_normalization_method
        ],
        [
            params.batch_covariates_colnames,
            params.batch_colname,
            params.batch_label_colname,
            params.batch_colors_for_plots
        ],
        [
            params.diff_covariates_colnames,
            params.diff_contrast_colname,
            params.diff_contrasts,
            params.diff_input_in_log_counts,
            params.diff_return_mean_and_sd,
            params.diff_voom_normalization_method
        ],
        [
            params.filter_diff_significance_column,
            params.filter_diff_significance_cutoff,
            params.filter_diff_change_column,
            params.filter_diff_change_cutoff,
            params.filter_diff_filtering_mode,
            params.filter_diff_include_estimates,
            params.filter_diff_round_estimates,
            params.filter_diff_rounding_decimal_for_percent_cells,
            params.filter_diff_contrast_filter,
            params.filter_diff_contrasts,
            params.filter_diff_groups,
            params.filter_diff_groups_filter,
            params.filter_diff_label_font_size,
            params.filter_diff_label_distance,
            params.filter_diff_y_axis_expansion,
            params.filter_diff_fill_colors,
            params.filter_diff_pie_chart_in_3d,
            params.filter_diff_bar_width,
            params.filter_diff_draw_bar_border,
            params.filter_diff_plot_type,
            params.filter_diff_plot_titles_fontsize
        ],
        [
            params.plot_expr_heatmap_count_type,
            params.plot_expr_heatmap_sub_count_type,
            params.plot_expr_heatmap_group_colname,
            params.plot_expr_heatmap_label_colname,
            params.plot_expr_heatmap_samples_to_include,
            params.plot_expr_heatmap_color_values,
            params.plot_expr_heatmap_include_all_genes,
            params.plot_expr_heatmap_filter_top_genes_by_variance,
            params.plot_expr_heatmap_top_genes_by_variance_to_include,
            params.plot_expr_heatmap_specific_genes_to_include_in_heatmap,
            params.plot_expr_heatmap_cluster_genes,
            params.plot_expr_heatmap_gene_distance_metric,
            params.plot_expr_heatmap_gene_clustering_method,
            params.plot_expr_heatmap_display_gene_dendrograms,
            params.plot_expr_heatmap_display_gene_names,
            params.plot_expr_heatmap_center_and_rescale_expression,
            params.plot_expr_heatmap_cluster_samples,
            params.plot_expr_heatmap_arrange_sample_columns,
            params.plot_expr_heatmap_order_by_gene_expression,
            params.plot_expr_heatmap_gene_to_order_columns,
            params.plot_expr_heatmap_gene_expression_order,
            params.plot_expr_heatmap_smpl_distance_metric,
            params.plot_expr_heatmap_smpl_clustering_method,
            params.plot_expr_heatmap_display_smpl_dendrograms,
            params.plot_expr_heatmap_reorder_dendrogram,
            params.plot_expr_heatmap_reorder_dendrogram_order,
            params.plot_expr_heatmap_display_sample_names,
            params.plot_expr_heatmap_group_columns,
            params.plot_expr_heatmap_assign_group_colors,
            params.plot_expr_heatmap_assign_color_to_sample_groups,
            params.plot_expr_heatmap_group_colors,
            params.plot_expr_heatmap_heatmap_color_scheme,
            params.plot_expr_heatmap_autoscale_heatmap_color,
            params.plot_expr_heatmap_set_min_heatmap_color,
            params.plot_expr_heatmap_set_max_heatmap_color,
            params.plot_expr_heatmap_aspect_ratio,
            params.plot_expr_heatmap_legend_font_size,
            params.plot_expr_heatmap_gene_name_font_size,
            params.plot_expr_heatmap_sample_name_font_size,
            params.plot_expr_heatmap_display_numbers
        ],
        [
            params.plot_pca_2d_count_type,
            params.plot_pca_2d_sub_count_type,
            params.plot_pca_2d_sample_id_colname,
            params.plot_pca_2d_feature_id_colname,
            params.plot_pca_2d_group_colname,
            params.plot_pca_2d_label_colname,
            params.plot_pca_2d_samples_to_rename,
            params.plot_pca_2d_color_values,
            params.plot_pca_2d_principal_components,
            params.plot_pca_2d_legend_position,
            params.plot_pca_2d_point_size,
            params.plot_pca_2d_legend_font_size,
            params.plot_pca_2d_label_font_size,
            params.plot_pca_2d_label_offset_x_,
            params.plot_pca_2d_label_offset_y_,
            params.plot_pca_2d_log_transform,
            params.plot_pca_2d_interactive_plots
        ],
        [
            params.plot_pca_3d_count_type,
            params.plot_pca_3d_sub_count_type,
            params.plot_pca_3d_feature_id_colname,
            params.plot_pca_3d_sample_id_colname,
            params.plot_pca_3d_samples_to_rename,
            params.plot_pca_3d_group_colname,
            params.plot_pca_3d_label_colname,
            params.plot_pca_3d_principal_components,
            params.plot_pca_3d_point_size,
            params.plot_pca_3d_label_font_size,
            params.plot_pca_3d_color_values,
            params.plot_pca_3d_plot_title
        ]
    )

    publish:
        create_multiomicdataset_from_files = MOSUITE.out.create_moo
        clean_raw_counts = MOSUITE.out.clean_moo.mix(MOSUITE.out.clean_figures)
        filter_counts = MOSUITE.out.filter_moo.mix(MOSUITE.out.filter_figures)
        normalize_counts = MOSUITE.out.normalize_moo.mix(MOSUITE.out.normalize_figures)
        batch_correct_counts = MOSUITE.out.batch_moo.mix(MOSUITE.out.batch_figures)
        diff_counts = MOSUITE.out.diff_moo.mix(MOSUITE.out.diff_figures)
        filter_diff = MOSUITE.out.filter_diff_moo.mix(MOSUITE.out.filter_diff_figures)
        plot_expr_heatmap = MOSUITE.out.heatmap_moo.mix(MOSUITE.out.heatmap_figures)
        plot_pca_2d = MOSUITE.out.pca_2d_figures.mix(MOSUITE.out.pca_2d_html)
        plot_pca_3d = MOSUITE.out.pca_3d_figures
}

output {
    create_multiomicdataset_from_files { path 'create_multiomicdataset_from_files' }
    clean_raw_counts { path 'clean_raw_counts' }
    filter_counts { path 'filter_counts' }
    normalize_counts { path 'normalize_counts' }
    batch_correct_counts { path 'batch_correct_counts' }
    diff_counts { path 'diff_counts' }
    filter_diff { path 'filter_diff' }
    plot_expr_heatmap { path 'plot_expr_heatmap' }
    plot_pca_2d { path 'plot_pca_2d' }
    plot_pca_3d { path 'plot_pca_3d' }
}

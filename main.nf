
// modules
include { create_multiOmicDataSet_from_files } from './modules/local/mosuite/create_multiOmicDataSet_from_files/'
include { clean_raw_counts } from './modules/local/mosuite/clean_raw_counts/'
include { filter_counts } from './modules/local/mosuite/filter_counts/'
include { normalize_counts } from './modules/local/mosuite/normalize_counts/'
include { batch_correct_counts } from './modules/local/mosuite/batch_correct_counts/'
include { diff_counts } from './modules/local/mosuite/diff_counts/'
include { filter_diff } from './modules/local/mosuite/filter_diff/'
include { plot_expr_heatmap } from './modules/local/mosuite/plot_expr_heatmap/'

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

    ch_input |
        create_multiOmicDataSet_from_files |
        set{ ch_moo }
    clean_raw_counts(
        ch_moo,
        [ params.aggregate_rows_with_duplicate_gene_names, params.cleanup_column_names, params.split_gene_name, params.gene_name_column_to_use_for_collapsing_duplicates ]
    ).moo.set{ ch_moo }
    filter_counts(
        ch_moo,
        [ params.filter_group_colname, params.filter_label_colname, params.filter_minimum_count_value_to_be_considered_nonzero, params.filter_minimum_number_of_samples_with_nonzero_counts_in_total, params.filter_minimum_number_of_samples_with_nonzero_counts_in_a_group, params.filter_use_cpm_counts, params.filter_use_group_based ]
    ).moo.set{ ch_moo }
    normalize_counts(
        ch_moo,
        [ params.norm_group_colname, params.norm_label_colname, params.norm_input_in_log_counts, params.voom_normalization_method ]
    ).moo.set{ ch_moo }
    batch_correct_counts(
        ch_moo,
        [ params.batch_covariates_colnames, params.batch_colname, params.batch_label_colname, params.batch_colors_for_plots ]
    ).moo.set{ ch_moo }
    diff_counts(
        ch_moo,
        [ params.diff_covariates_colnames, params.diff_contrast_colname, params.diff_contrasts, params.diff_input_in_log_counts, params.diff_return_mean_and_sd, params.diff_voom_normalization_method ]
    ).moo.set{ ch_moo }
    filter_diff(
        ch_moo,
        [ params.filter_diff_significance_column, params.filter_diff_significance_cutoff, params.filter_diff_change_column, params.filter_diff_change_cutoff, params.filter_diff_filtering_mode, params.filter_diff_include_estimates, params.filter_diff_round_estimates, params.filter_diff_rounding_decimal_for_percent_cells, params.filter_diff_contrast_filter, params.filter_diff_contrasts, params.filter_diff_groups, params.filter_diff_groups_filter, params.filter_diff_label_font_size, params.filter_diff_label_distance, params.filter_diff_y_axis_expansion, params.filter_diff_fill_colors, params.filter_diff_pie_chart_in_3d, params.filter_diff_bar_width, params.filter_diff_draw_bar_border, params.filter_diff_plot_type, params.filter_diff_plot_titles_fontsize ]
    ).moo.set{ ch_moo_final }

    // plotting
    plot_expr_heatmap(
        ch_moo_final,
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
        ]
    )
    publish:
        create_multiomicdataset_from_files = create_multiOmicDataSet_from_files.out.moo
        clean_raw_counts = clean_raw_counts.out.moo.mix(clean_raw_counts.out.figures)
        filter_counts = filter_counts.out.moo.mix(filter_counts.out.figures)
        normalize_counts = normalize_counts.out.moo.mix(normalize_counts.out.figures)
        batch_correct_counts = batch_correct_counts.out.moo.mix(batch_correct_counts.out.figures)
        diff_counts = diff_counts.out.moo.mix(diff_counts.out.figures)
        filter_diff = filter_diff.out.moo.mix(filter_diff.out.figures)
        plot_expr_heatmap = plot_expr_heatmap.out.moo.mix(plot_expr_heatmap.out.figures)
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
}

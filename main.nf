
import java.nio.file.Files
import java.util.regex.Pattern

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

def findInput(directory, regex, kind) {
    def pattern = Pattern.compile(regex, Pattern.CASE_INSENSITIVE)
    def matches = Files.walk(directory).withCloseable { paths ->
        paths.filter { Files.isRegularFile(it) && pattern.matcher(directory.relativize(it).toString()).find() }
            .sorted()
            .toList()
    }
    if (matches.size() != 1) {
        error "Expected exactly one ${kind} file matching '${regex}' in ${directory}; found ${matches.size()}: ${matches.join(', ')}"
    }
    return matches[0]
}

workflow {
    main:
    LOG()
    validateParameters()

    if (params.input_dir) {
        def directory = file(params.input_dir, checkIfExists: true)
        if (!Files.isDirectory(directory)) {
            error "--input_dir is not a directory: ${directory}"
        }
        ch_input = channel.of([
            findInput(directory, params.regex_sample, 'sample metadata'),
            findInput(directory, params.regex_count, 'counts')
        ])
    } else {
        if (!params.samplesheet || !params.counts) {
            error 'Use --input_dir or provide --samplesheet and --counts to create a dataset.'
        }
        ch_input = channel.of([
            file(params.samplesheet, checkIfExists: true, glob: false),
            file(params.counts, checkIfExists: true, glob: false)
        ])
    }

    MOSUITE(
        ch_input,
        [
            params.create_count_type,
            params.create_delim,
            params.sample_id_colname,
            params.feature_id_colname
        ],
        [
            params.aggregate_rows_with_duplicate_gene_names,
            params.cleanup_column_names,
            params.split_gene_name,
            params.gene_name_column_to_use_for_collapsing_duplicates,
            params.clean_count_type,
            params.clean_samples_to_rename,
            params.clean_group_colname,
            params.clean_colors_for_plots,
            params.sample_id_colname,
            params.feature_id_colname
        ],
        [
            params.filter_group_colname,
            params.filter_label_colname,
            params.filter_minimum_count_value_to_be_considered_nonzero,
            params.filter_minimum_number_of_samples_with_nonzero_counts_in_total,
            params.filter_minimum_number_of_samples_with_nonzero_counts_in_a_group,
            params.filter_use_cpm_counts,
            params.filter_use_group_based,
            params.filter_count_type,
            params.filter_samples_to_include,
            params.filter_samples_to_rename,
            params.filter_colors_for_plots,
            params.filter_interactive_plots,
            params.sample_id_colname,
            params.feature_id_colname,
            params.filter_add_label_to_pca,
            params.filter_principal_component_on_x_axis,
            params.filter_principal_component_on_y_axis,
            params.filter_legend_position_for_pca,
            params.filter_point_size_for_pca,
            params.filter_label_font_size,
            params.filter_label_offset_x_,
            params.filter_label_offset_y_,
            params.filter_color_histogram_by_group,
            params.filter_set_min_max_for_x_axis_for_histogram,
            params.filter_minimum_for_x_axis_for_histogram,
            params.filter_maximum_for_x_axis_for_histogram,
            params.filter_legend_position_for_histogram,
            params.filter_legend_font_size_for_histogram,
            params.filter_number_of_histogram_legend_columns,
            params.filter_plot_corr_matrix_heatmap
        ],
        [
            params.norm_group_colname,
            params.norm_label_colname,
            params.norm_input_in_log_counts,
            params.voom_normalization_method,
            params.normalize_norm_type,
            params.normalize_count_type,
            params.normalize_samples_to_include,
            params.normalize_samples_to_rename,
            params.normalize_colors_for_plots,
            params.normalize_interactive_plots,
            params.sample_id_colname,
            params.feature_id_colname,
            params.normalize_add_label_to_pca,
            params.normalize_principal_component_on_x_axis,
            params.normalize_principal_component_on_y_axis,
            params.normalize_legend_position_for_pca,
            params.normalize_point_size_for_pca,
            params.normalize_label_font_size,
            params.normalize_label_offset_x_,
            params.normalize_label_offset_y_,
            params.normalize_color_histogram_by_group,
            params.normalize_set_min_max_for_x_axis_for_histogram,
            params.normalize_minimum_for_x_axis_for_histogram,
            params.normalize_maximum_for_x_axis_for_histogram,
            params.normalize_legend_position_for_histogram,
            params.normalize_legend_font_size_for_histogram,
            params.normalize_number_of_histogram_legend_columns,
            params.normalize_plot_corr_matrix_heatmap
        ],
        [
            params.batch_covariates_colnames,
            params.batch_colname,
            params.batch_label_colname,
            params.batch_colors_for_plots,
            params.batch_count_type,
            params.batch_sub_count_type,
            params.batch_samples_to_include,
            params.batch_samples_to_rename,
            params.batch_interactive_plots,
            params.sample_id_colname,
            params.feature_id_colname,
            params.batch_add_label_to_pca,
            params.batch_principal_component_on_x_axis,
            params.batch_principal_component_on_y_axis,
            params.batch_legend_position_for_pca,
            params.batch_point_size_for_pca,
            params.batch_label_font_size,
            params.batch_label_offset_x_,
            params.batch_label_offset_y_,
            params.batch_color_histogram_by_group,
            params.batch_set_min_max_for_x_axis_for_histogram,
            params.batch_minimum_for_x_axis_for_histogram,
            params.batch_maximum_for_x_axis_for_histogram,
            params.batch_legend_position_for_histogram,
            params.batch_legend_font_size_for_histogram,
            params.batch_number_of_histogram_legend_columns,
            params.batch_plot_corr_matrix_heatmap
        ],
        [
            params.diff_covariates_colnames,
            params.diff_contrast_colname,
            params.diff_contrasts,
            params.diff_input_in_log_counts,
            params.diff_return_mean_and_sd,
            params.diff_voom_normalization_method,
            params.diff_count_type,
            params.diff_sub_count_type,
            params.diff_samples_to_include,
            params.sample_id_colname,
            params.feature_id_colname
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
            params.filter_diff_plot_titles_fontsize,
            params.filter_diff_feature_id_colname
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
            params.plot_expr_heatmap_display_numbers,
            params.sample_id_colname,
            params.feature_id_colname,
            params.plot_expr_heatmap_image_width,
            params.plot_expr_heatmap_image_height,
            params.plot_expr_heatmap_dpi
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
            params.plot_pca_2d_interactive_plots,
            params.plot_pca_2d_log_transform_pseudocount,
            params.plot_pca_2d_log_transform_base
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
            params.plot_pca_3d_plot_title,
            params.plot_pca_3d_log_transform,
            params.plot_pca_3d_log_transform_pseudocount,
            params.plot_pca_3d_log_transform_base
        ],
        [
            params.plot_volcano_enhanced_feature_id_colname,
            params.plot_volcano_enhanced_change_colname,
            params.plot_volcano_enhanced_signif_colname,
            params.plot_volcano_enhanced_signif_threshold,
            params.plot_volcano_enhanced_change_threshold,
            params.plot_volcano_enhanced_value_to_sort_the_output_dataset,
            params.plot_volcano_enhanced_num_features_to_label,
            params.plot_volcano_enhanced_label_features,
            params.plot_volcano_enhanced_custom_gene_list,
            params.plot_volcano_enhanced_label_significant_features_only,
            params.plot_volcano_enhanced_label_font_size,
            params.plot_volcano_enhanced_draw_connectors,
            params.plot_volcano_enhanced_change_sig_name,
            params.plot_volcano_enhanced_change_lfc_name,
            params.plot_volcano_enhanced_title,
            params.plot_volcano_enhanced_title_font_size,
            params.plot_volcano_enhanced_use_custom_lab,
            params.plot_volcano_enhanced_use_default_x_axis_limit,
            params.plot_volcano_enhanced_x_axis_limit,
            params.plot_volcano_enhanced_use_default_y_axis_limit,
            params.plot_volcano_enhanced_y_axis_limit,
            params.plot_volcano_enhanced_axis_lab_size,
            params.plot_volcano_enhanced_axis_tick_lab_size,
            params.plot_volcano_enhanced_point_size,
            params.plot_volcano_enhanced_default_label_color,
            params.plot_volcano_enhanced_custom_label_color,
            params.plot_volcano_enhanced_color_of_signif_threshold_line,
            params.plot_volcano_enhanced_color_of_non_significant_features,
            params.plot_volcano_enhanced_color_of_logfold_change_threshold_line,
            params.plot_volcano_enhanced_color_of_features_meeting_only_signif_threshold,
            params.plot_volcano_enhanced_color_for_features_meeting_pvalue_and_foldchange_thresholds,
            params.plot_volcano_enhanced_image_width,
            params.plot_volcano_enhanced_image_height,
            params.plot_volcano_enhanced_dpi,
            params.plot_volcano_enhanced_interactive_plots,
            params.plot_volcano_enhanced_plot_filename,
            params.plot_volcano_enhanced_use_default_grid_layout,
            params.plot_volcano_enhanced_number_of_rows_in_grid_layout,
            params.plot_volcano_enhanced_scale_image_to_grid
        ],
        [
            params.plot_volcano_summary_feature_id_colname,
            params.plot_volcano_summary_change_colname,
            params.plot_volcano_summary_signif_colname,
            params.plot_volcano_summary_signif_threshold,
            params.plot_volcano_summary_change_threshold,
            params.plot_volcano_summary_value_to_sort_the_output_dataset,
            params.plot_volcano_summary_num_features_to_label,
            params.plot_volcano_summary_label_features,
            params.plot_volcano_summary_custom_gene_list,
            params.plot_volcano_summary_label_significant_features_only,
            params.plot_volcano_summary_default_label_color,
            params.plot_volcano_summary_custom_label_color,
            params.plot_volcano_summary_label_font_size,
            params.plot_volcano_summary_draw_connectors,
            params.plot_volcano_summary_change_sig_name,
            params.plot_volcano_summary_change_lfc_name,
            params.plot_volcano_summary_title,
            params.plot_volcano_summary_title_font_size,
            params.plot_volcano_summary_use_custom_lab,
            params.plot_volcano_summary_color_of_signif_threshold_line,
            params.plot_volcano_summary_color_of_non_significant_features,
            params.plot_volcano_summary_color_of_logfold_change_threshold_line,
            params.plot_volcano_summary_color_of_features_meeting_only_signif_threshold,
            params.plot_volcano_summary_color_for_features_meeting_pvalue_and_foldchange_thresholds,
            params.plot_volcano_summary_use_default_x_axis_limit,
            params.plot_volcano_summary_x_axis_limit,
            params.plot_volcano_summary_use_default_y_axis_limit,
            params.plot_volcano_summary_y_axis_limit,
            params.plot_volcano_summary_point_size,
            params.plot_volcano_summary_axis_lab_size,
            params.plot_volcano_summary_axis_tick_lab_size,
            params.plot_volcano_summary_add_deg_columns,
            params.plot_volcano_summary_image_width,
            params.plot_volcano_summary_image_height,
            params.plot_volcano_summary_dpi,
            params.plot_volcano_summary_use_default_grid_layout,
            params.plot_volcano_summary_number_of_rows_in_grid_layout,
            params.plot_volcano_summary_plot_filename,
            params.plot_volcano_summary_add_features,
            params.plot_volcano_summary_flip_vplot
        ],
        [
            params.plot_venn_diagram_feature_id_colname,
            params.plot_venn_diagram_contrasts_colname,
            params.plot_venn_diagram_select_contrasts,
            params.plot_venn_diagram_plot_type,
            params.plot_venn_diagram_intersection_ids,
            params.plot_venn_diagram_venn_force_unique,
            params.plot_venn_diagram_venn_numbers_format,
            params.plot_venn_diagram_venn_significant_digits,
            params.plot_venn_diagram_venn_fill_colors,
            params.plot_venn_diagram_venn_fill_transparency,
            params.plot_venn_diagram_venn_border_colors,
            params.plot_venn_diagram_venn_font_size_for_category_names,
            params.plot_venn_diagram_venn_category_names_distance,
            params.plot_venn_diagram_venn_category_names_position,
            params.plot_venn_diagram_venn_font_size_for_counts,
            params.plot_venn_diagram_venn_outer_margin,
            params.plot_venn_diagram_intersections_order,
            params.plot_venn_diagram_display_empty_intersections,
            params.plot_venn_diagram_intersection_bar_color,
            params.plot_venn_diagram_intersection_point_size,
            params.plot_venn_diagram_intersection_line_width,
            params.plot_venn_diagram_table_font_size,
            params.plot_venn_diagram_table_content,
            params.plot_venn_diagram_image_width,
            params.plot_venn_diagram_image_height,
            params.plot_venn_diagram_dpi,
            params.plot_venn_diagram_plot_filename
        ],
        params.moo_properties_output_dir,
        [
            params.plot_corr_heatmap_count_type,
            params.plot_corr_heatmap_sub_count_type,
            params.plot_corr_heatmap_sample_id_colname,
            params.plot_corr_heatmap_feature_id_colname,
            params.plot_corr_heatmap_group_colname,
            params.plot_corr_heatmap_label_colname,
            params.plot_corr_heatmap_color_values,
            params.plot_corr_heatmap_image_width,
            params.plot_corr_heatmap_image_height,
            params.plot_corr_heatmap_dpi
        ]
    )

    publish:
        create_multiomicdataset_from_files = MOSUITE.out.create_moo
        clean_raw_counts = MOSUITE.out.clean_moo.mix(MOSUITE.out.clean_figures)
        filter_counts = MOSUITE.out.filter_moo.mix(MOSUITE.out.filter_figures, MOSUITE.out.filter_tables)
        normalize_counts = MOSUITE.out.normalize_moo.mix(MOSUITE.out.normalize_figures)
        batch_correct_counts = MOSUITE.out.batch_moo.mix(MOSUITE.out.batch_figures)
        diff_counts = MOSUITE.out.diff_moo.mix(MOSUITE.out.diff_figures, MOSUITE.out.diff_table)
        filter_diff = MOSUITE.out.filter_diff_moo.mix(MOSUITE.out.filter_diff_figures)
        plot_expr_heatmap = MOSUITE.out.heatmap_moo.mix(MOSUITE.out.heatmap_figures)
        plot_corr_heatmap = MOSUITE.out.corr_heatmap_figures
        plot_pca_2d = MOSUITE.out.pca_2d_figures.mix(MOSUITE.out.pca_2d_html)
        plot_pca_3d = MOSUITE.out.pca_3d_figures
        plot_volcano_enhanced = MOSUITE.out.volcano_enhanced_data.mix(MOSUITE.out.volcano_enhanced_figures)
        plot_volcano_summary = MOSUITE.out.volcano_summary_data.mix(MOSUITE.out.volcano_summary_figures)
        plot_venn_diagram = MOSUITE.out.venn_data.mix(MOSUITE.out.venn_figures)
        write_multiomicdataset_properties = MOSUITE.out.moo_properties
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
    plot_corr_heatmap { path 'plot_corr_heatmap' }
    plot_pca_2d { path 'plot_pca_2d' }
    plot_pca_3d { path 'plot_pca_3d' }
    plot_volcano_enhanced { path 'plot_volcano_enhanced' }
    plot_volcano_summary { path 'plot_volcano_summary' }
    plot_venn_diagram { path 'plot_venn_diagram' }
    write_multiomicdataset_properties { path 'write_multiomicdataset_properties' }
}

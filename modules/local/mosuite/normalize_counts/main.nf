process normalize_counts {
    container 'nciccbr/mosuite:v0.5.1'

    input:
    path(moo)
    tuple val(group_colname), val(label_colname), val(input_in_log_counts), val(voom_normalization_method), val(norm_type), val(count_type), val(samples_to_include), val(samples_to_rename), val(colors_for_plots), val(interactive_plots), val(sample_id_colname), val(feature_id_colname), val(add_label_to_pca), val(principal_component_on_x_axis), val(principal_component_on_y_axis), val(legend_position_for_pca), val(point_size_for_pca), val(label_font_size), val(label_offset_x_), val(label_offset_y_), val(color_histogram_by_group), val(set_min_max_for_x_axis_for_histogram), val(minimum_for_x_axis_for_histogram), val(maximum_for_x_axis_for_histogram), val(legend_position_for_histogram), val(legend_font_size_for_histogram), val(number_of_histogram_legend_columns), val(plot_corr_matrix_heatmap)

    output:
    path("moo_norm.rds"), emit: moo
    path("figures/**"), emit: figures, optional: true

    script:
    def scriptArgs = [
        moo: moo.toString(),
        group_colname: group_colname,
        label_colname: label_colname,
        input_in_log_counts: input_in_log_counts,
        voom_normalization_method: voom_normalization_method,
        norm_type: norm_type,
        count_type: count_type,
        samples_to_include: samples_to_include,
        samples_to_rename: samples_to_rename,
        colors_for_plots: colors_for_plots,
        interactive_plots: interactive_plots,
        sample_id_colname: sample_id_colname,
        feature_id_colname: feature_id_colname,
        add_label_to_pca: add_label_to_pca,
        principal_component_on_x_axis: principal_component_on_x_axis,
        principal_component_on_y_axis: principal_component_on_y_axis,
        legend_position_for_pca: legend_position_for_pca,
        point_size_for_pca: point_size_for_pca,
        label_font_size: label_font_size,
        label_offset_x_: label_offset_x_,
        label_offset_y_: label_offset_y_,
        color_histogram_by_group: color_histogram_by_group,
        set_min_max_for_x_axis_for_histogram: set_min_max_for_x_axis_for_histogram,
        minimum_for_x_axis_for_histogram: minimum_for_x_axis_for_histogram,
        maximum_for_x_axis_for_histogram: maximum_for_x_axis_for_histogram,
        legend_position_for_histogram: legend_position_for_histogram,
        legend_font_size_for_histogram: legend_font_size_for_histogram,
        number_of_histogram_legend_columns: number_of_histogram_legend_columns,
        plot_corr_matrix_heatmap: plot_corr_matrix_heatmap,
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('normalize_counts.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    """
    touch moo_norm.rds
    """
}

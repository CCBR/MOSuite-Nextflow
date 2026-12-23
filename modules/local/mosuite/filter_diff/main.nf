process filter_diff {
	container 'nciccbr/mosuite:v0.5.1'

	input:
	path(moo)
	tuple val(significance_column), val(significance_cutoff), val(change_column), val(change_cutoff), val(filtering_mode), val(include_estimates), val(round_estimates), val(rounding_decimal_for_percent_cells), val(contrast_filter), val(contrasts), val(groups), val(groups_filter), val(label_font_size), val(label_distance), val(y_axis_expansion), val(fill_colors), val(pie_chart_in_3d), val(bar_width), val(draw_bar_border), val(plot_type), val(plot_titles_fontsize), val(feature_id_colname)

	output:
	path("moo_filter_diff.rds"), emit: moo
	path("figures/**"), emit: figures, optional: true

	script:
    def scriptArgs = [
        moo: moo.toString(),
        significance_column: significance_column,
        significance_cutoff: significance_cutoff,
        change_column: change_column,
        change_cutoff: change_cutoff,
        filtering_mode: filtering_mode,
        include_estimates: include_estimates,
        round_estimates: round_estimates,
        rounding_decimal_for_percent_cells: rounding_decimal_for_percent_cells,
        contrast_filter: contrast_filter,
        contrasts: contrasts,
        groups: groups,
        groups_filter: groups_filter,
        label_font_size: label_font_size,
        label_distance: label_distance,
        y_axis_expansion: y_axis_expansion,
        fill_colors: fill_colors,
        pie_chart_in_3d: pie_chart_in_3d,
        bar_width: bar_width,
        draw_bar_border: draw_bar_border,
        plot_type: plot_type,
        plot_titles_fontsize: plot_titles_fontsize,
        feature_id_colname: feature_id_colname,
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('filter_diff.R').text.indent(4)}
    RSCRIPT
    """

	stub:
	"""
	touch moo_filter_diff.rds
	"""
}

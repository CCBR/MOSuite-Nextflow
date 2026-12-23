process plot_pca_2d {
	container 'nciccbr/mosuite:v0.5.1'

	input:
	path(moo)
	tuple val(count_type), val(sub_count_type), val(sample_id_colname), val(feature_id_colname), val(group_colname), val(label_colname), val(samples_to_rename), val(color_values), val(principal_components), val(legend_position), val(point_size), val(legend_font_size), val(label_font_size), val(label_offset_x_), val(label_offset_y_), val(log_transform), val(interactive_plots), val(log_transform_pseudocount), val(log_transform_base)

	output:
	path("figures/pca/pca_2D.png"), emit: figures
	path("figures/pca/pca_2D.html"), emit: html, optional: true

	script:
    def scriptArgs = [
        moo: moo.toString(),
        count_type: count_type,
        sub_count_type: sub_count_type,
        sample_id_colname: sample_id_colname,
        feature_id_colname: feature_id_colname,
        group_colname: group_colname,
        label_colname: label_colname,
        samples_to_rename: samples_to_rename,
        color_values: color_values,
        principal_components: principal_components,
        legend_position: legend_position,
        point_size: point_size,
        legend_font_size: legend_font_size,
        label_font_size: label_font_size,
        label_offset_x_: label_offset_x_,
        label_offset_y_: label_offset_y_,
        log_transform: log_transform,
        interactive_plots: interactive_plots,
        log_transform_pseudocount: log_transform_pseudocount,
        log_transform_base: log_transform_base,
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('plot_pca_2d.R').text.indent(4)}
    RSCRIPT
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

process plot_pca_3d {
	container 'nciccbr/mosuite:v0.5.1'

	input:
	path(moo)
	tuple val(count_type), val(sub_count_type), val(feature_id_colname), val(sample_id_colname), val(samples_to_rename), val(group_colname), val(label_colname), val(principal_components), val(point_size), val(label_font_size), val(color_values), val(plot_title), val(log_transform), val(log_transform_pseudocount), val(log_transform_base)

	output:
	path("figures/pca/pca_3D.html"), emit: figures

	script:
    def scriptArgs = [
        moo: moo.toString(),
        count_type: count_type,
        sub_count_type: sub_count_type,
        feature_id_colname: feature_id_colname,
        sample_id_colname: sample_id_colname,
        samples_to_rename: samples_to_rename,
        group_colname: group_colname,
        label_colname: label_colname,
        principal_components: principal_components,
        point_size: point_size,
        label_font_size: label_font_size,
        color_values: color_values,
        plot_title: plot_title,
        log_transform: log_transform,
        log_transform_pseudocount: log_transform_pseudocount,
        log_transform_base: log_transform_base,
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('plot_pca_3d.R').text.indent(4)}
    RSCRIPT
    """

	stub:
	"""
	mkdir -p figures/pca
	touch figures/pca/pca_3D.html
	"""
}

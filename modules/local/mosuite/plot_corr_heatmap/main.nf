process plot_corr_heatmap {
    container 'nciccbr/mosuite:v0.5.1'

    input:
    path(moo)
    tuple val(count_type), val(sub_count_type), val(sample_id_colname), val(feature_id_colname), val(group_colname), val(label_colname), val(color_values), val(image_width), val(image_height), val(dpi)

    output:
    path("figures/correlation/corr_heatmap.png"), emit: figures

    script:
    def scriptArgs = [
        moo: moo.toString(),
        count_type: count_type,
        sub_count_type: sub_count_type,
        sample_id_colname: sample_id_colname,
        feature_id_colname: feature_id_colname,
        group_colname: group_colname,
        label_colname: label_colname,
        color_values: color_values,
        image_width: image_width,
        image_height: image_height,
        dpi: dpi,
        prefix: 'corr_heatmap',
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('plot_corr_heatmap.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    """
    mkdir -p figures/correlation
    touch figures/correlation/corr_heatmap.png
    """
}

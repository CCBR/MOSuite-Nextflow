process clean_raw_counts {
    container 'nciccbr/mosuite:v0.5.1'

    input:
    path(moo)
    tuple val(aggregate_rows_with_duplicate_gene_names), val(cleanup_column_names), val(split_gene_name), val(gene_name_column_to_use_for_collapsing_duplicates), val(count_type), val(samples_to_rename), val(group_colname), val(colors_for_plots), val(sample_id_colname), val(feature_id_colname)

    output:
    path("moo_clean.rds"), emit: moo
    path("figures/**"), emit: figures, optional: true

    script:
    def scriptArgs = [
        moo: moo.toString(),
        aggregate_rows_with_duplicate_gene_names: aggregate_rows_with_duplicate_gene_names,
        cleanup_column_names: cleanup_column_names,
        split_gene_name: split_gene_name,
        gene_name_column_to_use_for_collapsing_duplicates: gene_name_column_to_use_for_collapsing_duplicates,
        count_type: count_type,
        samples_to_rename: samples_to_rename,
        group_colname: group_colname,
        colors_for_plots: colors_for_plots,
        sample_id_colname: sample_id_colname,
        feature_id_colname: feature_id_colname,
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('clean_raw_counts.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    """
    touch moo_clean.rds
    mkdir -p figures/clean
    touch figures/clean/histogram.png
    """
}

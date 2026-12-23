process create_multiOmicDataSet_from_files {
    container 'nciccbr/mosuite:v0.5.1'

    input:
    tuple path(samplesheet), path(counts)
    tuple val(count_type), val(delim), val(sample_id_colname), val(feature_id_colname)

    output:
    path("moo*.rds"), emit: moo

    script:
    def scriptArgs = [
        samplesheet: samplesheet.toString(),
        counts: counts.toString(),
        count_type: count_type,
        delim: delim,
        sample_id_colname: sample_id_colname,
        feature_id_colname: feature_id_colname,
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('create_dataset.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    """
    touch moo.rds
    """
}

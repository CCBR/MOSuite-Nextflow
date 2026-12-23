import groovy.json.JsonOutput

process create_multiOmicDataSet_from_files {
    container "${params.containers.mosuite}"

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
    """
    cat <<'MOSUITE_ARGS' > mosuite_args.json
    ${JsonOutput.toJson(scriptArgs)}
    MOSUITE_ARGS

    Rscript - mosuite_args.json <<'RSCRIPT'
    ${template('create_dataset.R').text.indent(4)}
    RSCRIPT
    """

    stub:
    """
    touch moo.rds
    """
}

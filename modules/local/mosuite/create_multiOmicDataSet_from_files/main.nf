process create_multiOmicDataSet_from_files {
    container "${params.containers.mosuite}"

    input:
    tuple path(samplesheet), path(counts)
    tuple val(count_type), val(delim), val(sample_id_colname), val(feature_id_colname)

    output:
    path("moo*.rds"), emit: moo

    script:
    """
    #!/usr/bin/env Rscript

    library(MOSuite)
    delim <- if ("$delim" == "null") NULL else "$delim"
    sample_id_colname <- if ("$sample_id_colname" == "null") NULL else "$sample_id_colname"
    feature_id_colname <- if ("$feature_id_colname" == "null") NULL else "$feature_id_colname"
    args <- list(
        sample_meta_filepath = "$samplesheet",
        feature_counts_filepath = "$counts",
        count_type = "$count_type",
        delim = delim,
        sample_id_colname = sample_id_colname,
        feature_id_colname = feature_id_colname
    )
    moo <- do.call(create_multiOmicDataSet_from_files, args)
    readr::write_rds(moo, "moo.rds")
    """

    stub:
    """
    touch moo.rds
    """
}

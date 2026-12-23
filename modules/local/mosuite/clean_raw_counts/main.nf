process clean_raw_counts {
    container "${params.containers.mosuite}"

    input:
    path(moo)
    tuple val(aggregate_rows_with_duplicate_gene_names), val(cleanup_column_names), val(split_gene_name), val(gene_name_column_to_use_for_collapsing_duplicates), val(count_type), val(samples_to_rename), val(group_colname), val(colors_for_plots), val(sample_id_colname), val(feature_id_colname)

    output:
    path("moo_clean.rds"), emit: moo
    path("figures/**"), emit: figures, optional: true

    script:
    """
    #!/usr/bin/env Rscript

    options(moo_save_plots = TRUE)
    library(MOSuite)

    true <- TRUE
    false <- FALSE
    null <- NULL

    samples_to_rename <- if (stringr::str_detect("$samples_to_rename", '^(null)?\$')) { NULL } else { stringr::str_trim(stringr::str_split("$samples_to_rename", ',')[[1]]) }
    colors_for_plots <- if (stringr::str_detect("$colors_for_plots", '^null\$')) { NULL } else { stringr::str_split("$colors_for_plots", ',')[[1]] }
    args <- list(
        moo = readr::read_rds("$moo"),
        sample_id_colname = if ("$sample_id_colname" == "null") NULL else "$sample_id_colname",
        feature_id_colname = if ("$feature_id_colname" == "null") NULL else "$feature_id_colname",
        aggregate_rows_with_duplicate_gene_names = $aggregate_rows_with_duplicate_gene_names,
        cleanup_column_names = $cleanup_column_names,
        split_gene_name = $split_gene_name,
        gene_name_column_to_use_for_collapsing_duplicates = "$gene_name_column_to_use_for_collapsing_duplicates",
        count_type = "$count_type",
        samples_to_rename = samples_to_rename,
        group_colname = "$group_colname",
        colors_for_plots = colors_for_plots
    )
    moo <- do.call(clean_raw_counts, args)

    readr::write_rds(moo, "moo_clean.rds")
    """

    stub:
    """
    touch moo_clean.rds
    mkdir -p figures/clean
    touch figures/clean/histogram.png
    """
}

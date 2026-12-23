process filter_counts {
    container "${params.containers.mosuite}"

    input:
    path(moo)
    tuple val(group_colname), val(label_colname), val(minimum_count_value_to_be_considered_nonzero), val(minimum_number_of_samples_with_nonzero_counts_in_total), val(minimum_number_of_samples_with_nonzero_counts_in_a_group), val(use_cpm_counts_to_filter), val(use_group_based_filtering), val(count_type), val(samples_to_include), val(samples_to_rename), val(colors_for_plots), val(interactive_plots), val(sample_id_colname), val(feature_id_colname), val(add_label_to_pca), val(principal_component_on_x_axis), val(principal_component_on_y_axis), val(legend_position_for_pca), val(point_size_for_pca), val(label_font_size), val(label_offset_x_), val(label_offset_y_), val(color_histogram_by_group), val(set_min_max_for_x_axis_for_histogram), val(minimum_for_x_axis_for_histogram), val(maximum_for_x_axis_for_histogram), val(legend_position_for_histogram), val(legend_font_size_for_histogram), val(number_of_histogram_legend_columns), val(plot_corr_matrix_heatmap)

    output:
    path("moo_filter.rds"), emit: moo
    path("figures/**"), emit: figures, optional: true
    tuple path("Filtered_Counts.csv"), path("Sample_Metadata.csv"), emit: tables

    script:
    """
    #!/usr/bin/env Rscript

    options(moo_save_plots = TRUE)
    library(MOSuite)

    true <- TRUE
    false <- FALSE
    null <- NULL

    label_colname <- if (stringr::str_detect("$label_colname", '^null\$')) { NULL } else { "$label_colname" }

    samples_to_include <- if (stringr::str_detect("$samples_to_include", '^null\$')) { NULL } else { stringr::str_trim(stringr::str_split("$samples_to_include", ',')[[1]]) }
    samples_to_rename <- if (stringr::str_detect("$samples_to_rename", '^(null)?\$')) { NULL } else { stringr::str_trim(stringr::str_split("$samples_to_rename", ',')[[1]]) }
    colors_for_plots <- if (stringr::str_detect("$colors_for_plots", '^null\$')) { NULL } else { stringr::str_split("$colors_for_plots", ',')[[1]] }
    args <- list(
        moo = readr::read_rds("$moo"),
        sample_id_colname = if ("$sample_id_colname" == "null") NULL else "$sample_id_colname",
        feature_id_colname = if ("$feature_id_colname" == "null") NULL else "$feature_id_colname",
        group_colname = "$group_colname",
        label_colname = label_colname,
        minimum_count_value_to_be_considered_nonzero = $minimum_count_value_to_be_considered_nonzero,
        minimum_number_of_samples_with_nonzero_counts_in_total = $minimum_number_of_samples_with_nonzero_counts_in_total,
        minimum_number_of_samples_with_nonzero_counts_in_a_group = $minimum_number_of_samples_with_nonzero_counts_in_a_group,
        use_cpm_counts_to_filter = $use_cpm_counts_to_filter,
        use_group_based_filtering = $use_group_based_filtering,
        count_type = "$count_type",
        samples_to_include = samples_to_include,
        samples_to_rename = samples_to_rename,
        colors_for_plots = colors_for_plots,
        interactive_plots = $interactive_plots,
        add_label_to_pca = $add_label_to_pca,
        principal_component_on_x_axis = $principal_component_on_x_axis,
        principal_component_on_y_axis = $principal_component_on_y_axis,
        legend_position_for_pca = "$legend_position_for_pca",
        point_size_for_pca = $point_size_for_pca,
        label_font_size = $label_font_size,
        label_offset_x_ = $label_offset_x_,
        label_offset_y_ = $label_offset_y_,
        color_histogram_by_group = $color_histogram_by_group,
        set_min_max_for_x_axis_for_histogram = $set_min_max_for_x_axis_for_histogram,
        minimum_for_x_axis_for_histogram = $minimum_for_x_axis_for_histogram,
        maximum_for_x_axis_for_histogram = $maximum_for_x_axis_for_histogram,
        legend_position_for_histogram = "$legend_position_for_histogram",
        legend_font_size_for_histogram = if ("$legend_font_size_for_histogram" == "null") NULL else $legend_font_size_for_histogram,
        number_of_histogram_legend_columns = $number_of_histogram_legend_columns,
        plot_corr_matrix_heatmap = $plot_corr_matrix_heatmap
    )
    moo <- do.call(filter_counts, args)

    counts <- as.data.frame(extract_counts(moo, "filt"))
    metadata <- as.data.frame(moo@sample_meta)
    sample_col <- if ("$sample_id_colname" == "null") names(metadata)[1] else "$sample_id_colname"
    samples <- names(counts)[-1]
    indices <- match(samples, metadata[[sample_col]])
    if (anyNA(indices)) {
        stop("Missing metadata for filtered samples: ", paste(samples[is.na(indices)], collapse = ", "))
    }
    if (names(counts)[1] != "GeneName" && "GeneName" %in% names(counts)) {
        stop("Cannot rename feature IDs to GeneName: that column already exists")
    }
    if (sample_col != "Sample" && "Sample" %in% names(metadata)) {
        stop("Cannot rename sample IDs to Sample: that column already exists")
    }
    names(counts)[1] <- "GeneName"
    metadata <- metadata[indices, c(sample_col, setdiff(names(metadata), sample_col)), drop = FALSE]
    names(metadata)[1] <- "Sample"
    readr::write_csv(counts, "Filtered_Counts.csv")
    readr::write_csv(metadata, "Sample_Metadata.csv")

    readr::write_rds(moo, "moo_filter.rds")
    """

    stub:
    """
    touch moo_filter.rds Filtered_Counts.csv Sample_Metadata.csv
    """
}

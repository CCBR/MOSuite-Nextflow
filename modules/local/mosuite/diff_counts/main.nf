process diff_counts {
	container "${params.containers.mosuite}"

	input:
	path(moo)
	tuple val(covariates_colnames), val(contrast_colname), val(contrasts), val(input_in_log_counts), val(return_mean_and_sd), val(voom_normalization_method), val(count_type), val(sub_count_type), val(samples_to_include), val(sample_id_colname), val(feature_id_colname)

	output:
	path("moo_diff.rds"), emit: moo
	path("figures/**"), emit: figures, optional: true
	path("DEG_Analysis.csv"), emit: table

	script:
	"""
	#!/usr/bin/env Rscript

	options(moo_save_plots = TRUE)
	library(MOSuite)

	true <- TRUE
	false <- FALSE
	null <- NULL

	covariates_colnames <- parse_optional_vector("$covariates_colnames")
	contrasts <- parse_optional_vector("$contrasts")

	args <- list(
			moo = readr::read_rds("$moo"),
            sample_id_colname = if ("$sample_id_colname" == "null") NULL else "$sample_id_colname",
            feature_id_colname = if ("$feature_id_colname" == "null") NULL else "$feature_id_colname",
			covariates_colnames = covariates_colnames,
			contrast_colname = "$contrast_colname",
			contrasts = contrasts,
			input_in_log_counts = $input_in_log_counts,
			return_mean_and_sd = $return_mean_and_sd,
			voom_normalization_method = "$voom_normalization_method",
            count_type = "$count_type",
            sub_count_type = if ("$sub_count_type" == "null") NULL else "$sub_count_type",
            samples_to_include = if (stringr::str_detect("$samples_to_include", '^null\$')) { NULL } else { stringr::str_trim(stringr::str_split("$samples_to_include", ',')[[1]]) }
		)
	moo <- do.call(diff_counts, args)

	readr::write_rds(moo, "moo_diff.rds")
	readr::write_csv(join_dfs_wide(moo@analyses[["diff"]]), "DEG_Analysis.csv")
	"""

	stub:
	"""
	touch moo_diff.rds DEG_Analysis.csv
	"""
}

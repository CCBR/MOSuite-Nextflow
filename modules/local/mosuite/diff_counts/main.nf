process diff_counts {
	container 'nciccbr/mosuite:v0.5.1'

	input:
	path(moo)
	tuple val(covariates_colnames), val(contrast_colname), val(contrasts), val(input_in_log_counts), val(return_mean_and_sd), val(voom_normalization_method), val(count_type), val(sub_count_type), val(samples_to_include), val(sample_id_colname), val(feature_id_colname)

	output:
	path("moo_diff.rds"), emit: moo
	path("figures/**"), emit: figures, optional: true
	path("DEG_Analysis.csv"), emit: table

	script:
    def scriptArgs = [
        moo: moo.toString(),
        covariates_colnames: covariates_colnames,
        contrast_colname: contrast_colname,
        contrasts: contrasts,
        input_in_log_counts: input_in_log_counts,
        return_mean_and_sd: return_mean_and_sd,
        voom_normalization_method: voom_normalization_method,
        count_type: count_type,
        sub_count_type: sub_count_type,
        samples_to_include: samples_to_include,
        sample_id_colname: sample_id_colname,
        feature_id_colname: feature_id_colname,
    ]
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('diff_counts.R').text.indent(4)}
    RSCRIPT
    """

	stub:
	"""
	touch moo_diff.rds DEG_Analysis.csv
	"""
}

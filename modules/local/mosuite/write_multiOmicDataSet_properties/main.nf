import groovy.json.JsonOutput

process write_multiOmicDataSet_properties {
	container "${params.containers.mosuite}"

	input:
	path(moo)
	val(output_dir)

	output:
	path("${output_dir}"), emit: properties

	script:
    def scriptArgs = [
        moo: moo.toString(),
        output_dir: output_dir,
    ]
    """
    cat <<'MOSUITE_ARGS' > mosuite_args.json
    ${JsonOutput.toJson(scriptArgs)}
    MOSUITE_ARGS

    Rscript - mosuite_args.json <<'RSCRIPT'
    ${template('export_properties.R').text.indent(4)}
    RSCRIPT
    """

	stub:
	"""
	mkdir -p ${output_dir}/counts ${output_dir}/analyses
	touch ${output_dir}/sample_metadata.csv ${output_dir}/feature_annotation.csv ${output_dir}/counts/raw_counts.csv
	"""
}

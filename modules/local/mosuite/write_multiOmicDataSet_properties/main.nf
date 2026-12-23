process write_multiOmicDataSet_properties {
	container 'nciccbr/mosuite:v0.5.1'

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
    def cliArgs = scriptArgs.collect { name, value ->
        value == null ? "--${name}" : "--${name}='${value.toString().replace("'", "'\"'\"'")}'"
    }.join(' ')
    """
    Rscript - ${cliArgs} <<'RSCRIPT'
    ${template('export_properties.R').text.indent(4)}
    RSCRIPT
    """

	stub:
	"""
	mkdir -p ${output_dir}/counts ${output_dir}/analyses
	touch ${output_dir}/sample_metadata.csv ${output_dir}/feature_annotation.csv ${output_dir}/counts/raw_counts.csv
	"""
}

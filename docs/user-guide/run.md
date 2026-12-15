# Running the pipeline

## Initialize, preview, and run

Activate the Pixi environment as described in [Getting started](getting-started.md),
then initialize the launch directory:

```sh
mosuite-nxf init --output /path/to/project
```

Preview the processes without executing tasks:

```sh
mosuite-nxf run --output /path/to/project --mode local \
    -profile test -preview
```

Run the example data locally with Docker:

```sh
mosuite-nxf run --output /path/to/project --mode local -profile test,docker
```

Submit to SLURM on Biowulf:

```sh
mosuite-nxf run --output /path/to/project --mode slurm -profile test
```

The launcher performs a preview before execution and resumes previously
completed tasks by default. Use `--forceall` to disable resume. An explicit
`-preview` runs locally, including when `--mode slurm` is selected.

For your own data, replace `-profile test` with
`--samplesheet /absolute/path/to/metadata.csv --counts /absolute/path/to/counts.csv`,
retaining `-profile docker` or `-profile singularity` for local runs.
Relative data and configuration paths are resolved from the initialized
launch directory.

Nextflow options such as `-profile`, `-params-file`, `-c`, and `-work-dir`
are forwarded unchanged. `--output` controls the launch directory;
`--outputDir` controls published results within it (default: `results`).

## Resources and container caches

Limit per-task resources with `--max_cpus`, `--max_memory`, and `--max_time`.
Nextflow's native `resourceLimits` caps requests, including retries:

```sh
mosuite-nxf run --output /path/to/project --mode local -profile test,docker \
    --max_cpus 4 --max_memory '8 GB' --max_time '2 h'
```

On Biowulf, Singularity images are cached in the shared
`/data/CCBR_Pipeliner/SIFs` directory. Override `singularity.cacheDir` in your
project's configuration if needed.

Container images are pinned in `conf/containers.config`. To use a different
MOSuite image, override it in a custom config passed with `-c`:

```groovy
params.containers.mosuite = 'nciccbr/mosuite:<tag>'
```

Reports, traces, and provenance are written beneath
`<outputDir>/pipeline_info`. Set `--tracedir` to override that location.

## Test infrastructure without analysis software

From the source checkout:

```sh
pixi run test
pixi run nf-test
pixi run lint-python
pixi run lint-schema
```

The tests cover source and installed CLIs, package contents, all seven workflow
processes, output publication, provenance reports, and resource caps.
`pixi run nf-test` runs the [nf-test](https://www.nf-test.com) pipeline and
module stub tests (`tests/main.nf.test` and `modules/**/tests/main.nf.test`).
The stub workflow uses bundled synthetic CSVs and creates empty RDS placeholders;
it does not run R analysis or validate scientific results.

To run it manually:

```sh
pixi run mosuite-nxf init --output /path/to/stub-project
pixi run mosuite-nxf run --output /path/to/stub-project --mode local \
    -profile ci_stub -stub-run
```

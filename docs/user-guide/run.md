# Running the pipeline

## Initialize, preview, and run

After [installing the CLI](getting-started.md), initialize the launch directory:

```sh
mosuite-nxf init --output /path/to/project
```

Preview the processes without executing tasks:

```sh
mosuite-nxf run --output /path/to/project --mode local \
    -profile test -preview
```

To verify the workflow without running analysis or starting a container,
run in stub mode:

```sh
mosuite-nxf run --output /path/to/project --mode local \
    -profile test -stub-run
```

Run the example data locally with your preferred container engine:

```sh
# Docker
mosuite-nxf run --output /path/to/project --mode local -profile test,docker

# Apptainer
mosuite-nxf run --output /path/to/project --mode local -profile test,apptainer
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
retaining `-profile docker`, `-profile singularity`, or `-profile apptainer` for local runs.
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

On Biowulf, Nextflow uses Apptainer and checks the shared image library at
`/data/CCBR_Pipeliner/SIFs` before pulling images into your writable cache at
`/data/$USER/nxf_singularity_cache`. Pass `--sif_cache /path/to/cache` to
`mosuite-nxf run` to use a different writable cache with Apptainer or Singularity.
This does not change the shared image library.

To list or pre-cache the workflow images before running an analysis:

```sh
mosuite-nxf cache --dry-run
mosuite-nxf cache --sif-cache /path/to/cache
```

The cache command defaults to the Biowulf profile on Biowulf and Singularity
elsewhere. Pass `--profile apptainer` or `--profile singularity` to choose
explicitly. Nextflow must be on your `PATH`; pulling uncached images also
requires the selected engine. To reuse a custom cache, pass the same directory
to `run --sif_cache`.

Container images are pinned in `conf/containers.config`. To use a different
MOSuite image, override it in a custom config passed with `-c`:

```groovy
params.containers.mosuite = 'nciccbr/mosuite:<tag>'
```

Reports, traces, and provenance are written beneath
`<outputDir>/pipeline_info`. Set `--tracedir` to override that location.

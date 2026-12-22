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

## Use MOSuite in another Nextflow pipeline

Check out a pinned revision of MOSuite-Nextflow locally (for example as a Git
submodule at `vendor/MOSuite-Nextflow`). The include needs the checkout, including
its `modules/` directory, not just the workflow file.

```groovy
include { MOSUITE } from './vendor/MOSuite-Nextflow/workflows/mosuite'
```

In the calling workflow, pass a channel of `[samplesheet, counts]` file pairs
and twelve option lists in step order: `clean_args`, `filter_args`,
`normalize_args`, `batch_args`, `diff_args`, `filter_diff_args`, `heatmap_args`,
`pca_2d_args`, `pca_3d_args`, `volcano_enhanced_args`, `volcano_summary_args`,
and `venn_args`, followed by `moo_properties_output_dir`, the name of the
directory for the exported dataset tables. Use the `MOSUITE` call in the
checkout's `main.nf` as the reference for the fields and their order. The
standalone pipeline's parameter defaults and validation are not imported.

Use `MOSUITE.out.filter_diff_moo` to feed the final `.rds` files into downstream
processes. Earlier steps emit their own `*_moo` channels. The expression heatmap
is emitted as `heatmap_moo` and `heatmap_figures`. The 2D PCA plot is emitted as
`pca_2d_figures`, and its optional interactive version as `pca_2d_html`. The
interactive 3D PCA plot is emitted as `pca_3d_figures`. The enhanced volcano
plots are emitted as `volcano_enhanced_figures` and their data as
`volcano_enhanced_data`. The volcano summary plot is emitted as
`volcano_summary_figures` and its table of significant features as
`volcano_summary_data`. The Venn diagram is emitted as `venn_figures` and its
intersections as `venn_data`. The exported tables of the final dataset are
emitted as the `moo_properties` directory. Figures are emitted separately as
`*_figures` and may be absent. The caller decides which channels to publish.

In the calling pipeline's `nextflow.config`, use
`includeConfig 'vendor/MOSuite-Nextflow/conf/containers.config'` to load the
pinned MOSuite image, or set `params.containers.mosuite` directly. Enable your
container engine in the calling pipeline's configuration.

## Resources and container caches

Limit per-task resources with `--max_cpus`, `--max_memory`, and `--max_time`.
Nextflow's native `resourceLimits` caps requests, including retries:

```sh
mosuite-nxf run --output /path/to/project --mode local -profile test,docker \
    --max_cpus 4 --max_memory '8 GB' --max_time '2 h'
```

On Biowulf, Nextflow uses Apptainer and checks the shared image library at
`/data/CCBR_Pipeliner/SIFs` before pulling images into your writable cache at
`/data/$USER/nxf_singularity_cache`. Pass `--sif-cache /path/to/cache` to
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
to `run --sif-cache`.

Container images are pinned in `conf/containers.config`. To use a different
MOSuite image, override it in a custom config passed with `-c`:

```groovy
params.containers.mosuite = 'nciccbr/mosuite:<tag>'
```

Reports, traces, and provenance are written beneath
`<outputDir>/pipeline_info`. Set `--tracedir` to override that location.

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

The launcher previews the workflow before it runs and resumes completed tasks
by default. Use `--forceall` to disable resume. If you pass `-preview`, the
preview runs locally even with `--mode slurm`.

For your own data, replace `-profile test` with
`--samplesheet /absolute/path/to/metadata.csv --counts /absolute/path/to/counts.csv`.
Keep `-profile docker`, `-profile singularity`, or `-profile apptainer` for
local runs. If you use relative paths for data or config files, they're relative
to the launch directory you initialized.

Nextflow options such as `-profile`, `-params-file`, `-c`, and `-work-dir`
are forwarded unchanged. `--output` controls the launch directory;
`--outputDir` controls published results within it (default: `results`).

## Use MOSuite in another Nextflow pipeline

Check out a pinned revision of MOSuite-Nextflow. For example, you can add it as
a Git submodule at `vendor/MOSuite-Nextflow`. Keep the full checkout, including
`modules/`, so Nextflow can load the workflow and its modules:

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

Use `MOSUITE.out.filter_diff_moo` to pass the final `.rds` files to downstream
processes. Earlier steps have their own `*_moo` channels. Figure channels
(`*_figures`) are separate and may be absent. Choose which channels to publish
in your calling workflow.

| Output                 | Channels                                                                        |
| ---------------------- | ------------------------------------------------------------------------------- |
| Expression heatmap     | `heatmap_moo` (dataset), `heatmap_figures` (plot)                               |
| 2D PCA                 | `pca_2d_figures` (plot), `pca_2d_html` (optional interactive plot)              |
| 3D PCA                 | `pca_3d_figures` (interactive plot)                                             |
| Enhanced volcano plots | `volcano_enhanced_figures` (plots), `volcano_enhanced_data` (plotted values)    |
| Volcano summary        | `volcano_summary_figures` (plot), `volcano_summary_data` (significant features) |
| Venn diagram           | `venn_figures` (plot), `venn_data` (intersections)                              |
| Final dataset tables   | `moo_properties` (directory)                                                    |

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

On FRCE, the launcher selects the FRCE profile and uses Singularity. Nextflow
checks the shared image library at `/mnt/projects/CCBR-Pipelines/SIFs` before
pulling images into your writable cache at
`/scratch/cluster_scratch/$USER/nxf_singularity_cache`. Pass `--sif-cache` to
use a different writable cache.

To list or pre-cache the workflow images before running an analysis:

```sh
mosuite-nxf cache --dry-run
mosuite-nxf cache --sif-cache /path/to/cache
```

The cache command defaults to the Biowulf profile on Biowulf, the FRCE profile
on FRCE, and Singularity elsewhere. Pass `--profile biowulf`, `--profile frce`,
`--profile apptainer`, or `--profile singularity` to choose explicitly. Nextflow
must be on your `PATH`; pulling uncached images also requires the selected
engine. To reuse a custom cache, pass the same directory to `run --sif-cache`.

Container images are pinned in `conf/containers.config`. To use a different
MOSuite image, override it in a custom config passed with `-c`:

```groovy
params.containers.mosuite = 'nciccbr/mosuite:<tag>'
```

Look in `<outputDir>/pipeline_info` for reports, traces, and provenance files.
To save them elsewhere, set `--tracedir`.

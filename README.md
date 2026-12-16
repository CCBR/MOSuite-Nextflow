# MOSuite-Nextflow

Nextflow pipeline for differential multi-omics analysis with [Multi-OmicsSuite](https://github.com/CCBR/MOSuite)

[![build](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/build-nextflow.yml/badge.svg)](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/build-nextflow.yml)
[![docs](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/docs-mkdocs.yml/badge.svg)](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/docs-mkdocs.yml)

See the website for detailed information, documentation, and examples:
<https://ccbr.github.io/MOSuite-Nextflow/>

## Quickstart

Use your preferred installation method or environment modules to provide
Python 3.11 or newer, Nextflow 25.10.4 or newer, and a container engine
such as Docker, Singularity, or Apptainer. Then install the MOSuite CLI:

```sh
git clone https://github.com/CCBR/MOSuite-Nextflow.git
cd MOSuite-Nextflow
python -m pip install .
mosuite-nxf --help
```

Initialize and run MOSuite with test data:

```sh
# initialize the project directory
mosuite-nxf init --output /data/$USER/mosuite-project

# preview the jobs that will run
mosuite-nxf run --output /data/$USER/mosuite-project \
   --mode local -profile test -preview

# run locally with apptainer
mosuite-nxf run --output /data/$USER/mosuite-project \
   --mode local -profile test,apptainer
```

On Biowulf, use `--mode slurm -profile test`; the launcher selects the cluster
profile and loads `nextflow/25.10` automatically and uses Apptainer.

Use `mosuite-nxf cache --dry-run` to list container images without pulling them.
Omit `--dry-run` to cache the images with Apptainer on Biowulf or Singularity
elsewhere. Use `--profile apptainer` with `cache` to select Apptainer locally.

## Help & Contributing

Come across a **bug**? Open an [issue](https://github.com/CCBR/MOSuite-Nextflow/issues) and include a minimal reproducible example.

Have a **question**? Ask it in [discussions](https://github.com/CCBR/MOSuite-Nextflow/discussions).

Want to **contribute** to this project? Check out the [contributing guidelines](https://github.com/CCBR/MOSuite-Nextflow/blob/main/.github/CONTRIBUTING.md).

## References

View the MOSuite R package: <https://github.com/CCBR/MOSuite>

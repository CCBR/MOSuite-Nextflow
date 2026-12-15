# MOSuite-Nextflow

Nextflow pipeline for differential multi-omics analysis with [Multi-OmicsSuite](https://github.com/CCBR/MOSuite)

[![build](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/build-nextflow.yml/badge.svg)](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/build-nextflow.yml)
[![docs](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/docs-mkdocs.yml/badge.svg)](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/docs-mkdocs.yml)

See the website for detailed information, documentation, and examples:
<https://ccbr.github.io/MOSuite-Nextflow/>

## Quickstart

Install [Pixi](https://pixi.sh), then create the environment (Python 3.14
and Nextflow 25.10):

```sh
git clone https://github.com/CCBR/MOSuite-Nextflow.git
cd MOSuite-Nextflow
pixi install
pixi shell
```

Alternatively, install the CLI with `python -m pip install .` and provide
Nextflow 25.10.4 or newer separately. Analysis runs require Docker or
Singularity/Apptainer; Python tests and workflow stubs do not.

View CLI options:

```sh
mosuite-nxf --help
```

Initialize and run MOSuite with test data:

```sh
# initialize the project directory
mosuite-nxf init --output /data/$USER/mosuite-project

# preview the jobs that will run
mosuite-nxf run --output /data/$USER/mosuite-project \
   --mode local -profile test -preview

# launch a run on slurm
mosuite-nxf run --output /data/$USER/mosuite-project \
   --mode slurm -profile test
```

For a local analysis, select a container profile explicitly, for example
`--mode local -profile test,docker`. On Biowulf, the launcher selects the
cluster profile and loads `nextflow/25.10` automatically.

Run the infrastructure checks with Pixi:

```sh
pixi run test
pixi run lint-python
pixi run lint-schema
```

## Help & Contributing

Come across a **bug**? Open an [issue](https://github.com/CCBR/MOSuite-Nextflow/issues) and include a minimal reproducible example.

Have a **question**? Ask it in [discussions](https://github.com/CCBR/MOSuite-Nextflow/discussions).

Want to **contribute** to this project? Check out the [contributing guidelines](https://github.com/CCBR/MOSuite-Nextflow/blob/main/.github/CONTRIBUTING.md).

## References

View the MOSuite R package: <https://github.com/CCBR/MOSuite>

<!-- README.md is generated from README.qmd. Edit the source and run `quarto render README.qmd`. -->

# MOSuite-Nextflow

MOSuite-Nextflow runs differential multi-omics analysis with the
[MOSuite R package](https://github.com/CCBR/MOSuite). Provide a raw feature
count matrix and sample metadata; the workflow produces differential results,
plots, and an R dataset for further analysis.

[![build](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/build-nextflow.yml/badge.svg)](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/build-nextflow.yml)
[![docs](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/docs-quarto.yml/badge.svg)](https://github.com/CCBR/MOSuite-Nextflow/actions/workflows/docs-quarto.yml)

See the website for detailed information, documentation, and examples:
<https://ccbr.github.io/MOSuite-Nextflow/>

## Quickstart

You’ll need Python 3.11 or later, Nextflow 25.10.4 or later, and a container
engine such as Docker, Singularity, or Apptainer. You can install these locally
or load them as environment modules. Install MOSuite-Nextflow from GitHub with
pip (requires Git):

```sh
python -m pip install git+https://github.com/CCBR/MOSuite-Nextflow.git
mosuite-nxf --help
```

Initialize and run the pipeline with test data:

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

On Biowulf, run with `--mode slurm -profile test`. The launcher selects the
Biowulf profile, loads `nextflow/25.10`, and uses Apptainer.

On FRCE, use `--mode slurm -profile test`. The launcher selects the FRCE profile
and uses Singularity with the shared image library.

Use `mosuite-nxf cache --dry-run` to list container images without pulling them.
Omit `--dry-run` to cache the images with Apptainer on Biowulf or Singularity
on FRCE and elsewhere. Use `--profile apptainer` or `--profile singularity`
with `cache` to choose an engine explicitly.

## Help & Contributing

Come across a **bug**? Open an
[issue](https://github.com/CCBR/MOSuite-Nextflow/issues/new/choose) and include
a minimal reproducible example.

Have a **question**? Ask it in
[discussions](https://github.com/CCBR/MOSuite-Nextflow/discussions).

Want to **contribute** to this project? Check out the
[contributing guidelines](https://github.com/CCBR/MOSuite-Nextflow/blob/main/.github/CONTRIBUTING.md).

**General Inquiries and Collaboration:** Please contact the CCBR Pipeliner team
at <CCBR_Pipeliner@mail.nih.gov>.

## References

View the MOSuite R package: <https://github.com/CCBR/MOSuite>

# Getting started

MOSuite-Nextflow starts with a sample metadata table and a count matrix, not
raw sequencing reads. It uses [MOSuite](https://github.com/CCBR/MOSuite) to
clean, filter, and normalize counts, correct for batch effects, run differential
analysis, and filter the results.

## Prerequisites

To run the pipeline, you'll need:

- Python 3.11 or newer for the `mosuite-nxf` command.
- Nextflow 25.10.4 or newer to run the workflow.
- A container engine of your choice, such as Docker, Singularity, or Apptainer,
  to run the analysis. Previews and stub runs don't need a container engine.

You can use a package manager, an existing environment, or modules from your
cluster. Make sure the commands are on your `PATH` when you run the pipeline.
On Biowulf, the launcher loads `nextflow/25.10` and selects the Biowulf profile
for you.

## Install the MOSuite CLI

To install with pip from a Git checkout:

```sh
git clone https://github.com/CCBR/MOSuite-Nextflow.git
cd MOSuite-Nextflow
python -m pip install .
mosuite-nxf --help
```

The package includes the workflow, parameter schema, modules, and configuration
files. Initial installation and Nextflow plugin downloads require internet access.

## Initialize a project

```sh
mosuite-nxf init --output /path/to/project
```

`mosuite-nxf init` copies `nextflow.config`, `conf/`, and `assets/` into the
launch directory and creates `log/`. Use a separate directory for each project.
See [Running the pipeline](run.md) for analysis and infrastructure-test examples.

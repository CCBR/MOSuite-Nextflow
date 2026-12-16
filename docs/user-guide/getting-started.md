# Getting started

MOSuite-Nextflow performs count cleaning, filtering, normalization, batch
correction, differential analysis, and differential-result filtering with
[MOSuite](https://github.com/CCBR/MOSuite). It accepts a sample metadata table
and a count matrix rather than raw sequencing reads.

## Prerequisites

Use whichever installation method works for you, including a package manager,
an existing environment, or modules provided by your computing cluster:

- Python 3.11 or newer for the `mosuite-nxf` command.
- Nextflow 25.10.4 or newer to run the workflow.
- A container engine of your choice, such as Docker, Singularity, or Apptainer,
  to run the analysis. Previews and stub runs don't need a container engine.

Make sure the commands are available on your `PATH` when you run the pipeline.
On Biowulf, the launcher loads `nextflow/25.10` and selects the Biowulf
profile automatically.

## Install the MOSuite CLI

For example, to install from a Git checkout with pip:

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

This copies `nextflow.config`, `conf/`, and `assets/` into the launch directory
and creates `log/`. Initialize separate directories for independent projects.
See [Running the pipeline](run.md) for analysis and infrastructure-test examples.

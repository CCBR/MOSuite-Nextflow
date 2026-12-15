# Getting started

MOSuite-Nextflow performs count cleaning, filtering, normalization, batch
correction, differential analysis, and differential-result filtering with
[MOSuite](https://github.com/CCBR/MOSuite). It accepts a sample metadata table
and a count matrix rather than raw sequencing reads.

## Install with Pixi

Install [Pixi](https://pixi.sh), then:

```sh
git clone https://github.com/CCBR/MOSuite-Nextflow.git
cd MOSuite-Nextflow
pixi install
pixi shell
mosuite-nxf --help
```

The Pixi environment provides Python 3.14 and Nextflow 25.10 on Linux x86-64 and
Apple Silicon macOS. Initial installation and Nextflow plugin downloads require
internet access.

Alternatively, use Python 3.11 or newer to run `python -m pip install .`
and install Nextflow 25.10.4 or newer separately. The installed package includes
the workflow, parameter schema, modules, and configuration files.

Analysis tasks use the pinned MOSuite container. Install Docker or
Singularity/Apptainer; on Biowulf, the launcher loads `nextflow/25.10`
and selects the Biowulf profile automatically.

## Initialize a project

```sh
mosuite-nxf init --output /path/to/project
```

This copies `nextflow.config`, `conf/`, and `assets/` into the launch directory
and creates `log/`. Initialize separate directories for independent projects.
See [Running the pipeline](run.md) for analysis and infrastructure-test examples.

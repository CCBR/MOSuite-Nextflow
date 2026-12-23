## MOSuite-nxf development version

### API-breaking changes

- Use `--sif-cache` instead of `--sif_cache` with `mosuite-nxf cache`. (#33, @kelly-sovacool)
- The MOSuite R package container image is now set with `params.containers.mosuite` in `conf/containers.config`, replacing `params.container`. (#18, @kelly-sovacool)

### New features

- Plot a clustered sample correlation heatmap with configurable count type, annotations, and image dimensions. (#36, @kelly-sovacool)
- Configure count processing, differential analysis, and plots with named parameters, including sample and feature identifiers. (#36, @kelly-sovacool)
- Discover counts and sample metadata CSV files from an input directory. (#36, @kelly-sovacool)
- Export filtered counts, sample metadata, and differential results as CSV files alongside the dataset objects. (#36, @kelly-sovacool)
- Follow the user guide to run the MOSuite R package's NIDAP training dataset and learn how to run individual modules. (#36, @kelly-sovacool)
- Run MOSuite-Nextflow on FRCE with Singularity and use `--sif-cache` to override the writable image cache. (#34, @kelly-sovacool)
- Export the sample metadata, feature annotation, counts, and analyses of the final dataset to a `moo-properties` directory. (#29, @kelly-sovacool)
- Use the volcano summary table to draw a Venn diagram of significant features shared across contrasts. (#28, @kelly-sovacool)
- Plot a volcano summary of all contrasts and save a table of the significant features in each contrast. (#27, @kelly-sovacool)
- Save an enhanced volcano plot for each contrast after differential filtering. (#26, @kelly-sovacool)
- Plot an interactive 3D PCA of the filtered counts after normalization. (#25, @kelly-sovacool)
- Plot a 2D PCA of the filtered counts after normalization, with an optional interactive HTML version. (#24, @kelly-sovacool)
- Run MOSuite-Nextflow with MOSuite R package v0.5.1 and native Linux ARM64 and AMD64 container support. (#23, @kelly-sovacool)
- Add an expression heatmap of the most variable genes using normalized counts by default. (#16, @kelly-sovacool)
- Run the pipeline with Apptainer by default on Biowulf or with `-profile apptainer` locally. (#18, @kelly-sovacool)
- List or pre-cache workflow images with `mosuite-nxf cache` and select a writable cache for runs with `--sif-cache`. (#18, @kelly-sovacool)
- Use Pixi to manage Python, Nextflow, nf-test, and docs environments, and align resource limits and output publishing with current CCBR Nextflow pipelines. (#18, @kelly-sovacool)
- Add nf-test pipeline and module stub tests. (#18, @kelly-sovacool)
- Add a pipeline parameters page generated from `nextflow_schema.json` and versioned documentation. (#18, @kelly-sovacool)

## MOSuite-nxf v0.1.0

This is the first release of MOSuite-nxf 🎉

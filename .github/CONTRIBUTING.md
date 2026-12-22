# Contributing to MOSuite-Nextflow

Open an [issue](https://github.com/CCBR/MOSuite-Nextflow/issues/new/choose) to
report a bug or discuss a proposed change. If you're working on an existing
issue, leave a comment so others know.

## Set up a checkout

Clone the repository if you have write access. Otherwise,
[fork it](https://github.com/CCBR/MOSuite-Nextflow/fork) and clone your fork.
Create a branch for your change.

```sh
git clone https://github.com/CCBR/MOSuite-Nextflow.git
cd MOSuite-Nextflow
git switch -c my-change
```

For code changes, [Pixi](https://pixi.sh) manages Python, Nextflow, and the test
and lint tools. From the repository root, run:

```sh
pixi install
pixi run pre-commit install
```

## Check code and workflow changes

```sh
pixi run test
pixi run nf-test
pixi run lint-python
pixi run lint-schema
```

The pytest suite covers the CLI, packaging, and Nextflow configuration.
`nf-test` covers modules and workflow behavior, including stub output
publication. These checks do not need a container engine. If a change affects
analysis results, also run the `test` profile with a container engine and
inspect the results.

## Check documentation changes

Edit the Quarto sources in `docs/`. Update `nextflow_schema.json` for changes to
the generated pipeline parameter reference.

```sh
pixi run -e docs docs-render
pixi run -e docs docs-preview
```

Pull requests also build a `website-html` preview artifact in the `docs`
workflow.

## Open a pull request

Commit with a [Conventional Commit](https://www.conventionalcommits.org/)
message, push your branch, and open a
[pull request](https://github.com/CCBR/MOSuite-Nextflow/compare) against `main`.
Describe what changed and how you checked it, and link any related issue.
For changes to pipeline behavior, update `CHANGELOG.md`.

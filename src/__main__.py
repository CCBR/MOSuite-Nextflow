"""
Entrypoint for the MOSuite-nxf CLI.
"""

import os
import pathlib

import ccbr_tools.pipeline.nextflow
import ccbr_tools.pipeline.util
import ccbr_tools.pkg_util
import cffconvert.cli.cli
import click


def repo_base(*paths: str) -> pathlib.Path:
    """Locate files in the source checkout or installed pipeline."""
    basedir = pathlib.Path(__file__).absolute().parent.parent
    return basedir.joinpath(*paths)


def print_citation_flag(ctx, param, value) -> None:
    """Print the citation for the eager global citation flag."""
    if not value or ctx.resilient_parsing:
        return
    ccbr_tools.pkg_util.print_citation(
        citation_file=repo_base("CITATION.cff"), output_format="bibtex"
    )
    ctx.exit()


@click.group(
    cls=ccbr_tools.pkg_util.CustomClickGroup,
    context_settings={"help_option_names": ["-h", "--help"]},
)
@click.version_option(
    ccbr_tools.pkg_util.get_version(repo_base=repo_base),
    "-v",
    "--version",
    is_flag=True,
)
@click.option(
    "-c",
    "--citation",
    callback=print_citation_flag,
    is_eager=True,
    is_flag=True,
    expose_value=False,
    help="Print the citation in bibtex format and exit.",
)
def cli() -> None:
    """MOSuite-nxf: differential multi-omics analysis in Nextflow.

    docs: https://ccbr.github.io/MOSuite-Nextflow

    For more options, run:
    mosuite-nxf [command] --help"""


help_msg_extra = """
\b
Nextflow options:
-profile <profile>    Nextflow profile to use (e.g. test)
-params-file <file>   Nextflow params file to use (e.g. assets/params.yml)
-preview              Preview the processes that will run without executing them

\b
EXAMPLES:
Execute with slurm:
  mosuite-nxf run --output path/to/outdir --mode slurm
Preview the processes that will run:
  mosuite-nxf run --output path/to/outdir --mode local -preview
Add nextflow args (anything supported by `nextflow run`):
  mosuite-nxf run --output path/to/outdir --mode slurm -profile test
  mosuite-nxf run --output path/to/outdir --mode slurm -profile test -params-file assets/params.yml
"""


@click.command(
    epilog=help_msg_extra,
    context_settings={
        "help_option_names": ["-h", "--help"],
        "ignore_unknown_options": True,
    },
)
@click.option(
    "--main",
    "main_path",
    help="Path to the mosuite-nxf main.nf file or the GitHub repo (CCBR/MOSuite-Nextflow). Defaults to the version installed in the $PATH.",
    type=str,
    default=repo_base("main.nf"),
    show_default=True,
    hidden=True,
)
@click.option(
    "--output",
    help="Output directory path for mosuite-nxf init & run. Equivalent to Nextflow launchDir. Defaults to your current working directory.",
    type=click.Path(file_okay=False, dir_okay=True, writable=True),
    default=lambda: str(pathlib.Path.cwd()),
    show_default=False,
)
@click.option(
    "--mode",
    "_mode",
    help="Run mode (slurm, local)",
    type=click.Choice(["slurm", "local"]),
    default="slurm",
    show_default=True,
)
@click.option(
    "--forceall",
    "-F",
    "force_all",
    help="Force all processes to run (i.e. do not use nextflow -resume)",
    is_flag=True,
    default=False,
    show_default=True,
)
@click.argument("nextflow_args", nargs=-1)
def run(
    main_path: str,
    output: str,
    _mode: str,
    force_all: bool,
    nextflow_args: tuple[str, ...],
) -> None:
    """
    Run the workflow

    Note: you must first run `mosuite-nxf init --output <output_dir>` to initialize
    the output directory.

    docs: https://ccbr.github.io/MOSuite-Nextflow
    """
    if main_path != "CCBR/MOSuite-Nextflow":
        if not os.path.isfile(main_path):
            raise click.BadParameter(
                f"Path to the mosuite-nxf main.nf file not found: {main_path}",
                param_hint="--main",
            )
        main_path = str(pathlib.Path(main_path).resolve())
    output_dir = pathlib.Path(output).expanduser().resolve()
    if not (output_dir / "nextflow.config").is_file():
        raise click.ClickException(
            f"output directory not initialized: {output_dir}. Hint: you must initialize the output directory with `mosuite-nxf init --output {output_dir}`"
        )
    ccbr_tools.pipeline.nextflow.run(
        nextfile_path=main_path,
        mode=_mode,
        force_all=force_all,
        pipeline_name="MOSuite-nxf",
        nextflow_args=nextflow_args,
        hpc_modules="nextflow/25.10",
        hpc_memory="2G",
        cwd=output_dir,
    )


@click.command()
@click.option(
    "--output",
    help="Output directory path for mosuite-nxf init & run. Equivalent to Nextflow launchDir. Defaults to your current working directory.",
    type=click.Path(file_okay=False, dir_okay=True, writable=True),
    default=lambda: str(pathlib.Path.cwd()),
    show_default=False,
)
def init(output: str) -> None:
    """Initialize the working directory by copying the system default config files"""
    output_dir = pathlib.Path(output).expanduser().resolve()
    ccbr_tools.pkg_util.msg_box(f"Initializing MOSuite-nxf in {output_dir}")
    (output_dir / "log/").mkdir(parents=True, exist_ok=True)
    paths = ("nextflow.config", "conf/", "assets/")
    ccbr_tools.pipeline.util.copy_config(paths, repo_base=repo_base, outdir=output_dir)


@click.command()
@click.argument(
    "citation_file",
    type=click.Path(exists=True),
    required=True,
    default=repo_base("CITATION.cff"),
)
@click.option(
    "--output-format",
    "-f",
    default="bibtex",
    help="Output format for the citation",
    type=cffconvert.cli.cli.options["outputformat"]["type"],
)
def cite(citation_file: str, output_format: str) -> None:
    """
    Print the citation in the desired format

    citation_file : Path to a file in Citation File Format (CFF) [default: the MOSuite-nxf citation]
    """
    ccbr_tools.pkg_util.print_citation(
        citation_file=citation_file, output_format=output_format
    )


cli.add_command(run)
cli.add_command(init)
cli.add_command(cite)


def main() -> None:
    """Run the command-line interface."""
    cli(prog_name="mosuite-nxf")


if __name__ == "__main__":
    main()

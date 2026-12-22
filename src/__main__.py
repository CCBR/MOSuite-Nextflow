"""
Entrypoint for the MOSuite-nxf CLI.
"""

import pathlib

import ccbr_tools.pipeline.nextflow
import ccbr_tools.pkg_util
import cffconvert.cli.cli
import click
from ccbr_tools.pipeline.hpc import get_hpc


def repo_base(*paths: str) -> pathlib.Path:
    """Locate files in the source checkout or installed pipeline."""
    basedir = pathlib.Path(__file__).absolute().parent.parent
    return basedir.joinpath(*paths)


MANIFEST = ccbr_tools.pipeline.nextflow.get_manifest(repo_base("nextflow.config"))
PIPELINE_REPO = MANIFEST["name"]
OUTPUT_HELP = (
    "Output directory for init and run (Nextflow launchDir). "
    "Defaults to your current working directory."
)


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
    help=f"{MANIFEST['description']}.\n\n"
    f"docs: {MANIFEST['homePage']}\n\n"
    "Run a command with --help for more options.",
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
    """Group the MOSuite commands."""


help_msg_extra = """
\b
Nextflow options:
-profile <profile>    Nextflow profile to use (e.g. test)
-params-file <file>   Nextflow params file to use (e.g. assets/params.yml)
-preview              Preview the processes that will run without executing them

\b
EXAMPLES:
Execute with slurm:
  {command} --output path/to/outdir --mode slurm
Preview the processes that will run:
  {command} --output path/to/outdir --mode local -preview
Add nextflow args (anything supported by `nextflow run`):
  {command} --output path/to/outdir --mode slurm -profile test
  {command} --output path/to/outdir --mode slurm -profile test -params-file assets/params.yml
"""


class RunCommand(click.Command):
    """Render examples with the command name used for this invocation."""

    def format_epilog(self, ctx: click.Context, formatter: click.HelpFormatter) -> None:
        """Render the run examples in the help epilog."""
        formatter.write_paragraph()
        formatter.write_text(help_msg_extra.format(command=ctx.command_path))


@click.command(
    cls=RunCommand,
    context_settings={
        "help_option_names": ["-h", "--help"],
        "ignore_unknown_options": True,
    },
)
@click.option(
    "--main",
    "main_path",
    help=f"Path to main.nf or the pipeline repository ({PIPELINE_REPO}). Defaults to the installed workflow.",
    type=str,
    default=repo_base("main.nf"),
    show_default=True,
    hidden=True,
)
@click.option(
    "--output",
    help=OUTPUT_HELP,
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
    if main_path != PIPELINE_REPO:
        if not pathlib.Path(main_path).is_file():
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
    help=OUTPUT_HELP,
    type=click.Path(file_okay=False, dir_okay=True, writable=True),
    default=lambda: str(pathlib.Path.cwd()),
    show_default=False,
)
def init(output: str) -> None:
    """Initialize the working directory by copying the system default config files"""
    output_dir = pathlib.Path(output).expanduser().resolve()
    ccbr_tools.pipeline.nextflow.init(
        output_dir, repo_base=repo_base, pipeline_name="MOSuite-nxf"
    )


@click.command()
@click.option(
    "--profile",
    type=click.Choice(["biowulf", "frce", "apptainer", "singularity"]),
    help="Container profile. Defaults to biowulf on Biowulf, frce on FRCE, and singularity elsewhere.",
)
@click.option(
    "--sif-cache",
    type=click.Path(file_okay=False, path_type=pathlib.Path),
    help="Writable image cache directory. Defaults to the selected profile's cache.",
)
@click.option(
    "--dry-run", "--dry_run", is_flag=True, help="List images without pulling them."
)
def cache(profile: str | None, sif_cache: pathlib.Path | None, dry_run: bool) -> None:
    """Cache the installed workflow's container images."""
    if profile is None:
        cluster = get_hpc()
        profile = (
            cluster.name
            if cluster and cluster.name in {"biowulf", "frce"}
            else "singularity"
        )
    try:
        images = ccbr_tools.pipeline.nextflow.cache_images(
            nextfile_path=repo_base("main.nf"),
            profile=profile,
            destination=sif_cache,
            dry_run=dry_run,
        )
    except (OSError, RuntimeError) as error:
        raise click.ClickException(f"Container caching failed: {error}") from error
    for image in images:
        click.echo(image)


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
cli.add_command(cache)
cli.add_command(cite)


def main(prog_name: str = "mosuite-nxf") -> None:
    """Run the command-line interface."""
    cli(prog_name=prog_name)


if __name__ == "__main__":
    main()

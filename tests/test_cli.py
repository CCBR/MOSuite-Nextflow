"""Regression tests for source and installed CLI entrypoints."""

import json
import os
import pathlib
import subprocess
import sys
from types import SimpleNamespace

import pytest
from click.testing import CliRunner

from src.__main__ import cli

REPO = pathlib.Path(__file__).resolve().parents[1]


@pytest.mark.parametrize(
    ("args", "expected"),
    [
        (["--help"], "Nextflow pipeline for differential multi-omics analysis"),
        (["--version"], "mosuite-nxf, version "),
        (["--citation"], "@misc{"),
        (["run", "--help"], "mosuite-nxf run [OPTIONS]"),
        (["init", "--help"], "mosuite-nxf init [OPTIONS]"),
        (["cache", "--help"], "mosuite-nxf cache [OPTIONS]"),
        (["cite", "--help"], "mosuite-nxf cite [OPTIONS]"),
    ],
)
def test_source_entrypoint(tmp_path, args, expected):
    """The checkout launcher works outside the repository."""
    result = subprocess.run(
        [str(REPO / "bin/mosuite-nxf"), *args],
        cwd=tmp_path,
        capture_output=True,
        text=True,
        check=True,
    )
    assert expected in result.stdout


def test_run_help_uses_invoked_name():
    """Use the same name in run examples and the usage line."""
    result = CliRunner().invoke(cli, ["run", "--help"], prog_name="custom-launcher")
    assert result.exit_code == 0, result.output
    assert "custom-launcher run --output path/to/outdir" in result.output


def test_cache_reports_failure(fake_nextflow, monkeypatch):
    """Expose errors from the Nextflow inspection instead of printing image paths."""
    monkeypatch.chdir(fake_nextflow)
    monkeypatch.setenv("TEST_NEXTFLOW_EXIT", "17")
    result = CliRunner().invoke(cli, ["cache", "--profile", "apptainer", "--dry-run"])
    assert result.exit_code != 0
    assert "Container caching failed: Nextflow inspection failed" in result.output


@pytest.mark.parametrize(
    ("args", "cluster"),
    [
        (["cache", "--dry-run"], SimpleNamespace(name="frce")),
        (["cache", "--profile", "frce", "--dry-run"], None),
    ],
)
def test_cache_supports_frce(monkeypatch, args, cluster):
    """Select FRCE automatically or allow it as an explicit container profile."""
    calls = {}

    def cache_images(nextfile_path, **kwargs):
        calls.update(kwargs)
        return ["nciccbr/mosuite:v0.5.1"]

    monkeypatch.setattr("src.__main__.get_hpc", lambda: cluster)
    monkeypatch.setattr(
        "src.__main__.ccbr_tools.pipeline.nextflow.cache_images", cache_images
    )
    result = CliRunner().invoke(cli, args)

    assert result.exit_code == 0, result.output
    assert result.output == "nciccbr/mosuite:v0.5.1\n"
    assert calls["profile"] == "frce"


def test_import_does_not_execute_cli():
    """Importing the CLI must not parse the host program's arguments or exit."""
    result = subprocess.run(
        [sys.executable, "-c", "import src.__main__; print('imported')"],
        cwd=REPO,
        capture_output=True,
        text=True,
        check=True,
    )
    assert result.stdout == "imported\n"


def test_init_default_directory(tmp_path, monkeypatch):
    """Resolve the default output directory at invocation, not import time."""
    monkeypatch.chdir(tmp_path)
    result = CliRunner().invoke(cli, ["init"])
    assert result.exit_code == 0, result.output
    assert (tmp_path / "nextflow.config").is_file()
    assert (tmp_path / "conf/ci_stub.config").is_file()
    assert (tmp_path / "log").is_dir()


@pytest.fixture
def fake_nextflow(tmp_path, monkeypatch):
    """Record exact argument boundaries and launch directory."""
    launch_dir = tmp_path / "output with spaces"
    launch_dir.mkdir()
    (launch_dir / "nextflow.config").touch()
    executable = tmp_path / "nextflow"
    executable.write_text(
        f"#!{sys.executable}\n"
        "import json, os, sys\n"
        "with open('nextflow_calls.jsonl', 'a') as calls:\n"
        "    calls.write(json.dumps(sys.argv[1:]) + '\\n')\n"
        "sys.exit(int(os.environ.get('TEST_NEXTFLOW_EXIT', '0')))\n"
    )
    executable.chmod(0o755)
    monkeypatch.setenv("PATH", f"{tmp_path}{os.pathsep}{os.environ['PATH']}")
    monkeypatch.setattr("ccbr_tools.pipeline.nextflow.get_hpc", lambda: None)
    return launch_dir


@pytest.mark.parametrize("force_all", [False, True], ids=["resume", "forceall"])
def test_preview_forwarding(fake_nextflow, tmp_path, force_all):
    """Forward Nextflow flags intact and resolve main before changing directory."""
    main = tmp_path / "custom main.nf"
    main.touch()
    cwd = pathlib.Path.cwd()
    args = [
        "run",
        "--main",
        os.path.relpath(main),
        "--output",
        str(fake_nextflow),
        "--mode",
        "local",
        "-preview",
        "-profile",
        "test",
        "-params-file",
        "params with spaces.yml",
    ]
    if force_all:
        args.append("--forceall")
    result = CliRunner().invoke(cli, args)
    assert result.exit_code == 0, result.output
    calls = [
        json.loads(line)
        for line in (fake_nextflow / "nextflow_calls.jsonl").read_text().splitlines()
    ]
    assert len(calls) == 1
    assert calls[0][:2] == ["run", str(main)]
    assert "-preview" in calls[0]
    assert calls[0][calls[0].index("-profile") + 1] == "test"
    assert calls[0][calls[0].index("-params-file") + 1] == "params with spaces.yml"
    assert ("-resume" in calls[0]) is not force_all
    assert pathlib.Path.cwd() == cwd


def test_nextflow_failure_is_propagated(fake_nextflow, monkeypatch):
    """A failing Nextflow invocation must not appear successful."""
    cwd = pathlib.Path.cwd()
    monkeypatch.setenv("TEST_NEXTFLOW_EXIT", "17")
    result = CliRunner().invoke(
        cli, ["run", "--output", str(fake_nextflow), "--mode", "local", "-preview"]
    )
    assert result.exit_code != 0
    assert isinstance(result.exception, subprocess.CalledProcessError)
    assert result.exception.returncode == 17
    assert pathlib.Path.cwd() == cwd


@pytest.mark.parametrize(
    ("args", "expected"),
    [
        (["--mode", "invalid"], "Invalid value for '--mode'"),
        (["--main", "missing.nf"], "main.nf file not found"),
        ([], "must initialize the output directory"),
    ],
)
def test_invalid_run(tmp_path, args, expected):
    """Report invalid modes, missing workflows, and uninitialized outputs."""
    result = CliRunner().invoke(cli, ["run", "--output", str(tmp_path), *args])
    assert result.exit_code != 0
    assert expected in result.output

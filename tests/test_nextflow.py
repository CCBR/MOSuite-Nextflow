"""Exercise the complete stub workflow and native resource limits."""

import csv
import os
import pathlib
import shlex
import shutil
import subprocess

import pytest
from click.testing import CliRunner

from src.__main__ import cli

REPO = pathlib.Path(__file__).resolve().parents[1]
pytestmark = pytest.mark.skipif(
    shutil.which("nextflow") is None,
    reason="Nextflow is not on PATH; use pixi run test",
)


def test_workflow_stub(tmp_path):
    """Run all eight processes without R or containers, enforcing resource caps."""
    runner = CliRunner()
    result = runner.invoke(cli, ["init", "--output", str(tmp_path)])
    assert result.exit_code == 0, result.output
    limits = tmp_path / "limits.config"
    limits.write_text(
        "process { cpus = 4; memory = '2 GB'; time = '4 h' }\n"
        "trace.fields = 'task_id,process,status,cpus,memory,time'\n"
        "trace.raw = true\n"
    )
    result = runner.invoke(
        cli,
        [
            "run",
            "--output",
            str(tmp_path),
            "--mode",
            "local",
            "-profile",
            "ci_stub",
            "-stub-run",
            "-c",
            str(limits),
            "--max_cpus",
            "1",
            "--max_memory",
            "1 GB",
            "--max_time",
            "1 min",
        ],
    )
    assert result.exit_code == 0, result.output
    expected = {
        "create_multiomicdataset_from_files": "moo.rds",
        "clean_raw_counts": "moo_clean.rds",
        "filter_counts": "moo_filter.rds",
        "normalize_counts": "moo_norm.rds",
        "batch_correct_counts": "moo_batch.rds",
        "diff_counts": "moo_diff.rds",
        "filter_diff": "moo_filter_diff.rds",
        "plot_expr_heatmap": "moo_plot_expr_heatmap.rds",
    }
    for process, filename in expected.items():
        assert (tmp_path / "results/test" / process / filename).is_file()
    assert (
        tmp_path / "results/test/clean_raw_counts/figures/clean/histogram.png"
    ).is_file()
    assert (
        tmp_path / "results/test/plot_expr_heatmap/figures/heatmap/expr_heatmap.png"
    ).is_file()
    log = (tmp_path / ".nextflow.log").read_text()
    assert "Execution complete -- Goodbye" in log
    assert "succeededCount=8" in log
    for script in (tmp_path / "work").glob("*/*/.command.run"):
        text = script.read_text()
        assert "docker run" not in text
        assert "singularity exec" not in text
        assert "apptainer exec" not in text
    info = tmp_path / "results/test/pipeline_info"
    assert list(info.glob("execution_report_*.html"))
    completed = []
    for trace in info.glob("execution_trace_*.txt"):
        with trace.open() as handle:
            completed.extend(csv.DictReader(handle, delimiter="\t"))
    assert len(completed) == 8
    assert all(row["status"] == "COMPLETED" for row in completed)
    assert all(int(row["cpus"]) == 1 for row in completed)
    assert all(int(row["memory"]) == 1024**3 for row in completed)
    assert all(int(row["time"]) == 60_000 for row in completed)
    assert (info / "bco.json").is_file()
    assert (info / "dag.html").is_file()


@pytest.mark.skipif(
    os.getenv("MOSUITE_RUN_REAL") != "1",
    reason="Requires local MOSuite and the remote test dataset",
)
def test_workflow_heatmap(tmp_path):
    """Verify that the non-stub workflow publishes a PNG, not a placeholder."""
    subprocess.run(
        ["nextflow", "run", str(REPO / "main.nf"), "-profile", "test"],
        cwd=tmp_path,
        check=True,
    )
    output = tmp_path / "results/test/plot_expr_heatmap"
    assert (output / "moo_plot_expr_heatmap.rds").stat().st_size > 0
    with (output / "figures/heatmap/expr_heatmap.png").open("rb") as image:
        assert image.read(8) == b"\x89PNG\r\n\x1a\n"


@pytest.mark.parametrize("engine", ["docker", "singularity", "apptainer"])
def test_container_profile(tmp_path, engine):
    """Select only the requested container engine with the test dataset."""
    result = subprocess.run(
        ["nextflow", "config", str(REPO), "-profile", f"test,{engine}", "-flat"],
        cwd=tmp_path,
        capture_output=True,
        text=True,
        check=True,
    )
    for name in ("docker", "singularity", "apptainer"):
        enabled = "true" if name == engine else "false"
        assert f"{name}.enabled = {enabled}" in result.stdout
    if engine != "docker":
        assert f"{engine}.autoMounts = true" in result.stdout


@pytest.mark.parametrize("profile", ["apptainer", "singularity"])
def test_cache_images(tmp_path, monkeypatch, profile):
    """List the unique image and resolve it from the requested writable cache."""
    monkeypatch.chdir(tmp_path)
    runner = CliRunner()
    result = runner.invoke(cli, ["cache", "--profile", profile, "--dry-run"])
    assert result.exit_code == 0, result.output
    (reference,) = result.output.splitlines()
    assert reference.startswith("nciccbr/mosuite:")

    cache_dir = tmp_path / "custom cache"
    cache_dir.mkdir()
    image = cache_dir / (reference.replace("/", "-").replace(":", "-") + ".img")
    image.touch()
    result = runner.invoke(
        cli, ["cache", "--profile", profile, "--sif-cache", str(cache_dir)]
    )
    assert result.exit_code == 0, result.output
    assert shlex.split(result.output.strip()) == [str(image.resolve())]


def test_biowulf_config(tmp_path, monkeypatch):
    """Use Apptainer with shared images, a writable cache, and node-local scratch."""
    monkeypatch.setenv("USER", "test-user")
    result = subprocess.run(
        ["nextflow", "config", str(REPO), "-profile", "biowulf,slurm", "-flat"],
        cwd=tmp_path,
        capture_output=True,
        text=True,
        check=True,
    )
    config = result.stdout
    assert "apptainer.enabled = true" in config
    assert "singularity.enabled = false" in config
    assert "docker.enabled = false" in config
    assert "apptainer.libraryDir = '/data/CCBR_Pipeliner/SIFs'" in config
    assert "apptainer.cacheDir = '/data/test-user/nxf_singularity_cache'" in config
    assert "apptainer.pullTimeout = '20 min'" in config
    assert "process.scratch = '/lscratch/$SLURM_JOB_ID'" in config
    assert "process.resourceLimits" in config

"""Exercise the complete stub workflow and native resource limits."""

import csv
import pathlib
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
    """Run all seven processes without R or containers, enforcing resource caps."""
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
    }
    for process, filename in expected.items():
        assert (tmp_path / "results/test" / process / filename).is_file()
    assert (
        tmp_path / "results/test/clean_raw_counts/figures/clean/histogram.png"
    ).is_file()
    log = (tmp_path / ".nextflow.log").read_text()
    assert "Execution complete -- Goodbye" in log
    assert "succeededCount=7" in log
    for script in (tmp_path / "work").glob("*/*/.command.run"):
        text = script.read_text()
        assert "docker run" not in text
        assert "singularity exec" not in text
    info = tmp_path / "results/test/pipeline_info"
    assert list(info.glob("execution_report_*.html"))
    completed = []
    for trace in info.glob("execution_trace_*.txt"):
        with trace.open() as handle:
            completed.extend(csv.DictReader(handle, delimiter="\t"))
    assert len(completed) == 7
    assert all(row["status"] == "COMPLETED" for row in completed)
    assert all(int(row["cpus"]) == 1 for row in completed)
    assert all(int(row["memory"]) == 1024**3 for row in completed)
    assert all(int(row["time"]) == 60_000 for row in completed)
    assert (info / "bco.json").is_file()
    assert (info / "dag.html").is_file()


def test_biowulf_config(tmp_path):
    """Use the shared CCBR image cache and node-local scratch on Biowulf."""
    result = subprocess.run(
        ["nextflow", "config", str(REPO), "-profile", "biowulf,slurm", "-flat"],
        cwd=tmp_path,
        capture_output=True,
        text=True,
        check=True,
    )
    config = result.stdout
    assert "singularity.cacheDir = '/data/CCBR_Pipeliner/SIFs'" in config
    assert "env.SINGULARITY_CACHEDIR = '/data/CCBR_Pipeliner/SIFs'" in config
    assert "process.scratch = '/lscratch/$SLURM_JOB_ID'" in config
    assert "process.resourceLimits" in config

"""Exercise Nextflow profile resolution and the container cache CLI."""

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


@pytest.mark.parametrize("profile", ["ci_stub", "docker", "singularity", "apptainer"])
def test_container_profile(tmp_path, profile):
    """Disable containers for stubs or select only the requested engine."""
    profiles = profile if profile == "ci_stub" else f"test,{profile}"
    result = subprocess.run(
        ["nextflow", "config", str(REPO), "-profile", profiles, "-flat"],
        cwd=tmp_path,
        capture_output=True,
        text=True,
        check=True,
    )
    for name in ("docker", "singularity", "apptainer"):
        enabled = "true" if name == profile else "false"
        assert f"{name}.enabled = {enabled}" in result.stdout
    if profile in ("singularity", "apptainer"):
        assert f"{profile}.autoMounts = true" in result.stdout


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


def test_frce_config(tmp_path, monkeypatch):
    """Use Singularity with shared images and a per-user writable cache."""
    monkeypatch.setenv("USER", "test-user")
    result = subprocess.run(
        ["nextflow", "config", str(REPO), "-profile", "frce,slurm", "-flat"],
        cwd=tmp_path,
        capture_output=True,
        text=True,
        check=True,
    )
    config = result.stdout
    assert "singularity.enabled = true" in config
    assert "apptainer.enabled = false" in config
    assert "singularity.autoMounts = true" in config
    assert "singularity.libraryDir = '/mnt/projects/CCBR-Pipelines/SIFs'" in config
    assert (
        "singularity.cacheDir = '/scratch/cluster_scratch/test-user/nxf_singularity_cache'"
        in config
    )
    assert "process.stageInMode = 'symlink'" in config
    assert "process.stageOutMode = 'rsync'" in config
    assert "process.cache = 'lenient'" in config

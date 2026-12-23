"""Verify that source distributions build an independently usable wheel."""

import os
import pathlib
import subprocess
import sys
import zipfile

REPO = pathlib.Path(__file__).resolve().parents[1]


def test_built_distribution(tmp_path):
    """Install the sdist-built wheel and initialize its bundled workflow."""
    dist = tmp_path / "dist"
    subprocess.run(
        [sys.executable, "-m", "build", "--no-isolation", "--outdir", str(dist)],
        cwd=REPO,
        capture_output=True,
        text=True,
        check=True,
    )
    wheel = next(dist.glob("*.whl"))
    with zipfile.ZipFile(wheel) as archive:
        bundled = set(archive.namelist())
    assert not any(
        name.startswith(("mosuite_nxf/multiOmicsSuite/", "mosuite_nxf/.pixi/"))
        for name in bundled
    )
    for path in [
        "main.nf",
        "workflows/mosuite.nf",
        "nextflow.config",
        "nextflow_schema.json",
        "CITATION.cff",
        "VERSION",
        "conf/base.config",
        "tests/data/counts.csv",
        "modules/local/mosuite/filter_diff/main.nf",
        "modules/local/mosuite/filter_diff/templates/filter_diff.R",
        "modules/local/mosuite/plot_corr_heatmap/templates/plot_corr_heatmap.R",
    ]:
        assert f"mosuite_nxf/{path}" in bundled
    site = tmp_path / "site"
    subprocess.run(
        [
            sys.executable,
            "-m",
            "pip",
            "install",
            "--no-deps",
            "--target",
            str(site),
            str(wheel),
        ],
        capture_output=True,
        text=True,
        check=True,
    )
    env = dict(os.environ, PYTHONPATH=str(site))
    output = tmp_path / "launch"
    result = subprocess.run(
        [
            sys.executable,
            "-c",
            "from mosuite_nxf.src.__main__ import main; main()",
            "init",
            "--output",
            str(output),
        ],
        cwd=tmp_path,
        env=env,
        capture_output=True,
        text=True,
        check=True,
    )
    assert "Initializing MOSuite-nxf" in result.stdout + result.stderr
    assert (output / "nextflow.config").is_file()
    assert (output / "conf/ci_stub.config").is_file()

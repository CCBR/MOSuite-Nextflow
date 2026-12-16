#!/usr/bin/env python
"""Run the MOSuite CLI from a source checkout without installing the package."""

import os
import re
import sys

# add script directory to the path to allow the CLI to work out-of-the-box
# without the need to install it via pip first
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, SCRIPT_DIR)
from src.__main__ import main

if (
    __name__ == "__main__"
):  # this block is adapted from the executable file created by `pip install`
    sys.argv[0] = re.sub(r"(-script\.pyw|\.exe)?$", "", sys.argv[0])
    sys.exit(main(prog_name=os.environ.pop("CCBR_PIPELINE_PROG", "mosuite-nxf")))

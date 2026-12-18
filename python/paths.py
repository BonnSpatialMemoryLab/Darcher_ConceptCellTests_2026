"""
Repository-relative paths; the Python counterpart of matlab/setup_paths.m.

Because the package is installed in editable mode (`pip install -e .`), this
file stays inside the repository, so the paths below resolve to the user's
clone regardless of the current working directory.

    from cctests.paths import CONFIGS, EXAMPLE_RESPONSES, RESULTS
"""
import os
from pathlib import Path

PACKAGE_ROOT      = Path(__file__).resolve().parent   # <repo>/python
REPO_ROOT         = PACKAGE_ROOT.parent               # <repo>
DATA_ROOT         = Path(os.environ.get("CONCEPTCELL_DATA", REPO_ROOT))  # local override

CONFIGS           = PACKAGE_ROOT / "configs"          # YAML parameter files for each test
EXAMPLE_RESPONSES = REPO_ROOT / "example_responses" # bundled example simulated responses
RESULTS           = REPO_ROOT / "results"             # output folder (git-ignored)

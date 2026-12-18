# Darcher_ConceptCellTests_2026

![badge](https://shieldcn.dev/badge/paper%20|-doi:%20XXX-abcde3.svg)
[![badge](https://shieldcn.dev/badge/response%20generator%20|-code-73683B.svg)](https://github.com/a-darcher/response_generator)
[![badge](https://shieldcn.dev/badge/response%20generator%20|-live%20demo-50492A.svg)](https://alanadarcher.com/response_generator/)

All code associated with **[A comparative study of statistical tests for detecting stimulus-responsive neurons]()**, including:
* functions for the response detection tests evaluated in the paper, 
* dataloaders for the simulated responses, and
* figure generation code. 

The response simulator is available in a separate repo [here](https://github.com/a-darcher/response_generator), with a live generation demo [here](https://alanadarcher.com/response_generator/). 

Response detection tests are implemented in both MATLAB and Python, aside from the ZETA test. 

Check out the Quick Start Guide for usage instructions, including how to download and configure the ZETA test version used for our evaluations. 



## Quick Start Guide

### 1. Clone this repository locally:

```git clone git@github.com:BonnSpatialMemoryLab/Darcher_ConceptCellTests_2026.git```

### 2. Set-up the ZETA test: 

#### MATLAB: 

This repository uses the MATLAB implementation of the ZETA-test by J. Montijn
([Herseninstituut/zetatest](https://github.com/Herseninstituut/zetatest)), commit
[`a7fe2b0`](https://github.com/Herseninstituut/zetatest/tree/a7fe2b0f0982fd9072e336b1eb92228e52e3d665)
(2025-12-06).

 To get this exact version, run the following from the repository root:

```bash
git clone https://github.com/Herseninstituut/zetatest.git matlab/zetatest
git -C matlab/zetatest checkout a7fe2b0f0982fd9072e336b1eb92228e52e3d665
```

If you don't use git, you can download the same version as a zip archive and extract it:

```bash
curl -L -o zetatest.zip https://github.com/Herseninstituut/zetatest/archive/a7fe2b0f0982fd9072e336b1eb92228e52e3d665.zip
unzip zetatest.zip && mv zetatest-a7fe2b0f0982fd9072e336b1eb92228e52e3d665 matlab/zetatest && rm zetatest.zip
```

#### Python:

The Python implementation uses `zetapy`
([JorritMontijn/zetapy](https://github.com/JorritMontijn/zetapy)), version
[`3.2.3`](https://pypi.org/project/zetapy/3.2.3/) from PyPI.

All Python dependencies, including `zetapy`, can be installed together using the project's conda environment in [`environment.yml`](environment.yml). From the repository root, run:

```bash
conda env create -f environment.yml
conda activate concept-cell-tests
```

This also installs the code in `python/` as an editable package named `cctests`, so it can be imported from any working directory:

```python
from cctests.statistical_tests import binwise_permutation_test
from cctests.paths import EXAMPLE_RESPONSES, CONFIGS, RESULTS
```

To install into an existing environment instead, run from the repository root:

```bash
pip install zetapy==3.2.3
pip install -e .
```

To use the environment in Jupyter (e.g. for `python/apply_statistical_test_to_simulated_data.ipynb`),
register it as a kernel:

```bash
python -m ipykernel install --user --name concept-cell-tests
```

### 3. Run the suite of tests on a set of example simulated responses: 

#### MATLAB: 

In MATLAB, run:
```
matlab/apply_statistical_tests_to_simulated_data.m
```

#### Python: 

Open the following Jupyter Notebook and run the included cells:

```
python/apply_statistical_test_to_simulated_data.ipynb
```

---

## Repo Overview: 

```
Darcher_ConceptCellTests_2026/
├── environment.yml                                                 # yaml file to create the conda env
├── pyproject.toml                                                  # allows installing python env
├── example_responses/                                              # example simulated responses
├── matlab/
│   ├── apply_statistical_tests_to_simulated_data.m                 # matlab tests on example responses
│   ├── statistical_tests/                                          # matlab implementation of response detection tests 
│   ├── functions/                                                  # data loading and plotting helpers
│   └── figures/                                                    # functions for creating paper figures
└── python/
    ├── apply_statistical_test_to_simulated_data.ipynb              # python tests on example responses
    ├── statistical_tests/                                          # python implementation of response detection tests
    ├── configs/                                                    # config parameter files for each test
    ├── utils/                                                      # helper functions for response tests
    ├── config.py                                                   # loads test parameters from configs/
    ├── paths.py                                                    # repo-relative paths (configs, example data, results)
    └── dataloader.py                                               # loads simulated responses
```
"""
Code for handling configuration files and setting paramaters for response detection tests.

This module defines the YAML-backed configuration schema used by response
analysis tests, along with a `Parameters` class that adds cached, derived
binning quantities such as segment bin edges, bin centers, and baseline/stimulus
bin masks.

Author: Alana Darcher
Date: 30 April 2026

Example
-------
Load multiple test configurations from YAML files and convert them into
`Parameters` objects:

    from dataclasses import asdict
    from cctests.config import load_response_config, Parameters
    from cctests.paths import CONFIGS

    test_list = [
        "binwise_permutation_test",
        "binwise_signed_rank",
        "binwise_rank_sum",
        "paired_permutation_test",
        "median_number_of_spikes_test",
    ]

    param_dict = {}
    for key in test_list:
        config_path = CONFIGS / f"{key}.yaml"
        cfg = load_response_config(config_path)
        param_dict[key] = Parameters(**asdict(cfg))

"""
from typing import Literal
from dataclasses import dataclass, asdict

import yaml
import numpy as np

from functools import cached_property
from .utils.binning_perm import get_bin_edges, get_bin_centers, get_mask_baseline_or_stimulus_bin, get_mask_baseline_bins, get_mask_stimulus_bins

Correction = Literal["simes", "none"]
Test = Literal["binwise_permutation_test", "binwise_rank_sum", "binwise_signed_rank"]

@dataclass(frozen=True)
class ResponseConfig:
    ## time params

    segment_min_time: float
    segment_max_time: float

    baseline_T_on: float
    baseline_T_off: float
    stimulus_T_on: float
    
    stimulus_T_off: float

    stimulus_window_of_interest_on: float
    stimulus_window_of_interest_off: float
    
    bin_width: float
    dt: float

    ## analysis params
    
    # general - used in all but median_spike_count test and zeta test
    # correction: Correction
    test_name: Test = "binwise_permutation_test"
    alpha: float =  0.05
    
    # surrogate specific
    num_permutations: int = 1001
    num_smooth_bins: int = 5

    # median spike count specific
    mean_std_threshold: int = 5
    median_spike_number_minimum: int = 2

    # zeta test specific
    max_duration: int = 1

    debug: bool = False
    #seed: int = 101

def load_response_config(yaml_path: str) -> ResponseConfig:
    """
    Load a ResponseConfig from a YAML file.
    """
    with open(yaml_path, "r") as f:
        data = yaml.safe_load(f)

    if not isinstance(data, dict):
        raise ValueError("YAML file must contain a top-level mapping")

    try:
        return ResponseConfig(**data)
    except TypeError as e:
        print(yaml_path)
        raise TypeError(
            f"Invalid or missing fields in ResponseConfig YAML: {e}"
        ) from e
    
@dataclass(frozen=True)
class Parameters(ResponseConfig):
    @cached_property
    def segment_bin_edges(self) -> np.array:
        return get_bin_edges(self.segment_min_time, self.segment_max_time, self.bin_width)
    
    @cached_property
    def segment_bin_centers(self) -> np.array:
        return get_bin_centers(self.segment_bin_edges)

    @cached_property
    def mask_baseline_or_stimulus_bin(self) -> np.array:
        return get_mask_baseline_or_stimulus_bin(self.segment_bin_centers, self.baseline_T_on, self.stimulus_T_off)
    
    @cached_property
    def bin_centers_of_interest(self) -> np.array:
        return self.segment_bin_centers[self.mask_baseline_or_stimulus_bin]

    @cached_property
    def mask_baseline_bins(self) -> np.array:
        return get_mask_baseline_bins(self.bin_centers_of_interest, self.baseline_T_on, self.baseline_T_off)
    
    @cached_property
    def mask_stimulus_bins(self) -> np.array:
        return get_mask_stimulus_bins(self.bin_centers_of_interest, self.stimulus_window_of_interest_on, self.stimulus_window_of_interest_off)

    
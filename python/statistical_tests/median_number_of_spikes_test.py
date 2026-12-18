"""
Median spike-count response detection test.

Compares the median number of stimulus-period spikes against a baseline-derived threshold. 
A response is detected only when the median stimulus spike count exceeds both the baseline
mean-plus-standard-deviation threshold and the configured minimum spike count.

Author: Alana Darcher
Date: 30 April 2026

Functions
---------
runner(params, spike_times, is_stimulus_trial)
    Run the median spike-count response detection test and return a boolean
    response decision.
"""

import numpy as np

def runner(params, spike_times, is_stimulus_trial):
    """
    Run the median spike-count response detection test.

    Baseline spike counts are computed for all trials. Stimulus spike counts are
    computed for stimulus trials only, and their median is compared against a
    baseline threshold defined as the mean baseline spike count plus a configured
    number of baseline standard deviations.

    Parameters
    ----------
    params : Parameters
        Analysis parameters containing baseline timing, stimulus timing, and
        spike-count thresholds.
    spike_times : np.ndarray
        Trial-by-trial spike times. Each row corresponds to one trial.
    is_stimulus_trial : np.ndarray
        Boolean mask indicating which trials are stimulus trials.

    Returns
    -------
    bool
        `True` if the median stimulus spike count exceeds both configured
        response thresholds; otherwise `False`.
    """
    # loop through baselines
    baseline_spike_number = np.zeros(len(spike_times))
    for i_trial in range(0, len(spike_times)):
        baseline_spikes = (spike_times[i_trial] >= params.baseline_T_on) & (spike_times[i_trial] < params.baseline_T_off) 
        baseline_spike_number[i_trial] = sum(baseline_spikes)

    # compute mean and std of baseline spike number
    mean_baseline_spike_number = np.mean(baseline_spike_number)
    std_baseline_spike_number = np.std(baseline_spike_number, ddof=1) # matches matlab std calculation (divides by n-1)

    ## median stimulus spike number

    spike_times_stimulus_trials = spike_times[is_stimulus_trial == 1]

    # loop through stimulus-presentation periods
    stimulus_spike_number = np.zeros(len(spike_times_stimulus_trials))
    for i_trial in range(0, len(spike_times_stimulus_trials)):
        stimulus_spikes = (spike_times_stimulus_trials[i_trial] >= params.stimulus_T_on) & (spike_times_stimulus_trials[i_trial] < params.stimulus_T_off) 
        stimulus_spike_number[i_trial] = sum(stimulus_spikes)

    # compute median stimulus spike number
    median_stimulus_spike_number = np.median(stimulus_spike_number)

    ## compute minimum median spike threshold
    # mean baseline spike number + n standard deviations 
    minimum_number_of_spikes = mean_baseline_spike_number + params.mean_std_threshold * std_baseline_spike_number
    
    test_decision = (median_stimulus_spike_number > minimum_number_of_spikes) & (median_stimulus_spike_number >= params.median_spike_number_minimum)

    return test_decision
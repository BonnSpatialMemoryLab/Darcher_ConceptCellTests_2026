"""
binning.py

Purpose : 

Inputs  : FR                  - firing rates (trials x bins)
          is_stimulus_trial   - n x 1 logical index for stimulus-presentation trials
          params              - dict with test settings including
              is_baseline_bin - index for baseline bins within baseline and stimulus firing rate matrix
              is_response_bin - index for response bins within baseline and stimulus firing rate matrix
              
Outputs : t_max               - maximum t-value
          t_min               - minimum t-value

Author  : Alana Darcher
Created : 2026
"""


import numpy as np

def get_bin_edges(segment_min_time, segment_max_time, bin_width):
    # round - prevents floating point edges that change behavior of spikes equal to an edge value
    return np.round(np.arange(segment_min_time, segment_max_time + bin_width, bin_width), 12)

def get_bin_centers(bin_edges):
    return np.convolve(bin_edges, np.ones(2) / 2, mode="valid")

def get_mask_baseline_or_stimulus_bin(bin_centers, baseline_T_on, stimulus_T_off):
    return (bin_centers >= baseline_T_on) & (bin_centers <= stimulus_T_off)

def get_bins_of_interest_centers(bin_centers, mask_centers_of_interest):
    return bin_centers[mask_centers_of_interest]

def get_mask_baseline_bins(bin_centers_complete, baseline_T_on, baseline_T_off):
    return (bin_centers_complete >= baseline_T_on) & (bin_centers_complete <= baseline_T_off)

def get_mask_stimulus_bins(bin_centers_complete, stimulus_window_of_interest_on, stimulus_window_of_interest_off):
    return (bin_centers_complete >= stimulus_window_of_interest_on) & (bin_centers_complete <= stimulus_window_of_interest_off)

def bin_spikes_to_hertz(spike_times, bin_edges, bin_width):
    counts = np.array([np.histogram(trial, bins=bin_edges)[0] for trial in spike_times])
    FR = counts / bin_width
    return FR
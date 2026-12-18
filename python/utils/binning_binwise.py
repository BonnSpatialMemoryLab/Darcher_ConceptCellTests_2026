"""
Utility functions for binwise signed rank and rank sum 
response detection tests. 

Author: Alana Darcher
Date: 30 April 2026

"""

import numpy as np

EMPTY = np.array([])

def times_to_histogram(timelist, bins):
    """
    convert a list of spiketrains to a histogram.
    Note: bins must contain the rightmost edge, too.
    
    creates an array of size (length timelist, nr. of bins)
    - row-wise/axis 0: event
    - column-wise/axis 1: binned spike times 
    
    """
    ret = np.zeros((len(timelist), len(bins) - 1), int)
    for i_time, time in enumerate(timelist):
        ret[i_time, :] = np.histogram(time, bins)[0]

    return ret

def interleaved_bins_fmormann(spike_times, event_times, params):
    """
    produce interleaved bins for activity from one stimulus
    """
    offset = (params.stimulus_T_off - params.stimulus_T_on) / 20
    bins_0 = np.linspace(params.stimulus_T_on, params.stimulus_T_off, 11)
    bins_1 = np.linspace(params.stimulus_T_on + offset, params.stimulus_T_off - offset, 10)

    hist_0 = times_to_histogram(spike_times, bins_0)
    hist_1 = times_to_histogram(spike_times, bins_1)

    interleaved = np.zeros((len(event_times), len(bins_0) + len(bins_1) - 2),
                           int)

    interleaved[:, ::2] = hist_0   # places each value of hist_0 as every other value of interleaved 
    interleaved[:, 1::2] = hist_1

    return interleaved, bins_0, bins_1
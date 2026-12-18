"""
Zeta test.

Author: Alana Darcher
Date: 30 April 2026

Functions
---------
runner(params, spike_times, is_stimulus_trial, seed=None)
    Run the zeta test.
"""
import numpy as np
from scipy import stats

from zetapy import zetatest

def runner(params, spike_times, is_stimulus_trial, seed=None):
    np.random.seed(seed) # set the random state for zeta test, version didn't accept seed state as param/arg

    n_spikes = sum([np.sum((x > params.stimulus_T_on ) & (x < params.stimulus_T_off)) 
                    for x, is_stim in zip(spike_times, is_stimulus_trial) if is_stim])
    if n_spikes < 3:
        p_value = 1
        h = False
        return p_value, h

    spike_times_zeta = []
    event_times_zeta = []
    for i_trial, spikes in enumerate(spike_times[is_stimulus_trial]):
        trial_offset = i_trial * (params.segment_max_time - params.segment_min_time)
        spike_times_zeta.append(spikes + trial_offset)
        event_times_zeta.append(params.stimulus_T_on + trial_offset)

    spike_times_zeta = np.concatenate(spike_times_zeta, axis=None)    

    out = zetatest(spike_times_zeta, 
                   np.array(event_times_zeta, dtype=float), 
                                dblUseMaxDur=params.max_duration, 
                                intResampNum=params.num_permutations,
                                boolPlot=False, 
                                dblJitterSize=1.0, 
                                tplRestrictRange=(params.stimulus_T_on, params.stimulus_T_off),
                                boolStitch=False,
                                boolDirectQuantile=True,
                                )

    return out[0], out[0] < params.alpha
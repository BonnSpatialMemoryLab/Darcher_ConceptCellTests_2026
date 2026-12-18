"""
Binwise rank-sum response detection test.

Author: Alana Darcher
Date: 30 April 2026

Functions
---------
runner(params, spike_times, is_stimulus_trial)
    Run the binwise rank-sum response detection test and return the minimum
    corrected p-value.
"""
import numpy as np
from scipy.stats import mannwhitneyu

from ..utils.binning_binwise import interleaved_bins_fmormann

def runner(params, spike_times, is_stimulus_trial):
    """
    Run a binwise Mann-Whitney U test comparing stimulus bins to baseline.

    Baseline firing rates are computed for all trials using the configured
    baseline window. Stimulus-period spike counts are computed for stimulus
    trials only using interleaved bins, scaled to firing rates, and compared
    bin-by-bin against the baseline firing-rate distribution.

    Parameters
    ----------
    params : Parameters
        Analysis parameters containing baseline timing, stimulus timing, and
        binning settings.
    spike_times : np.ndarray
        Trial-by-trial spike times. Each row corresponds to one trial.
    is_stimulus_trial : np.ndarray
        Boolean mask indicating which trials are stimulus trials.

    Returns
    -------
    float
        Minimum Simes-corrected p-value across stimulus bins after masking for
        increased firing only.
    """
    # Calculate baseline including supplementary trials
    baseline_firing_rates = np.zeros(len(spike_times))
    n_trials = spike_times.shape[0]
    for i_trial in range(0, n_trials):
        baseline_spikes = (spike_times[i_trial] >= params.baseline_T_on) & (spike_times[i_trial] < params.baseline_T_off) # restrict each trial to baseline period
        baseline_count = sum(baseline_spikes) 
        baseline_firing_rates[i_trial] = baseline_count / (params.baseline_T_off - params.baseline_T_on) # produce Hz 

    # restrict to non-supplementary trials
    spike_times_stimulus = spike_times[is_stimulus_trial]

    # dummy event onset variable for interleave function    
    event_times = np.zeros(spike_times_stimulus.shape)

    # interleaved spike counts for the stimulus period, not scales
    interleaved, bins_0, bins_1 = interleaved_bins_fmormann(spike_times_stimulus,
                                                            event_times, params)
    
    # scale the interleaved bin values to Hertz        
    duration_bin = (bins_0[1] - bins_0[0]) # 0.1 s
    interleaved_scaled = (interleaved * (params.stimulus_T_off - params.stimulus_T_on)) / duration_bin # 1 s

    # set up fill variables
    n_bins = interleaved_scaled.shape[1]
    pvals = np.ones(n_bins)
    directions = np.zeros(n_bins, dtype=int) # int - to index the sorted versions after processing

    for i in range(n_bins):
        stimulus_bin = interleaved_scaled[:, i]
        try:
            _, pval = mannwhitneyu(stimulus_bin, baseline_firing_rates, method="auto", use_continuity=True)

            directions[i] = np.sign(np.median(stimulus_bin) - np.median(baseline_firing_rates))
        except ValueError as error:
            raise error

        pvals[i] = pval

    # convert directions to bool
    directions = directions > 0 # increase only
    
    ind_sort = np.argsort(pvals, kind="stable") # indices for sorting the pvalues
    sorted_pvals = pvals[ind_sort].copy() # sort the pvalues
    
    sorted_pvals *= n_bins / np.arange(1, n_bins + 1) # apply the simes correction to the pvalues
    
    sorted_directions = directions[ind_sort] # sort the directions according to the pvalue order
    sorted_pvals[~sorted_directions] = 1 # apply the direction mask to the sorted pvalues
    
    return sorted_pvals.min()
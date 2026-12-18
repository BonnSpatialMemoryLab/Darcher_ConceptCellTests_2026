"""
Binwise signed-rank response detection test.

This module compares each interleaved stimulus-period bin against the baseline
period using a paired Wilcoxon signed-rank test. P-values are Simes-corrected
across bins, and only bins with increased stimulus firing relative to baseline
are considered significant.

Author: Alana Darcher
Date: 30 April 2026

Functions
---------
runner(params, spike_times, is_stimulus_trial)
    Run the binwise signed-rank response detection test and return the minimum
    corrected p-value.
"""
import numpy as np
from scipy.stats import wilcoxon, norm, rankdata

from ..utils.binning_binwise import interleaved_bins_fmormann, times_to_histogram

def signrank_pvalue(x, y):
    """
    Two-sided wilcoxon signed-rank p-value.
    scipy's exact method doesn't replicate MATLAB's directly.
    """
    # subtract
    d = np.asarray(x, float) - np.asarray(y, float)

    # drop zeros
    d = d[~np.isnan(d) & (d != 0)]

    n = d.size
    if n == 0:
        return 1.0

    # rank
    ranks = rankdata(np.abs(d)) # average , still add to n(n+1)/2
    w_pos = ranks[d > 0].sum() # sum of ranks that belong to positive differences
    w_neg = ranks.sum() - w_pos # leftover sum, beloning to the neg differences
    w = min(w_pos, w_neg) # doesn't matter which side

    # exact distribution
    if n <= 15: # 15 is matlab convention
        # handle possible half-ranks from the averaging
        doubled = np.rint(2 * ranks).astype(int)
        counts = np.zeros(doubled.sum() + 1)
        counts[0] = 1 # before checking data, only possible sum is 0. 
        for r in doubled:
            counts[r:] = counts[r:] + counts[:-r]
        return min(1.0, 2 * counts[: int(np.floor(2 * w + 1e-9)) + 1].sum() / 2 ** n)

    sigma = np.sqrt((ranks ** 2).sum() / 4)  # includes the tie adjustment
    return min(1.0, 2 * norm.cdf((w - n * (n + 1) / 4) / sigma))


def runner(params, spike_times, is_stimulus_trial):
    """
    Run a binwise Wilcoxon signed-rank response detection test.

    Supplementary trials are removed before testing. 
    Stimulus-period spike counts are computed for each interleaved bin, 
    scaled to firing rates, and compared against each trial's baseline firing rate 
    using a paired Wilcoxon signed-rank test.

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

    # remove the supplementary trials
    spike_times = spike_times[is_stimulus_trial]

    # length of the baseline period (1s)
    duration_baseline = params.baseline_T_off - params.baseline_T_on
    
    # dummy variable for event_times to work with interleaving function
    event_times = np.zeros(spike_times.shape)

    # create interleaved bins, iterate through spike_times and bin each trial accordingly
    interleaved, bins_0, bins_1 = interleaved_bins_fmormann(spike_times,
                                                            event_times, params)
    
    # scale the interleaved bin values to Hertz        
    duration_bin = (bins_0[1] - bins_0[0]) # 0.1 s
    interleaved = interleaved / duration_bin # 1 s
    
    # bin the baseline times directly to Hertz
    baseline_bin = [params.baseline_T_on, params.baseline_T_off]
    #baseline_hist = times_to_histogram(spike_times, baseline_bin) # leaving for legacy -- this would count spikes at the 0 mark in both baseline & response.
    baseline_hist = np.array([np.sum((trial >= params.baseline_T_on) & (trial < params.baseline_T_off)) 
                              for trial in spike_times])
    # unnecessary, but does nothing.
    duration_baseline_bin = baseline_bin[1] - baseline_bin[0]
    baseline_hist = baseline_hist.ravel() / duration_baseline_bin

    # set up fill variables
    n_bins = interleaved.shape[1]
    pvals = np.ones(n_bins)
    directions = np.zeros(n_bins, dtype=int)

    for i in range(n_bins):
        stimulus_bin = interleaved[:, i] # binned and scaled spiking activity for a given bin i
        try:
            if (baseline_hist - stimulus_bin).any():
                    #_, pval = wilcoxon(stimulus_bin, baseline_hist)
                pval = signrank_pvalue(stimulus_bin, baseline_hist)
 
            if not (baseline_hist - stimulus_bin).any():
                pval = 1
            
            # direction calculationg
            diffs = stimulus_bin - baseline_hist
            pos = sum(diffs > 0)
            neg = sum(diffs < 0)
            directions[i] = np.sign(pos - neg)
            
        except ValueError as error:
            raise error

        pvals[i] = pval

    # convert directions to bool
    directions = directions > 0 # increase only

    ind_sort = np.argsort(pvals, kind="stable") # indicies for sorting the pvalues - stable matches matlab sort
    sorted_pvals = pvals[ind_sort].copy()
    
    sorted_pvals *= n_bins / np.arange(1, n_bins + 1)
    
    sorted_directions = directions[ind_sort].astype(bool)
    sorted_pvals[~sorted_directions] = 1
    
    return sorted_pvals.min()
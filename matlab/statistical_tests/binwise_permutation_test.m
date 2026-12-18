function [pValue, tValue, tSur, direction] = binwise_permutation_test(spikeTimes, isStimulusTrial, params)
% binwise_permutation_test performs a binwise t-test on stimulus-locked spike times
% and compares the empirical maximum t-value with surrogate maximum t-values.
%
% Input:    spikeTimes                  - n x 1 cell array with spike times
%                                         during all trials (including stimulus-presentation trials
%                                         and baseline trials)
%           isStimulusTrial             - n x 1 logical index for stimulus-presentation trials
%           params                      - structure with test settings including
%               randomSeed              - random seed for reproducibility
%               numberOfSurrogates      - number of surrogates for permutation test
%               segmentBinEdges         - bin edges of the entire segment in seconds
%                                         (for correct smoothing, the entire segment needs to
%                                         be larger than the baseline and stimulus time window)
%               isBaselineOrStimulusBin - index for baseline and stimulus bins within the entire segment
%               smoothingWindow         - number of bins for smoothing (moving mean)
%               binDuration             - stimulus bin duration in seconds
%               isBaselineBin           - index for baseline bins within baseline and stimulus firing rate map
%               isResponseBin           - index for response bins within baseline and stimulus firing rate map
%
% Output:   pValue                      - p-values
%               rightTail               - p-value for right-tailed test
%               leftTail                - p-value for left-tailed test
%               bothTails               - p-value for two-tailed test
%           tValue                      - empirical t-value
%               rightTail               - t-value for right-tailed test
%               leftTail                - t-value for left-tailed test
%           tSur                        - surrogate t-values
%               rightTail               - surrogate t-values for right-tailed test
%               leftTail                - surrogate t-values for left-tailed test
%           direction                   - positive (1) or negative (-1) response;
%                                         noise-driven if test is not significant
%
% Tim Guth, 2026

%% firing rate map

% compute firing rates per trial and per bin
counts                                  = zeros(size(spikeTimes, 1), numel(params.segmentBinEdges) - 1);
for iTrial = 1:size(spikeTimes, 1)
    counts(iTrial, :)                       = histcounts(spikeTimes{iTrial, :}, params.segmentBinEdges);
end
FR                                      = counts / params.binDuration;

% smooth firing rate
smFR                                    = smoothdata(FR, 2, 'movmean', params.smoothingWindow);

% cut firing rate window to time window of interest
smFR                                    = smFR(:, params.isBaselineOrStimulusBin);

% firing rate during stimulus trials
stimulusTrialFR                         = smFR(isStimulusTrial, :);

%% empirical t-value test

% compute t-value
tValue                                  = struct();
[tValue.rightTail, tValue.leftTail]     = compute_extreme_tvalues(smFR, isStimulusTrial, params);

% guard against silent units
if isnan(tValue.rightTail) || isnan(tValue.leftTail)
    pValue.rightTail                        = 1;
    pValue.leftTail                         = 1;
    pValue.bothTails                        = 1;
    tSur.rightTail                          = NaN(1, params.numberOfSurrogates);
    tSur.leftTail                           = NaN(1, params.numberOfSurrogates);
    direction                               = 0;
    return;
end

%% permutation test

% number of baseline and stimulus bins
numberOfBaselineAndStimulusBins         = sum(params.isBaselineOrStimulusBin);

% fix random seed
rng(params.randomSeed);

% loop through surrogates
tSur                                    = struct();
tSur.rightTail                          = NaN(1, params.numberOfSurrogates);
tSur.leftTail                           = NaN(1, params.numberOfSurrogates);
for iSur = 1:params.numberOfSurrogates

    % values for random shifts of each cue period
    randShifts                                          = randi(numberOfBaselineAndStimulusBins, [sum(isStimulusTrial), 1]);

    % compute new bin indices
    binIdx                                              = mod((0:numberOfBaselineAndStimulusBins - 1) - randShifts, numberOfBaselineAndStimulusBins) + 1;

    % stimulus indices for all bins
    stimIdx                                             = repmat((1:sum(isStimulusTrial))', 1, numberOfBaselineAndStimulusBins);

    % extract shifted values
    surStimulusTrialSmFR                                = stimulusTrialFR(sub2ind([sum(isStimulusTrial), numberOfBaselineAndStimulusBins], stimIdx, binIdx));

    % surrogate firing rates
    surSmFR                                             = smFR;
    surSmFR(isStimulusTrial, :)                         = surStimulusTrialSmFR;

    % compute surrogate test statistic
    [tSur.rightTail(1, iSur), tSur.leftTail(1, iSur)]   = compute_extreme_tvalues(surSmFR, isStimulusTrial, params);
end

% compute p-values
pValue.rightTail                = (1 + sum(tValue.rightTail <= tSur.rightTail)) / (params.numberOfSurrogates + 1);
pValue.leftTail                 = (1 + sum(tValue.leftTail >= tSur.leftTail)) / (params.numberOfSurrogates + 1);

% assign t-values
if pValue.rightTail <= pValue.leftTail
    pOneTail                        = pValue.rightTail;
    direction                       = 1;
else
    pOneTail                        = pValue.leftTail;
    direction                       = -1;
end
pValue.bothTails                = min(2 * pOneTail, 1);

end
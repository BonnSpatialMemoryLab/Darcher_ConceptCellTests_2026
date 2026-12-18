function [pValue, tValue, tSur, direction] = paired_permutation_test(spikeTimes, isStimulusTrial, params)
% paired_permutation_test performs a t-test on firing rates during stimulus presentation
% and firing rates during baseline and compares the empirical t-value with t-values
% from label-shuffling permutations.
%
% Input:    spikeTimes                  - n x 1 cell array with spike times
%                                         during all trials (including stimulus-presentation trials
%                                         and baseline trials)
%           isStimulusTrial             - n x 1 logical index for stimulus-presentation trials
%           params                      - structure with test settings including
%               numberOfSurrogates      - number of surrogates for permutation test
%               baselineStart           - baseline start time in seconds
%               baselineEnd             - baseline end time in seconds
%               stimulusStart           - stimulus start time in seconds
%               stimulusEnd             - stimulus end time in seconds
%
% Output:   pValue                      - p-values
%               rightTail               - p-value for right-tailed test
%               leftTail                - p-value for left-tailed test
%               bothTails               - p-value for two-tailed test
%           tValue                      - empirical t-value
%           tSur                        - surrogate t-values
%           direction                   - positive (1) or negative (-1) response;
%                                         noise-driven if test is not significant
%
% Tim Guth, 2025

%% baseline and stimulus firing rates

% loop through trials
spikeTimesStimulusTrials            = spikeTimes(isStimulusTrial);
baselineFiringRates                 = NaN(size(spikeTimesStimulusTrials));
stimulusFiringRates                 = NaN(size(spikeTimesStimulusTrials));
for iTrial = 1:numel(spikeTimesStimulusTrials)

    % mean baseline firing rate
    baselineCount                       = sum(spikeTimesStimulusTrials{iTrial, 1} >= params.baselineStart & spikeTimesStimulusTrials{iTrial, 1} < params.baselineEnd);
    baselineFiringRates(iTrial, 1)      = baselineCount / (params.baselineEnd - params.baselineStart);

    % mean stimulus firing rate
    stimulusCount                       = sum(spikeTimesStimulusTrials{iTrial, 1} >= params.stimulusStart & spikeTimesStimulusTrials{iTrial, 1} < params.stimulusEnd);
    stimulusFiringRates(iTrial, 1)      = stimulusCount / (params.stimulusEnd - params.stimulusStart);
end

%% empirical t-test

% t-test
[~,~,~, stats]                      = ttest(stimulusFiringRates, baselineFiringRates);

% t-value
tValue                              = stats.tstat;

% guard against silent units
if isnan(tValue)
    pValue.rightTail                    = 1;
    pValue.leftTail                     = 1;
    pValue.bothTails                    = 1;
    tSur                                = NaN(1, params.numberOfSurrogates);
    direction                           = 0;
    return;
end

%% permutation test

% fix random seed
rng(params.randomSeed);

% define assignment to the surrogate samples
randFlip                            = rand(size(stimulusFiringRates, 1), params.numberOfSurrogates) >= 0.5;

% loop through surrogates
tSur                                = NaN(1, params.numberOfSurrogates);
for iSur = 1:params.numberOfSurrogates
 
    % randomly flip or keep the observations between the samples
    surStimulusFiringRates                      = stimulusFiringRates;
    surStimulusFiringRates(randFlip(:, iSur))   = baselineFiringRates(randFlip(:, iSur));
    surBaselineFiringRates                      = baselineFiringRates;
    surBaselineFiringRates(randFlip(:, iSur))   = stimulusFiringRates(randFlip(:, iSur));
    
    % perform t-test
    [~, ~, ~, surStats]                         = ttest(surStimulusFiringRates, surBaselineFiringRates);
    
    % surrogate t-statistic
    tSur(1, iSur)                               = surStats.tstat;
end

% compute p-value
pValue.rightTail                = (1 + sum(tValue <= tSur)) / (params.numberOfSurrogates + 1);
pValue.leftTail                 = (1 + sum(tValue >= tSur)) / (params.numberOfSurrogates + 1);
if pValue.rightTail <= pValue.leftTail
    pOneTail                        = pValue.rightTail;
    direction                       = 1;
else
    pOneTail                        = pValue.leftTail;
    direction                       = -1;
end
pValue.bothTails                    = min(2 * pOneTail, 1);

end

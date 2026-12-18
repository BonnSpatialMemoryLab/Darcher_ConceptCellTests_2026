function [tMax, tMin] = compute_extreme_tvalues(FR, isStimulusTrial, params)
% compute_extreme_tvalues tests all stimulus bins versus baseline
% and computes the highest and lowest t-value.
%
% Input:    FR                          - firing rates (trials x bins)
%           isStimulusTrial             - n x 1 logical index for stimulus-presentation trials
%           params                      - structure with test settings including
%               isBaselineBin           - index for baseline bins within baseline and stimulus firing rate matrix
%               isResponseBin           - index for response bins within baseline and stimulus firing rate matrix
%
% Output:   tMax                        - maximum t-value
%           tMin                        - minimum t-value
%
% Tim Guth, 2026

% baseline and stimulus firing rates
baselineFiringRate      = FR(:, params.isBaselineBin);
meanBaselineFiringRate  = mean(baselineFiringRate, 2);
stimulusFiringRate      = FR(isStimulusTrial, params.isResponseBin);

% t-test without assuming equal variances
[~, ~, ~, stats]        = ttest2(stimulusFiringRate, repmat(meanBaselineFiringRate, [1, size(stimulusFiringRate, 2)]), 'Vartype', 'unequal');
testStat                = stats.tstat;

% find extreme t-values
tMax                    = max(testStat);
tMin                    = min(testStat);

end
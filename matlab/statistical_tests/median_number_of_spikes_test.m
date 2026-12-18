function testDecision = median_number_of_spikes_test(spikeTimes, isStimulusTrial, params)
% median_number_of_spikes_test performs a median number of spikes test
% on stimulus-locked spike times (based on Quiroga et al., Nature, 2005).
% This test only identifies positive responses.
%
% Input:    spikeTimes                              - n x 1 cell array with spike times
%                                                     during all trials (including stimulus-presentation trials
%                                                     and baseline trials)
%           isStimulusTrial                         - n x 1 logical index for stimulus-presentation trials
%           params                                  - structure with test settings including
%               medianSpikeNumberBaselineStart      - baseline start time in seconds
%               medianSpikeNumberBaselineEnd        - baseline end time in seconds
%               medianSpikeNumberStimulusStart      - stimulus start time in seconds
%               medianSpikeNumberStimulusEnd        - stimulus end time in seconds
%               medianSpikeNumberMeanStdThreshold   - median number of spikes threshold:
%                                                     number of standard deviations
%                                                     from baseline mean; multiple
%                                                     thresholds are possible
%               medianSpikeNumberMinimum            - median number of spikes threshold:
%                                                     absolute number of spikes
%
% Output:   testDecision                            - test decision (1 = significant,
%                                                     0 = not significant)
%
% Tim Guth, 2025

%% mean baseline spike number

% loop through baselines
baselineSpikeNumber                 = NaN(size(spikeTimes));
for iBaseline = 1:numel(spikeTimes)

    % baseline spike number
    baselineSpikeNumber(iBaseline, 1)   = sum(spikeTimes{iBaseline, 1} >= params.medianSpikeNumberBaselineStart & spikeTimes{iBaseline, 1} < params.medianSpikeNumberBaselineEnd);
end

% compute mean and standard deviation of baseline spike number
meanBaselineSpikeNumber             = mean(baselineSpikeNumber);
stdBaselineSpikeNumber              = std(baselineSpikeNumber);

%% median stimulus spike number

% loop through stimulus-presentation periods
spikeTimesStimulusTrials            = spikeTimes(isStimulusTrial);
stimulusSpikeNumber                 = NaN(size(spikeTimesStimulusTrials));
for iStimulus = 1:numel(spikeTimesStimulusTrials)

    % stimulus spike number
    stimulusSpikeNumber(iStimulus, 1)   = sum(spikeTimesStimulusTrials{iStimulus, 1} >= params.medianSpikeNumberStimulusStart & spikeTimesStimulusTrials{iStimulus, 1} < params.medianSpikeNumberStimulusEnd);
end

% compute median stimulus spike number
medianStimulusSpikeNumber           = median(stimulusSpikeNumber);

%% compute minimum median spike threshold

% preallocate
testDecision                        = NaN(1, length(params.medianSpikeNumberMeanStdThreshold));

% loop through standard deviation thresholds
for iThr = 1:length(params.medianSpikeNumberMeanStdThreshold)

    % mean baseline spike number + n standard deviations
    minimumNumberOfSpikes               = meanBaselineSpikeNumber + params.medianSpikeNumberMeanStdThreshold(iThr) * stdBaselineSpikeNumber;

    % test decision
    testDecision(1, iThr)               = medianStimulusSpikeNumber > minimumNumberOfSpikes & medianStimulusSpikeNumber >= params.medianSpikeNumberMinimum;
end
end
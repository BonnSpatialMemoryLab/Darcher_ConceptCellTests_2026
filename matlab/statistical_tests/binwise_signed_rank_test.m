function pValue = binwise_signed_rank_test(spikeTimes, isStimulusTrial, params)
% binwise_signed_rank_test performs a binwise signed rank test on stimulus-locked spike times.
% This test only identifies positive responses.
%
% Input:    spikeTimes                  - n x 1 cell array with spike times
%                                         during all trials (including stimulus-presentation trials
%                                         and baseline trials)
%           isStimulusTrial             - n x 1 logical index for stimulus-presentation trials
%           params                      - structure with test settings including
%               baselineStart           - baseline start time in seconds
%               baselineEnd             - baseline end time in seconds
%               stimulusStart           - stimulus start time in seconds
%               stimulusEnd             - stimulus end time in seconds
%               binDuration             - stimulus bin duration (before 2-bin smoothing)
%
% Output:   pValue                      - p-Value
%
% Tim Guth, 2025

%% compute firing rates

% loop through stimulus-presentation trials
spikeTimesStimulusTrials            = spikeTimes(isStimulusTrial);
stimulusBinStarts                   = params.stimulusStart:params.binDuration:(params.stimulusEnd - (params.binDuration * 2));
numberOfBins                        = numel(stimulusBinStarts);
baselineFiringRates                 = NaN(size(spikeTimesStimulusTrials));
stimulusFiringRates                 = nan(sum(isStimulusTrial), numberOfBins);
for iTrial = 1:size(spikeTimesStimulusTrials, 1)

    %% baseline firing rate

    % compute firing rate in Hz
    baselineCount                       = sum(spikeTimesStimulusTrials{iTrial, 1} >= params.baselineStart & spikeTimesStimulusTrials{iTrial, 1} < params.baselineEnd);
    baselineFiringRates(iTrial, 1)      = baselineCount / (params.baselineEnd - params.baselineStart);

    %% binwise stimulus firing rate

    % loop through bins
    for iBin = 1:numberOfBins

        % bin start and end
        binStart                            = stimulusBinStarts(iBin);
        binEnd                              = stimulusBinStarts(iBin) + params.binDuration * 2;

        % spike count (use inclusive upper boundary for last bin to include spikes at stimulus end)
        if iBin < numberOfBins
            spikeCount                          = sum((spikeTimesStimulusTrials{iTrial, 1} >= binStart) & (spikeTimesStimulusTrials{iTrial, 1} < binEnd));
        else
            spikeCount                          = sum((spikeTimesStimulusTrials{iTrial, 1} >= binStart) & (spikeTimesStimulusTrials{iTrial, 1} <= binEnd));
        end

        % binwise stimulus firing rate in Hz
        stimulusFiringRates(iTrial, iBin)   = spikeCount / (params.binDuration * 2);
    end
end

%% binwise signed rank test and direction

% loop through bins
binwisePvalue                       = NaN(numberOfBins, 1);
direction                           = NaN(numberOfBins, 1);
for iBin = 1:numberOfBins

    % binwise signed rank test
    binwisePvalue(iBin, 1)              = signrank(stimulusFiringRates(:, iBin), baselineFiringRates);

    % determine direction of each bin
    diffs                               = stimulusFiringRates(:, iBin) - baselineFiringRates;
    posCount                            = sum(diffs > 0);
    negCount                            = sum(diffs < 0);
    direction(iBin, 1)                  = sign(posCount - negCount);
end

%% Simes correction for multiple comparisons

% sort p-values
[pValuesSorted, pIdx]               = sort(binwisePvalue);

% Simes correction
pValuesSorted                       = pValuesSorted .* numberOfBins ./ (1:numberOfBins)';
pValuesSorted(pValuesSorted > 1)    = 1;

% re-assign corrected p-values
binwisePvalue(pIdx)                 = pValuesSorted;

%% direction correction

% set p-values of negative direction to one
binwisePvalue(direction ~= 1)       = 1;

%% p-value

% get minimum p-value
pValue                              = min(binwisePvalue);
end

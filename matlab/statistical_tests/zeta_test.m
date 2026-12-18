function pValue = zeta_test(spikeTimes, isStimulusTrial, params)
% zeta_test transforms data into a compatible format and performs ZETA test
% (Montijn et al., eLife, 2021).
%
% Input:    spikeTimes                  - n x 1 cell array with spike times
%                                         during all trials (including stimulus-presentation trials
%                                         and baseline trials)
%           isStimulusTrial             - n x 1 logical index for stimulus-presentation trials
%           params                      - structure with test settings including
%               randomSeed              - random seed for reproducibility
%               numberOfSurrogates      - number of surrogates for random jitter
%               segmentStart            - segment start time in seconds
%               segmentEnd              - segment end time in seconds
%               stimulusStart           - stimulus start time in seconds
%               stimulusEnd             - stimulus end time in seconds
%
% Output:   pValue                      - p-Value
%
% Tim Guth, 2025

%% get trials of interest

% trials of interest
spikeTimesStimulusTrials            = spikeTimes(isStimulusTrial);

%% check, whether stimulus period contains at least three spikes

% number of spikes
nSpikes = sum(cellfun(@(x) sum(x > params.stimulusStart & x < params.stimulusEnd), spikeTimes(isStimulusTrial)));
if nSpikes < 3
    pValue  = 1;
    warning('There must be at least three spikes in the stimulus period for the ZETA test');
    return;
end

%% transform data into ZETA-compatible format

% loop through trials
eventTimesAll                       = nan(sum(isStimulusTrial), 2);
for iTrial = 1:sum(isStimulusTrial)

    % compute trial offset
    trialOffset                         = (iTrial - 1) * (params.segmentEnd - params.segmentStart);

    % shift spikes into absolute time
    spikeTimesStimulusTrials{iTrial}    = spikeTimesStimulusTrials{iTrial}(:) + trialOffset;

    % event on/off times in absolute time
    eventTimesAll(iTrial, :)            = [params.stimulusStart, params.stimulusEnd] + trialOffset;
end

% concatenate spike times
spikeTimesAll                       = cat(1, spikeTimesStimulusTrials{:});

% fix random seed
rng(params.randomSeed);

% ZETA test
[pValue, ~, ~, ~]                   = zetatest(spikeTimesAll, eventTimesAll(:, 1), (params.stimulusEnd - params.stimulusStart), ...
    params.numberOfSurrogates, 0, [params.stimulusStart, params.stimulusEnd], true, 1, false);

end
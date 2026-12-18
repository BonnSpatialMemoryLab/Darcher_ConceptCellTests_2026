function create_firing_rate_plot(spikeTimes, params)
% create_firing_rate_plot creates a firing rate plot for concept cells including a
% baseline and a stimulus period.
%
% Input:    spikeTimes                  - n x 1 cell array with spike times
%                                         during all stimulus-presentation trials
%           params                      - structure with test settings including
%               segmentBinEdges         - bin edges of the entire segment in seconds
%                                         (for correct smoothing, the entire segment needs to
%                                         be larger than the baseline and stimulus time window)
%               segmentBinCenters       - segment bin centers in seconds
%               smoothingWindowPlot     - number of bins for smoothing (gaussian)
%               binDuration             - stimulus bin duration in seconds
%
% Tim Guth, 2025

%% compute smoothed firing rate map

% compute firing rates per trial and per bin
counts                          = zeros(size(spikeTimes, 1), numel(params.segmentBinEdges) - 1);
for iTrial = 1:size(spikeTimes, 1)
    counts(iTrial, :)               = histcounts(spikeTimes{iTrial, :}, params.segmentBinEdges);
end
FR                              = counts / params.binDuration;

% smooth firing rate
smFR                            = smoothdata(FR, 2, 'gaussian', params.smoothingWindowPlot);

%% create firing rate plot

% compute mean and standard error of the mean
meanData                        = mean(smFR, 1, 'omitnan'); % get mean over first dimension
stdData                         = std(smFR, [], 1, 'omitnan'); % get standard deviation
semData                         = stdData / sqrt(size(smFR, 1));

% plot
fill([params.segmentBinCenters, fliplr(params.segmentBinCenters)], [meanData + semData, fliplr(meanData - semData)], 'k', 'FaceAlpha', 0.5, 'LineStyle', 'none');
hold on;
plot(params.segmentBinCenters, meanData, 'Color', 'k', 'LineWidth', 1);

end

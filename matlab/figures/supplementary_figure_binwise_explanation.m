%==========================================================================
% This script generates a figure explaining false positives of the binwise
% ranksum and signed rank tests for simulated baseline data.
%
% Tim Guth, 2026
%==========================================================================

%% settings

% start
clc; close all; clear;

% add functions
addpath(fileparts(fileparts(mfilename('fullpath'))));
[matlabRoot, repoRoot, dataRoot] = setup_paths();

%% define relevant parameters

% parameters
params                          = struct();
params.simulatedDataPath        = fullfile(dataRoot, 'example_responses', 'main_without_bursts');
params.savePath                 = fullfile(dataRoot, 'figures');
params.figureName               = 'SFig_FalsePositivesRanksumSignrank_20260217.png';
params.exampleIdx               = 9326;
params.segmentStart             = -2; % time of segment of interest onset in seconds
params.segmentEnd               = 2; % time of segment of interest offset in seconds
params.baselineStart            = -1; % time of baseline onset in seconds
params.baselineEnd              = 0; % time of baseline offset in seconds
params.stimulusStart            = 0; % time of stimulus onset in seconds
params.stimulusEnd              = 1; % time of stimulus offset in seconds
params.binDuration              = 0.05; % bin size for statistical tests in seconds
params.segmentBinEdges          = params.segmentStart:params.binDuration:params.segmentEnd; % segment bin edges in seconds
params.segmentBinCenters        = movmean(params.segmentBinEdges, 2, 2, 'endpoints', 'discard'); % segment bin centers in seconds
params.smoothingWindowPlot      = 5; % number of bins for smoothing
params.yticks                   = [0, 20, 40, 60, 80, 100]; % y-axis ticks
params.firingRateEdges          = -0.5:1:25.5; % edges for firing rate histograms in Hz

%% main simulated data

% load data
simulatedData                   = load_data(params.simulatedDataPath);

% data during stimulus presentation
stimulusData                    = simulatedData.rasters{1, params.exampleIdx};

% data during additional baselines
baselineData                    = simulatedData.supp_rasters{1, params.exampleIdx};

% spike times during stimulus presentation and additional baseline spike times
spikeTimes                      = cat(1, stimulusData', baselineData');

% index for stimulus trials
isStimulusTrial                 = cat(1, true(size(stimulusData')), false(size(baselineData')));

% apply tests
pRanksum                        = binwise_ranksum_test(spikeTimes, isStimulusTrial, params);
pSignrank                       = binwise_signed_rank_test(spikeTimes, isStimulusTrial, params);

%% compute firing rates

% loop through stimulus-presentation trials
spikeTimesStimulusTrials        = spikeTimes(isStimulusTrial);
stimulusBinStarts               = params.stimulusStart:params.binDuration:(params.stimulusEnd - (params.binDuration * 2));
numberOfBins                    = numel(stimulusBinStarts);
baselineFiringRates             = NaN(size(spikeTimesStimulusTrials));
stimulusFiringRates             = nan(sum(isStimulusTrial), numberOfBins);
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

        % spike count
        if iBin < numberOfBins
            spikeCount                          = sum((spikeTimesStimulusTrials{iTrial, 1} >= binStart) & (spikeTimesStimulusTrials{iTrial, 1} < binEnd));
        else
            spikeCount                          = sum((spikeTimesStimulusTrials{iTrial, 1} >= binStart) & (spikeTimesStimulusTrials{iTrial, 1} <= binEnd));
        end

        % binwise stimulus firing rate in Hz
        stimulusFiringRates(iTrial, iBin)   = spikeCount / (params.binDuration * 2);
    end
end

%% create figure

% create results figure
resultsFigure       = figure('Units', 'centimeters', 'Position', [1, 1, 19, 8]);

% define main axis
mainAxes            = axes('Units', 'normalized', 'Position', [0, 0, 1, 1], 'XColor', 'none', 'YColor', 'none');

% create axes of subplots
axList              = gobjects(3, 1);

% plots
axList(1)           = axes('Units', 'centimeters', 'Position', [2.5, 3, 6, 4]);
axList(2)           = axes('Units', 'centimeters', 'Position', [2.5, 1, 6, 2]);
axList(3)           = axes('Units', 'centimeters', 'Position', [11, 1, 6, 6]);

% subfigure labels
text(mainAxes, 1.5, 7.03, 'a', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 10, 7.03, 'b', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');

%% raster plot

% rectangle for stimulus presentation
axes(axList(1));
rectangle('Position', [params.stimulusStart, 0, ...
    params.stimulusEnd - params.stimulusStart, size(spikeTimes, 1) + 1], ...
    'FaceColor', [0.82, 0.9, 0.95], 'EdgeColor', 'none');
hold on;

% rectangle for baseline
rectangle('Position', [params.baselineStart, 0, ...
    params.baselineEnd - params.baselineStart, size(spikeTimes, 1) + 1], ...
    'FaceColor', [0.9, 0.9, 0.9], 'EdgeColor', 'none');

% create rasterplot
create_raster_plot(spikeTimes);

% line at stimulus onset
xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);

% figure settings
xlim([params.segmentStart, params.segmentEnd]);
ylim([0, size(spikeTimes, 1) + 1]);
set(gca, 'XColor', 'none', 'YColor', 'none');

% title
title('Simulated example');

%% firing rate plot

% create firing rate plot
axes(axList(2));
create_firing_rate_plot(spikeTimes, params);

% firing rate plot settings
xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);
set(gca, 'Box', 'off', 'TickDir', 'out', 'YLim', [0, 10]);
yticks([0, 10]);
xlabel('Time (s)');
ylabel('Firing rate (Hz)');

%% histogram response bins and baseline bins

% plot baseline and stimulus firing rates
axes(axList(3));
hStimulus          = histogram(stimulusFiringRates, params.firingRateEdges, 'Normalization', 'percentage', 'FaceColor', [0.82, 0.9, 0.95], 'FaceAlpha', 1);
hold on;
hBaseline          = histogram(baselineFiringRates, params.firingRateEdges, 'Normalization', 'percentage', 'FaceColor', [0.9, 0.9, 0.9], 'FaceAlpha', 1);

% figure settings
set(gca, 'Box', 'off', 'TickDir', 'out', 'YLim', [0, 60], 'XLim', [-2, 25]);
set(gca, 'YTick', params.yticks);
xlabel('Firing rate (Hz)');
ylabel('Occurrence (%)');

% legend
legend([hStimulus, hBaseline], {'Stimulus', 'Baseline'}, 'Location', 'northeast');

% p-values
pText = {['{\itP}_{rank-sum}    = ', sprintf('%.1f \\times 10^{%d}', ...
        pRanksum / 10^floor(log10(pRanksum)), floor(log10(pRanksum)))], ...
    ['{\itP}_{signed-rank} = ', sprintf('%.1f \\times 10^{%d}', ...
        pSignrank / 10^floor(log10(pSignrank)), floor(log10(pSignrank)))]};
text(0.5, 0.5, pText, 'Units', 'normalized', ...
    'HorizontalAlignment','left', ...
    'VerticalAlignment',  'middle');

%% final figure settings

% font settings
set(findall(resultsFigure, '-property', 'FontName'), 'FontName', 'Arial');
set(findall(resultsFigure, '-property', 'FontSize'), 'FontSize', 8);
set(findall(resultsFigure, '-property', 'Box'), 'Box', 'off');

%% save figure

% export figure
exportgraphics(resultsFigure, fullfile(params.savePath, params.figureName), 'BackgroundColor', 'white', 'Resolution', 600);
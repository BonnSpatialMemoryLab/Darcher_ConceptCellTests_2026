%==========================================================================
% This script generates a figure that gives an overview of different
% statistical tests.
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
params                                      = struct();
params.dataPath                             = fullfile(dataRoot, 'example_responses', 'main_without_bursts');
params.savePath                             = fullfile(dataRoot, 'figures', 'figure_2');
params.numberOfSurrogates                   = 100; % number of surrogates for permutation tests
params.randomSeed                           = 1; % fixed random seed
params.illustrationTrials                   = 6;
params.simulatedExampleIndex                = 19037;
params.binDuration                          = 0.05; % bin size for statistical tests in seconds
params.segmentStart                         = -2; % time of segment of interest onset in seconds
params.segmentEnd                           = 2; % time of segment of interest offset in seconds
params.baselineStart                        = -1; % time of baseline onset in seconds
params.baselineEnd                          = 0; % time of baseline offset in seconds
params.stimulusStart                        = 0; % time of stimulus onset in seconds
params.stimulusEnd                          = 1; % time of stimulus offset in seconds
params.medianSpikeNumberBaselineStart       = -0.7; % time of baseline onset in seconds (for median spike number test)
params.medianSpikeNumberBaselineEnd         = 0; % time of baseline offset in seconds (for median spike number test)
params.medianSpikeNumberStimulusStart       = 0.2; % time of stimulus onset in seconds (for median spike number test)
params.medianSpikeNumberStimulusEnd         = 0.9; % time of stimulus offset in seconds (for median spike number test)

% create directory
if ~isfolder(params.savePath)
    mkdir(params.savePath);
end

% fix random seed
rng(params.randomSeed);

%% data

% load data
data                            = load_data(params.dataPath);

% data during stimulus presentation
stimulusData                    = data.rasters;

% data during additional baselines
baselineData                    = data.supp_rasters;

%% get data of example unit

% spike times during stimulus presentation and additional baseline spike times
spikeTimes                      = cat(1, stimulusData{1, params.simulatedExampleIndex}', baselineData{1, params.simulatedExampleIndex}');

% index for stimulus trials
isStimulusTrial                 = cat(1, true(size(stimulusData{1, params.simulatedExampleIndex}')), false(size(baselineData{1, params.simulatedExampleIndex}')));

% select first baselines and first stimulus trials for illustration
illustrationIdx                 = [find(isStimulusTrial == 1, params.illustrationTrials, 'first'); find(isStimulusTrial == 0, params.illustrationTrials, 'first')];
spikeTimesIllustration          = spikeTimes(illustrationIdx, 1);
isStimulusTrialIllustration     = isStimulusTrial(illustrationIdx, 1);

% remove spikes during stimulus presentation from baseline trials
spikeTimesIllustration(~isStimulusTrialIllustration)    = ...
    cellfun(@(x) x(x < params.stimulusStart), spikeTimesIllustration(~isStimulusTrialIllustration), 'Uni', 0);

%% paired t-test permutation test

% permutation test
[~, tValue, tSur]               = paired_permutation_test(spikeTimesIllustration, isStimulusTrialIllustration, params);

% plot normal distribution of surrogates (for illustration)
pairedFigure                    = figure('Units', 'centimeters', 'Position', [5, 5, 5, 4]);
surDistr                        = fitdist(tSur', 'Normal');
x                               = -10:0.01:10;
y                               = pdf(surDistr, x);
area(x, y, 'FaceColor', [0.8, 0.8, 0.8], 'EdgeColor', 'none');
hold on;
xline(tValue, 'LineWidth', 2);
set(gca, 'TickLength', [0, 0], 'box', 'off', 'XTickLabel', [], 'YTickLabel', []);

% save figure
exportgraphics(pairedFigure, fullfile(params.savePath, 'figure_2_paired_test_t_distribution.svg'), 'ContentType', 'vector', 'BackgroundColor', 'none');

%% ZETA

% transform data into ZETA-compatible format
spikeTimesStimulusTrials                = spikeTimesIllustration(isStimulusTrialIllustration);
eventTimesAll                           = nan(size(spikeTimesStimulusTrials, 1), 2);
for iTrial = 1:size(spikeTimesStimulusTrials, 1)

    % trial offset
    trialOffset                             = (iTrial - 1) * (params.segmentEnd - params.segmentStart);

    % add trial offset to spikes
    spikeTimesStimulusTrials{iTrial, 1}     = spikeTimesStimulusTrials{iTrial, 1}(:) + trialOffset;

    % collect event times
    eventTimesAll(iTrial, :)                = [params.stimulusStart, params.stimulusEnd] + trialOffset;
end

% concatenate spike times
spikeTimesAll                           = cat(1, spikeTimesStimulusTrials{:});

% fix random seed
rng(params.randomSeed);

% ZETA test
[pValue, sZETA, ~, ~]                   = zetatest(spikeTimesAll, eventTimesAll(:, 1), (params.stimulusEnd - params.stimulusStart), ...
    params.numberOfSurrogates, 3, [params.stimulusStart, params.stimulusEnd], true, 1, false);

% figure
zetaFigure                              = figure('Units', 'centimeters', 'Position', [5, 5, 10, 8]);

% raster plot
ax1                                     = subplot(2, 1, 1);

% rectangle for stimulus presentation
rectangle('Position', [params.stimulusStart, 0, ...
    params.stimulusEnd - params.stimulusStart, size(spikeTimesIllustration(isStimulusTrialIllustration), 1) + 1], ...
    'FaceColor', [0.82, 0.9, 0.95], 'EdgeColor', 'none');
hold on;
create_raster_plot(spikeTimesIllustration(isStimulusTrialIllustration));

% ZETA
ax2                                     = subplot(2, 1, 2);
hold on;
for iLine = 1:params.numberOfSurrogates
    plot(sZETA.cellRandT{1, iLine}, sZETA.cellRandDiff{1, iLine}, 'Color', [0.5, 0.5, 0.5, 0.5]);
end
plot(sZETA.vecSpikeT, sZETA.vecD, 'Color', [0.07, 0.44, 0.75]);
scatter([sZETA.dblZetaT, sZETA.dblZetaT_InvSign], [sZETA.dblD, sZETA.dblD_InvSign], 50, 'b', 'x', 'LineWidth', 2);
set(ax1, 'XLim', [params.baselineStart, params.segmentEnd], 'YLim', [0, params.illustrationTrials + 1]);

% axis settings
linkaxes([ax1, ax2], 'x');
set([ax1, ax2], 'XColor', 'none', 'YColor', 'none');

% save figure
exportgraphics(zetaFigure, fullfile(params.savePath, 'figure_2_zeta_test.svg'), 'ContentType', 'vector', 'BackgroundColor', 'none');

%% binwise permutation test

% fix random seed
rng(params.randomSeed);

% circular permutation
spikeTimesIllustrationShuffled  = cellfun(@(x) x(x >= params.baselineStart & x < params.stimulusEnd), spikeTimesIllustration, 'Uni', 0);

% shift values
timeWindow                      = (params.stimulusEnd - params.baselineStart);
numberOfBins                    = timeWindow / params.binDuration;
randShifts                      = randi(numberOfBins, [sum(isStimulusTrialIllustration), 1]) * params.binDuration;

% loop through trials
tmp                             = spikeTimesIllustrationShuffled(isStimulusTrialIllustration);
for iTrial = 1:sum(isStimulusTrialIllustration)
    tmp{iTrial, 1}                                          = tmp{iTrial, 1} + randShifts(iTrial, 1);
    tmp{iTrial, 1}(tmp{iTrial, 1} >= params.stimulusEnd)    = tmp{iTrial, 1}(tmp{iTrial, 1} >= params.stimulusEnd) - timeWindow;
end
spikeTimesIllustrationShuffled(isStimulusTrialIllustration) = tmp;

% figure
permFigure                      = figure;
set(gca, 'XColor', 'none', 'YColor', 'none');

% rectangle for baseline
rectangle('Position', [params.baselineStart, 0, ...
    params.baselineEnd - params.baselineStart, size(spikeTimesIllustrationShuffled, 1) + 1], ...
    'FaceColor', [0.9, 0.9, 0.9], 'EdgeColor', 'none');

% rectangle for stimulus presentation
rectangle('Position', [params.stimulusStart, 0, ...
    params.stimulusEnd - params.stimulusStart, size(spikeTimesIllustrationShuffled, 1) + 1], ...
    'FaceColor', [0.82, 0.9, 0.95], 'EdgeColor', 'none');

% line at stimulus onset
xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);

% raster plot
create_raster_plot(spikeTimesIllustrationShuffled);
xlim([params.baselineStart, params.stimulusEnd]);

% save figure
exportgraphics(permFigure, fullfile(params.savePath, 'figure_2_binwise_permutation_test.svg'), 'ContentType', 'vector', 'BackgroundColor', 'none');

%% binwise rank sum test

% figure
ranksumFigure                    = figure;
set(gca, 'XColor', 'none', 'YColor', 'none');

% rectangle for baseline
rectangle('Position', [params.baselineStart, 0, ...
    params.baselineEnd - params.baselineStart, size(spikeTimesIllustration, 1) + 1], ...
    'FaceColor', [0.9, 0.9, 0.9], 'EdgeColor', 'none');

% rectangle for stimulus presentation
rectangle('Position', [params.stimulusStart, 0, ...
    params.stimulusEnd - params.stimulusStart, size(spikeTimesIllustration, 1) + 1], ...
    'FaceColor', [0.82, 0.9, 0.95], 'EdgeColor', 'none');

% line at stimulus onset
xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);

% raster plot
create_raster_plot(spikeTimesIllustration);
xlim([params.baselineStart, params.stimulusEnd]);

% save figure
exportgraphics(ranksumFigure, fullfile(params.savePath, 'figure_2_binwise_ranksum_test.svg'), 'ContentType', 'vector', 'BackgroundColor', 'none');

%% binwise signed rank test

% figure
signrankFigure                  = figure;
set(gca, 'XColor', 'none', 'YColor', 'none');

% rectangle for baseline
rectangle('Position', [params.baselineStart, 0, ...
    params.baselineEnd - params.baselineStart, size(spikeTimesIllustration(isStimulusTrialIllustration), 1) + 1], ...
    'FaceColor', [0.9, 0.9, 0.9], 'EdgeColor', 'none');

% rectangle for stimulus presentation
rectangle('Position', [params.stimulusStart, 0, ...
    params.stimulusEnd - params.stimulusStart, size(spikeTimesIllustration(isStimulusTrialIllustration), 1) + 1], ...
    'FaceColor', [0.82, 0.9, 0.95], 'EdgeColor', 'none');

% line at stimulus onset
xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);

% raster plot
create_raster_plot(spikeTimesIllustration(isStimulusTrialIllustration));
xlim([params.baselineStart, params.stimulusEnd]);

% save figure
exportgraphics(signrankFigure, fullfile(params.savePath, 'figure_2_binwise_signed_rank_test.svg'), 'ContentType', 'vector', 'BackgroundColor', 'none');

%% median spike number test

% figure
medianFigure                    = figure;
set(gca, 'XColor', 'none', 'YColor', 'none');

% rectangle for baseline
rectangle('Position', [params.medianSpikeNumberBaselineStart, 0, ...
    params.medianSpikeNumberBaselineEnd - params.medianSpikeNumberBaselineStart, size(spikeTimesIllustration(isStimulusTrialIllustration), 1) + 1], ...
    'FaceColor', [0.9, 0.9, 0.9], 'EdgeColor', 'none');

% rectangle for stimulus presentation
rectangle('Position', [params.medianSpikeNumberStimulusStart, 0, ...
    params.medianSpikeNumberStimulusEnd - params.medianSpikeNumberStimulusStart, size(spikeTimesIllustration(isStimulusTrialIllustration), 1) + 1], ...
    'FaceColor', [0.82, 0.9, 0.95], 'EdgeColor', 'none');

% line at stimulus onset
xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);

% raster plot
create_raster_plot(spikeTimesIllustration(isStimulusTrialIllustration));
xlim([params.baselineStart, params.stimulusEnd]);

% save figure
exportgraphics(medianFigure, fullfile(params.savePath, 'figure_2_median_test.svg'), 'ContentType', 'vector', 'BackgroundColor', 'none');

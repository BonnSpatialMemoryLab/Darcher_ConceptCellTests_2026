%==========================================================================
% This script generates a figure with trial number and baseline firing rate
% distributions for simulated and empirical data.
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
params                              = struct();
params.mainSimulatedDataPath        = fullfile(dataRoot, 'example_responses', 'main_with_bursts');
params.uniformSimulatedDataPath     = fullfile(dataRoot, 'example_responses', 'uniform_sampling_with_bursts');
params.empiricalDataPath            = fullfile(dataRoot, 'example_responses', 'empirical_concept_cell_test_results');
params.savePath                     = fullfile(dataRoot, 'figures');
params.figureName                   = 'SFig_TrialNumberAndBaselineFiringRateDistribution_20260217.png';
params.examplesFile                 = 'positiveTestMatrix.mat';
params.firingRateEdges              = 0:2:50; % edges for firing rate binning
params.trialNumberBinCount          = 25;

%% main simulated data

% load data
mainSimulatedData                   = load_data(params.mainSimulatedDataPath);

% baseline firing rates
mainSimulatedBaselineFiringRates    = mainSimulatedData.fr_baseline;

% trial number
mainSimulatedTrialNumber            = mainSimulatedData.n_trials;

%% uniform simulated data

% load data
uniformSimulatedData                = load_data(params.uniformSimulatedDataPath);

% baseline firing rates
uniformSimulatedBaselineFiringRates = uniformSimulatedData.fr_baseline;

% trial number
uniformSimulatedTrialNumber         = uniformSimulatedData.n_trials;

%% empirical data

% load empirical data
empiricalData                       = load(fullfile(params.empiricalDataPath, params.examplesFile));
empiricalBaselineFiringRates        = empiricalData.baselineFR;
empiricalTrialNumber                = empiricalData.trialNumber;

%% create figure

% create results figure
resultsFigure       = figure('Units', 'centimeters', 'Position', [1, 1, 19, 14]);

% define main axis
mainAxes            = axes('Units', 'normalized', 'Position', [0, 0, 1, 1], 'XColor', 'none', 'YColor', 'none');

% create axes of subplots
axList              = gobjects(6, 1);

% plots
axList(1)           = axes('Units', 'centimeters', 'Position', [6.5, 10, 3, 3]);
axList(2)           = axes('Units', 'centimeters', 'Position', [11, 10, 3, 3]);
axList(3)           = axes('Units', 'centimeters', 'Position', [6.5, 5.5, 3, 3]);
axList(4)           = axes('Units', 'centimeters', 'Position', [11, 5.5, 3, 3]);
axList(5)           = axes('Units', 'centimeters', 'Position', [6.5, 1, 3, 3]);
axList(6)           = axes('Units', 'centimeters', 'Position', [11, 1, 3, 3]);

% subfigure labels
text(mainAxes, 5.3, 13.33, 'a', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 5.3, 8.83, 'b', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 5.3, 4.33, 'c', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');

%% plot baseline firing rate distribution of uniform simulated data

% plot firing rate
axes(axList(1));
h1                  = histogram(uniformSimulatedBaselineFiringRates, params.firingRateEdges, 'FaceColor', [0.5, 0.5, 0.5], 'FaceAlpha', 0.6);
set(gca, 'TickDir', 'out');
xlabel('Baseline firing rate (Hz)');
ylabel('Number of units');
title('Firing rate');

% plot trial number
axes(axList(2));
h2                  = histogram(uniformSimulatedTrialNumber, params.trialNumberBinCount, 'FaceColor', [0.5, 0.5, 0.5], 'FaceAlpha', 0.6);
set(gca, 'TickDir', 'out');
xlabel('Trial number');
ylabel('Number of units');
title('Number of trials');
axList(2).YAxis.Exponent = 0;

%% plot baseline firing rate distribution of main simulated data

% plot firing rate
axes(axList(3));
h3                  = histogram(mainSimulatedBaselineFiringRates, params.firingRateEdges, 'FaceColor', [0.5, 0.5, 0.5], 'FaceAlpha', 0.6);
axList(3).YAxis.Exponent    = 0;
set(gca, 'TickDir', 'out');
xlabel('Baseline firing rate (Hz)');
ylabel('Number of units');
title('Firing rate');

% plot trial number
axes(axList(4));
h4                  = histogram(mainSimulatedTrialNumber, params.trialNumberBinCount, 'FaceColor', [0.5, 0.5, 0.5], 'FaceAlpha', 0.6);
set(gca, 'TickDir', 'out');
xlabel('Trial number');
ylabel('Number of units');
title('Number of trials');

%% plot baseline firing rate distribution of empirical data

% plot firing rate
axes(axList(5));
h5                          = histogram(empiricalBaselineFiringRates, params.firingRateEdges, 'FaceColor', [0.5, 0.5, 0.5], 'FaceAlpha', 0.6);
set(gca, 'TickDir', 'out');
xlabel('Baseline firing rate (Hz)');
ylabel('Number of units');
title('Firing rate');

% plot trial number
axes(axList(6));
h6                          = histogram(empiricalTrialNumber, params.trialNumberBinCount, 'FaceColor', [0.5, 0.5, 0.5], 'FaceAlpha', 0.6);
set(gca, 'TickDir', 'out');
xlabel('Trial number');
ylabel('Number of units');
title('Number of trials');

%% final figure settings

% font settings
set(findall(resultsFigure, '-property', 'FontName'), 'FontName', 'Arial');
set(findall(resultsFigure, '-property', 'FontSize'), 'FontSize', 8);
set(findall(resultsFigure, '-property', 'Box'), 'Box', 'off');

% link axes
linkaxes(axList([1, 3, 5]), 'x');

%% save figure

% export figure
exportgraphics(resultsFigure, fullfile(params.savePath, params.figureName), 'BackgroundColor', 'white', 'Padding', 'figure', 'Resolution', 600);
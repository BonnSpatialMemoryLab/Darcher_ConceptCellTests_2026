%==========================================================================
% This script generates a figure with simulated and empirical
% concept cell responses.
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
params.simulatedDataPath        = fullfile(dataRoot, 'example_responses', 'main_with_bursts');
params.empiricalDataPath        = fullfile(dataRoot, 'example_responses', 'empirical_concept_cell_examples', strcat({'Unit_1_3_12_1', 'Unit_8_2_7_6', 'Unit_4_1_9_6'}, '.mat'));
params.savePath                 = fullfile(dataRoot, 'figures');
params.figureName               = 'Fig1_ResponseOverview_20260212.png';
params.simulatedExampleIndex    = [16713; 21337; 21801; 19058]; % index for examples
params.timeStep                 = 0.001; % time step in seconds (for response function)
params.frX                      = 0:0.1:20;
params.frY                      = params.frX * 2 + 10;
params.binDuration              = 0.05; % bin size for statistical tests in seconds
params.smoothingWindowPlot      = 5; % number of bins for smoothing
params.segmentStart             = -2; % time of segment of interest onset in seconds
params.segmentEnd               = 2; % time of segment of interest offset in seconds
params.stimulusStart            = 0; % time of stimulus onset in seconds
params.stimulusEnd              = 1; % time of stimulus offset in seconds
params.segmentBinEdges          = params.segmentStart:params.binDuration:params.segmentEnd; % segment bin edges in seconds
params.segmentBinCenters        = movmean(params.segmentBinEdges, 2, 2, 'endpoints', 'discard'); % segment bin centers in seconds

%% data

% load data
data                            = load_data(params.simulatedDataPath);

% baseline firing rates
baselineFiringRates             = data.fr_baseline;

% response firing rates
responseFiringRates             = data.fr_response;

% is simulated responses
isResponse                      = logical(str2double(data.response));

%% create figure

% create examples figure
examplesFigure      = figure('Units', 'centimeters', 'Position', [1, 1, 19, 11.5]);

% define main axis
mainAxes            = axes('Units', 'normalized', 'Position', [0, 0, 1, 1], 'XColor', 'none', 'YColor', 'none');

% create axes of subplots
axList              = gobjects(27, 1);

% first plots
axList(1)           = axes('Units', 'centimeters', 'Position', [1.2, 7, 4.5, 4]);
axList(2)           = axes('Units', 'centimeters', 'Position', [1.2, 5.5, 4.5, 1.5]);
axList(3)           = axes('Units', 'centimeters', 'Position', [1.2, 1, 4.5, 3]);

% simulated examples
axList(4)           = axes('Units', 'centimeters', 'Position', [6.8, 9, 2.8, 2]);
axList(5)           = axes('Units', 'centimeters', 'Position', [6.8, 8, 2.8, 1]);
axList(6)           = axes('Units', 'centimeters', 'Position', [6.8, 5.5, 2.8, 2]);
axList(7)           = axes('Units', 'centimeters', 'Position', [6.8, 4.5, 2.8, 1]);
axList(8)           = axes('Units', 'centimeters', 'Position', [6.8, 2, 2.8, 2]);
axList(9)           = axes('Units', 'centimeters', 'Position', [6.8, 1, 2.8, 1]);

% first empirical unit - examples
axList(10)          = axes('Units', 'centimeters', 'Position', [12.7, 9, 2.8, 2]);
axList(11)          = axes('Units', 'centimeters', 'Position', [12.7, 8, 2.8, 1]);
axList(12)          = axes('Units', 'centimeters', 'Position', [16, 9, 2.8, 2]);
axList(13)          = axes('Units', 'centimeters', 'Position', [16, 8, 2.8, 1]);

% second empirical unit - examples
axList(14)          = axes('Units', 'centimeters', 'Position', [12.7, 5.5, 2.8, 2]);
axList(15)          = axes('Units', 'centimeters', 'Position', [12.7, 4.5, 2.8, 1]);
axList(16)          = axes('Units', 'centimeters', 'Position', [16, 5.5, 2.8, 2]);
axList(17)          = axes('Units', 'centimeters', 'Position', [16, 4.5, 2.8, 1]);

% third empirical unit - examples
axList(18)          = axes('Units', 'centimeters', 'Position', [12.7, 2, 2.8, 2]);
axList(19)          = axes('Units', 'centimeters', 'Position', [12.7, 1, 2.8, 1]);
axList(20)          = axes('Units', 'centimeters', 'Position', [16, 2, 2.8, 2]);
axList(21)          = axes('Units', 'centimeters', 'Position', [16, 1, 2.8, 1]);

% empirical unit images
axList(22)          = axes('Units', 'centimeters', 'Position', [11, 9.6, 1, 1]);
axList(23)          = axes('Units', 'centimeters', 'Position', [11, 6.1, 1, 1]);
axList(24)          = axes('Units', 'centimeters', 'Position', [11, 2.6, 1, 1]);

% empirical unit density plots
axList(25)          = axes('Units', 'centimeters', 'Position', [11, 8.3, 1, 1]);
axList(26)          = axes('Units', 'centimeters', 'Position', [11, 4.8, 1, 1]);
axList(27)          = axes('Units', 'centimeters', 'Position', [11, 1.3, 1, 1]);

% axes-list indices for the two example loops
simStartIdx         = 4;
empRasterIdx        = 10;
empImageIdx         = 22;
empDensityIdx       = 25;

% subfigure labels and annotations
text(mainAxes, 0.15, 11.2, 'a', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 0.15, 4.43, 'b', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 6.25, 11.2, 'c', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 10.1, 11.2, 'd', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 1.8, 11.2, 'Baseline', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'normal');
text(mainAxes, 3.45, 11.2, 'Stimulus', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'normal');

%% plot parameter illustration

% example index
iExample          = params.simulatedExampleIndex(end);

% spike times of this example
spikeTimes          = data.rasters{iExample}';

% line at stimulus onset
axes(axList(1));
xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);

% rectangle for baseline
rectangle('Position', [params.segmentStart, 0, ...
    params.stimulusStart - params.segmentStart, size(spikeTimes, 1) + 1], ...
    'FaceColor', [0.9, 0.9, 0.9], 'EdgeColor', 'none');
rectangle('Position', [params.stimulusEnd, 0, ...
    params.segmentEnd, size(spikeTimes, 1) + 1], ...
    'FaceColor', [0.9, 0.9, 0.9], 'EdgeColor', 'none');

% rectangle for stimulus presentation
rectangle('Position', [params.stimulusStart, 0, ...
    params.stimulusEnd, size(spikeTimes, 1) + 1], ...
    'FaceColor', [0.82, 0.9, 0.95], 'EdgeColor', 'none');

% create raster plot
create_raster_plot(spikeTimes);

% figure settings
xlim([params.segmentStart, params.segmentEnd]);
ylim([0, size(spikeTimes, 1) + 1]);
yticks([1, 5, 10, 15]);
ylabel('Trial number');
set(gca, 'Box', 'off', 'TickDir', 'out', 'XColor', 'none', 'YColor', 'none');
ax                      = gca;
ax.YAxis.TickLabelColor = 'k';
ax.YLabel.Color         = 'k';

%% response function

% rate function bins
rateFunctionBins    = params.segmentStart:params.timeStep:params.segmentEnd;

% initialize with baseline firing rate
baselineFunction    = repmat(double(data.fr_baseline(iExample)), 1, numel(rateFunctionBins));

% response window
responseOnsetIdx    = floor(double(data.latency(iExample)) / params.timeStep) ...
    + floor((params.stimulusStart - params.segmentStart) / params.timeStep) + 1;
responseOffsetIdx   = floor(double(data.latency(iExample)) / params.timeStep) ...
    + floor(double(data.duration(iExample)) / params.timeStep) ...
    + floor((params.stimulusStart - params.segmentStart) / params.timeStep) + 1;

% beta-shaped response
numBinsResponse     = responseOffsetIdx - responseOnsetIdx;
x                   = linspace(0, 1, numBinsResponse);
responseShape       = betapdf(x, double(data.beta_a(iExample)), double(data.beta_b(iExample)));
frDelta             = double(data.fr_response(iExample)) - double(data.fr_baseline(iExample));

% baseline function
baselineFunction(responseOnsetIdx:(responseOffsetIdx - 1)) = NaN;

% response function
responseFunction    = NaN(size(baselineFunction));
responseFunction(responseOnsetIdx:(responseOffsetIdx - 1)) = ...
    responseShape .* frDelta / max(responseShape) + double(data.fr_baseline(iExample));

% plot baseline
axes(axList(2));
plot(rateFunctionBins, baselineFunction, 'LineWidth', 2, 'Color', [0.6, 0.6, 0.6]);

% plot latency
hold on;
line([params.stimulusStart, params.stimulusStart + data.latency(iExample)], [data.fr_baseline(iExample), data.fr_baseline(iExample)], 'LineWidth', 2, 'Color', [0.5, 0.4, 0.8]);
text(-0.3, 25, 'Latency', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FontSize', 8, 'Color', [0.5, 0.4, 0.8]);

% plot response
plot(rateFunctionBins, responseFunction, 'LineWidth', 2, 'Color', [0.25, 0.6, 0.3]);
text(0.4, 45, 'Response', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FontSize', 8, 'Color', [0.25, 0.6, 0.3]);

% firing rate plot settings
yLim                    = ceil((get(gca, 'YLim') / 10)) * 10;
yLim                    = [0, yLim(end) + 20];
set(gca, 'YLim', yLim);
xlabel('Time (s)');
xticks([params.segmentStart, 0, params.segmentEnd]);
yticks(yLim);
ylabel('Firing rate (Hz)');
set(gca, 'Box', 'off', 'TickDir', 'out');

%% plot response firing rate as a function of baseline firing rate

% plot
axes(axList(3));
scatter(baselineFiringRates(isResponse == 1), responseFiringRates(isResponse == 1), ...
    2, 'o', 'filled', ...
    'MarkerFaceColor', [0.25, 0.6, 0.3], 'MarkerFaceAlpha', 1, ...
    'MarkerEdgeColor', 'none');
hold on;
scatter(baselineFiringRates(isResponse == 0), responseFiringRates(isResponse == 0), ...
    2, 'o', 'filled', ...
    'MarkerFaceColor', [0.6, 0.6, 0.6], 'MarkerFaceAlpha', 1, ...
    'MarkerEdgeColor', 'none');
plot(params.frX, params.frY, 'Color', 'k', 'LineStyle', '--');

% add example numbers
exampleIndices      = params.simulatedExampleIndex(1:(end - 1));
scatter(baselineFiringRates(exampleIndices), responseFiringRates(exampleIndices), ...
    10, 'o', 'filled', ...
    'MarkerFaceColor', [0, 0, 0], ...
    'MarkerEdgeColor', 'none');
scatter(baselineFiringRates(exampleIndices) + 1.5, responseFiringRates(exampleIndices) + 50, ...
    150, 'o', 'filled', ...
    'MarkerFaceColor', [0, 0, 0], ...
    'MarkerEdgeColor', 'none');
for iExample = 1:size(exampleIndices, 1)
    line([baselineFiringRates(exampleIndices(iExample)), baselineFiringRates(exampleIndices(iExample)) + 1.5], ...
    [responseFiringRates(exampleIndices(iExample)), responseFiringRates(exampleIndices(iExample)) + 50], 'Color', 'k');
        text(baselineFiringRates(exampleIndices(iExample)) + 1.5, ...
        responseFiringRates(exampleIndices(iExample)) + 50, ...
        num2str(iExample), ...
        'horizontalAlignment', 'center', ...
        'verticalAlignment',   'middle', ...
        'color',               [1, 1, 1], ...
        'fontWeight',          'bold');
end

% settings
xlabel('Baseline firing rate (Hz)');
ylabel('Response firing rate (Hz)');
set(gca, 'TickDir', 'out', 'Box', 'off');
xlim([0, 20]);
ylim([0, 100]);
yticks([0, 50, 100]);

%% plot simulated examples

% loop through simulated examples
for iExample = 1:(size(params.simulatedExampleIndex, 1) - 1)

    %% raster plot

    % define current axis
    axes(axList(simStartIdx + 2 * (iExample - 1)));

    % spike times of this example
    spikeTimes              = data.rasters{params.simulatedExampleIndex(iExample)}';

    % create rasterplot
    create_raster_plot(spikeTimes);

    % line at stimulus onset
    xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);

    % figure settings
    xlim([params.segmentStart, params.segmentEnd]);
    ylim([0, size(spikeTimes, 1) + 1]);
    set(gca, 'XColor', 'none', 'YColor', 'none');

    % title
    if iExample == 1
        title('Simulated responses');
    end

    %% firing rate plot

    % define current axis
    axes(axList(simStartIdx + 2 * (iExample - 1) + 1));

    % create firing rate plot
    create_firing_rate_plot(spikeTimes, params);

    % firing rate plot settings
    xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);
    set(gca, 'Box', 'off', 'TickDir', 'out');
    yLim                    = ceil((get(gca, 'YLim') / 10)) * 10;
    yLim                    = [0, yLim(end)];
    set(gca, 'YLim', yLim);
    yticks(yLim);
    if iExample ~= 3
        ax                      = gca;
        ax.XAxis.TickLabelColor = 'none';
    else
        xlabel('Time (s)');
        ylabel('Firing rate (Hz)');
    end

    % add example number
    hold on;
    xLimits             = xlim;
    yLimits             = ylim;
    xPos                = xLimits(1) + 0.24 * diff(xLimits);
    yPos                = yLimits(1) + 0.6 * diff(yLimits);
    scatter(xPos, yPos, ...
        150, 'o', 'filled', ...
        'MarkerFaceColor', [0, 0, 0], ...
        'MarkerEdgeColor', 'none');
    text(xPos, yPos, ...
        num2str(iExample), ...
        'horizontalAlignment', 'center', ...
        'verticalAlignment',   'middle', ...
        'color',               [1, 1, 1], ...
        'fontWeight',          'bold');
end

%% plot empirical examples

% loop through empirical examples
for iExample = 1:size(params.empiricalDataPath, 2)

    %% get data from this unit

    % this unit data
    unitData                = load(params.empiricalDataPath{1, iExample});
    unitData                = unitData.unit_data;

    % spike times of this example
    imageSpikeTimes         = unitData.spike_times_image;
    wordSpikeTimes          = unitData.spike_times_word;

    %% image raster plot

    % define current axis
    axes(axList(empRasterIdx + 4 * (iExample - 1)));

    % create rasterplot
    create_raster_plot(imageSpikeTimes);

    % line at stimulus onset
    xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);

    % figure settings
    xlim([params.segmentStart, params.segmentEnd]);
    ylim([0, size(imageSpikeTimes, 1) + 1]);
    set(gca, 'XColor', 'none', 'YColor', 'none');

    % title
    if iExample == 1
        title('Image responses');
    end

    %% image firing rate plot

    % define current axis
    axes(axList(empRasterIdx + 4 * (iExample - 1) + 1));

    % create firing rate plot
    create_firing_rate_plot(imageSpikeTimes, params);

    % firing rate plot settings
    xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);
    set(gca, 'Box', 'off', 'TickDir', 'out');
    yLim                    = ceil((get(gca, 'YLim') / 10)) * 10;
    yLim                    = [0, yLim(end)];
    set(gca, 'YLim', yLim);
    yticks(yLim);

    %% word raster plot

    % define current axis
    axes(axList(empRasterIdx + 4 * (iExample - 1) + 2));

    % create rasterplot
    create_raster_plot(wordSpikeTimes);

    % line at stimulus onset
    xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);

    % figure settings
    xlim([params.segmentStart, params.segmentEnd]);
    ylim([0, size(wordSpikeTimes, 1) + 1]);
    set(gca, 'XColor', 'none', 'YColor', 'none');

    % title
    if iExample == 1
        title('Word responses');
    end

    %% word firing rate plot

    % define current axis
    axes(axList(empRasterIdx + 4 * (iExample - 1) + 3));

    % create firing rate plot
    create_firing_rate_plot(wordSpikeTimes, params);

    % firing rate plot settings
    xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);
    set(gca, 'Box', 'off', 'TickDir', 'out');
    yLim                    = ceil((get(gca, 'YLim') / 10)) * 10;
    yLim                    = [0, yLim(end)];
    set(gca, 'YLim', yLim);
    yticks(yLim);
    ax                      = gca;
    ax.XAxis.TickLabelColor = 'none';

    %% image plot

    % image plot
    axes(axList(empImageIdx + (iExample - 1)));
    imagesc(unitData.image);
    set(gca, 'Box', 'off', 'TickDir', 'out', 'YTick', [], 'XTick', [], 'XColor', 'none', 'YColor', 'none');
    title(unitData.word);

    %% empirical unit density plots

    % density plot
    axes(axList(empDensityIdx + (iExample - 1)));
    out             = density_plot(round(unitData.spike_shapes_time, 2), unitData.spike_shapes');

    % figure settings
    if strcmp(unitData.brain_region, 'HC')
        tHandle         = title('H');
    elseif strcmp(unitData.brain_region, 'AMY')
        tHandle         = title('A');
    else
        tHandle         = title(unitData.brain_region);
    end
    set(tHandle, ...
        'color',                'w', ...
        'units',                'normalized', ...
        'horizontalAlignment',  'right', ...
        'verticalAlignment',    'top', ...
        'position',             [0.9, 0.95, 0]);
    ylim([out.lbound, out.ubound]);
    yticks([out.lbound, out.ubound]);
    if iExample == 3
        xlabel('Time (ms)');
        ylabel('Voltage (µV)');
        set(gca, 'Box', 'off', 'TickDir', 'out');
    else
        set(gca, 'Box', 'off', 'TickDir', 'out', 'XTick', [], 'XColor', 'none');
    end
end

%% figure settings

% link axes
xlim([axList(1:2); axList(4:21)], [params.segmentStart, params.segmentEnd]);
linkaxes([axList(1:2); axList(4:21)], 'x');

% font settings
set(findall(examplesFigure, '-property', 'FontName'), 'FontName', 'Arial');
set(findall(examplesFigure, '-property', 'FontSize'), 'FontSize', 8);
set(findall(examplesFigure, '-property', 'Box'), 'Box', 'off');

%% save figure

% export figure
exportgraphics(examplesFigure, fullfile(params.savePath, params.figureName), 'BackgroundColor', 'white', 'Resolution', 600);
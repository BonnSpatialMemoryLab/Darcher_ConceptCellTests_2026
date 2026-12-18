%==========================================================================
% This script generates a figure with simulated data and corresponding
% test results.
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
params.dataPath                 = fullfile(dataRoot, 'example_responses', 'uniform_sampling_with_bursts');
params.resultsPath              = fullfile(dataRoot, 'example_responses', 'uniform_sampling_with_bursts', 'test_results', 'test_results.mat');
params.savePath                 = fullfile(dataRoot, 'figures');
params.figureName               = 'Fig3_SimulationPvalues_20260217.png';
params.cticks                   = [0, 0.2, 0.4, 0.6, 0.8, 1];
params.clim                     = [0, 1];
params.baselineRange            = [0, 50];
params.responseRange            = [0, 50];
params.trialNumbers             = [5, 15; 15, 100; 100, 500];
params.binSize                  = 0.5;
params.frX                      = 0:params.binSize:params.baselineRange(1, 2);
params.frY                      = params.frX * 2 + 10;

%% data

% load data
data                            = load_data(params.dataPath);

% baseline firing rates
baselineFiringRates             = data.fr_baseline;

% response firing rates
responseFiringRates             = data.fr_response;

% trial number
trialNumber                     = data.n_trials;

% condition index
conditionIndex                  = cumsum([0, diff(baselineFiringRates) < 0]) + 1;

% sort conditions by trial number
newConditionIndex               = conditionIndex;
for iCond = 1:max(conditionIndex)
    
    % mean trial number of this condition
    meanTrialNumber                             = mean(trialNumber(conditionIndex == iCond));

    % find trial range
    thisTrialRange                              = find(meanTrialNumber > params.trialNumbers(:, 1) & ...
        meanTrialNumber < params.trialNumbers(:, 2));

    % sanity check for trial range
    if ~isscalar(thisTrialRange)
        error('No unique trial range for condition %d.', iCond);
    end

    % adjust condition index
    newConditionIndex(conditionIndex == iCond)  = thisTrialRange;
end

% update condition index
conditionIndex                  = newConditionIndex;

% test results data
results                         = load(params.resultsPath);

% sanity check for matching unit numbers
assert(numel(results.pPairedTest) == numel(baselineFiringRates), ...
    'Mismatch between number of units in data and test results.');

%% create figure

% create results figure
resultsFigure                   = figure('Units', 'centimeters', 'Position', [1, 1, 19, 14]);

% define main axis
mainAxes                        = axes('Units', 'normalized', 'Position', [0, 0, 1, 1], 'XColor', 'none', 'YColor', 'none');

% create axes of subplots
axList                          = gobjects(18, 1);

% heatmaps
axList(1)                       = axes('Units', 'centimeters', 'Position', [1.3, 9.4, 2.8, 2.8]);
axList(2)                       = axes('Units', 'centimeters', 'Position', [4.2, 9.4, 2.8, 2.8]);
axList(3)                       = axes('Units', 'centimeters', 'Position', [7.1, 9.4, 2.8, 2.8]);
axList(4)                       = axes('Units', 'centimeters', 'Position', [1.3, 5.6, 2.8, 2.8]);
axList(5)                       = axes('Units', 'centimeters', 'Position', [4.2, 5.6, 2.8, 2.8]);
axList(6)                       = axes('Units', 'centimeters', 'Position', [7.1, 5.6, 2.8, 2.8]);
axList(7)                       = axes('Units', 'centimeters', 'Position', [1.3, 1.8, 2.8, 2.8]);
axList(8)                       = axes('Units', 'centimeters', 'Position', [4.2, 1.8, 2.8, 2.8]);
axList(9)                       = axes('Units', 'centimeters', 'Position', [7.1, 1.8, 2.8, 2.8]);
axList(10)                      = axes('Units', 'centimeters', 'Position', [10.3, 9.4, 2.8, 2.8]);
axList(11)                      = axes('Units', 'centimeters', 'Position', [13.2, 9.4, 2.8, 2.8]);
axList(12)                      = axes('Units', 'centimeters', 'Position', [16.1, 9.4, 2.8, 2.8]);
axList(13)                      = axes('Units', 'centimeters', 'Position', [10.3, 5.6, 2.8, 2.8]);
axList(14)                      = axes('Units', 'centimeters', 'Position', [13.2, 5.6, 2.8, 2.8]);
axList(15)                      = axes('Units', 'centimeters', 'Position', [16.1, 5.6, 2.8, 2.8]);
axList(16)                      = axes('Units', 'centimeters', 'Position', [10.3, 1.8, 2.8, 2.8]);
axList(17)                      = axes('Units', 'centimeters', 'Position', [13.2, 1.8, 2.8, 2.8]);
axList(18)                      = axes('Units', 'centimeters', 'Position', [16.1, 1.8, 2.8, 2.8]);

% colorbar axis
cbAx                            = axes(resultsFigure, 'Units', 'centimeters', 'Position', [7.1, 1.3, 6, 0.9], 'Visible', 'off');
clim(cbAx, params.clim);
cb                              = colorbar(cbAx, 'southoutside');

% colorbar settings
cb.TickDirection                = 'out';
cb.Box                          = 'off';
cb.Ticks                        = params.cticks;
cb.Label.String                 = 'P-value';

% subfigure labels
text(mainAxes, 1.3, 12.75, 'a', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 1.3, 8.95, 'b', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 1.3, 5.15, 'c', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 10.3, 12.75, 'd', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 10.3, 8.95, 'e', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 10.3, 5.15, 'f', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');

%% plot response firing rate as a function of baseline firing rate

% loop through tests
for iTest = 1:6
    for iTrialNumber = 1:size(params.trialNumbers, 1)
        
        % updated axis counter
        cAxis           = (iTest - 1) * 3 + iTrialNumber;

        % logical index for this trial range
        isTrialRange    = conditionIndex == iTrialNumber;

        % select test
        if iTest == 1
            pValue          = results.pPairedTest(isTrialRange);
            testLabel       = 'Paired permutation test';
        elseif iTest == 2
            pValue          = results.pZeta(isTrialRange);
            testLabel       = 'ZETA-test';
        elseif iTest == 3
            pValue          = results.pMaxBin(isTrialRange);
            testLabel       = 'Bin-wise permutation test';
        elseif iTest == 4
            pValue          = results.pRanksum(isTrialRange);
            testLabel       = 'Bin-wise rank-sum test';
        elseif iTest == 5
            pValue          = results.pSignrank(isTrialRange);
            testLabel       = 'Bin-wise signed-rank test';
        elseif iTest == 6
            pValue          = 1 - results.hMedianSpikeNumber(isTrialRange);
            testLabel       = 'Median spike count test';
        end

        %% heatmap

        % bin edges
        xEdges              = params.baselineRange(1, 1):params.binSize:params.baselineRange(1, 2);
        yEdges              = params.responseRange(1, 1):params.binSize:params.responseRange(1, 2);

        % bin centers
        xCenters            = movmean(xEdges, 2, 2, 'endpoints', 'discard');
        yCenters            = movmean(yEdges, 2, 2, 'endpoints', 'discard');

        % bin indices
        [xBin, ~]           = discretize(baselineFiringRates(isTrialRange), xEdges);
        [yBin, ~]           = discretize(responseFiringRates(isTrialRange), yEdges);

        % compute p-value per bin
        pHeat               = nan(size(yEdges, 2) - 1, size(xEdges, 2) - 1);
        for iBin = 1:size(xEdges, 2) - 1
            for jBin = 1:size(yEdges, 2) - 1
                if sum(xBin == iBin & yBin == jBin) ~= 1
                    error('Expected exactly one simulation in bin (%d, %d) for test %d, trial range %d.', iBin, jBin, iTest, iTrialNumber);
                end
                pHeat(jBin, iBin) = pValue(xBin == iBin & yBin == jBin);
            end
        end

        %% plot

        % plot heatmap
        axes(axList(cAxis));
        imagesc(xCenters, yCenters, pHeat);

        % plot threshold
        hold on;
        plot(params.frX, params.frY, 'Color', [0, 0, 0], 'LineStyle', '--', 'LineWidth', 0.5);

        % settings
        set(gca, 'XColor', 'none', 'YColor', 'none', 'TickLength', [0, 0], 'TickDir', 'out', 'Box', 'off', 'YDir', 'normal');
        xlim(params.baselineRange);
        ylim(params.responseRange);
        xticks(params.baselineRange(1, 1):10:params.baselineRange(1, 2));
        yticks(params.responseRange(1, 1):10:params.responseRange(1, 2));
        clim([0, 1]);

        % title
        mainTitle = [num2str(params.trialNumbers(iTrialNumber, 1)), ' to ', ...
            num2str(params.trialNumbers(iTrialNumber, 2)), ' trials'];
        if ismember(cAxis, 2:3:17)
            title({['\bf', testLabel], mainTitle}, 'FontWeight', 'normal', 'interpreter', 'tex');
        else
            title(mainTitle, 'FontWeight', 'normal');
        end
    end
end

%% figure settings

% font settings
set(findall(resultsFigure, '-property', 'FontName'), 'FontName', 'Arial');
set(findall(resultsFigure, '-property', 'FontSize'), 'FontSize', 8);
set(findall(resultsFigure, '-property', 'Box'), 'Box', 'off');
colormap(resultsFigure, 'sky');

% add test direction
text(mainAxes, 4.4, 13.5, 'Two-sided tests', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 9, 'FontWeight', 'bold');
text(mainAxes, 13.35, 13.5, 'One-sided tests', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 9, 'FontWeight', 'bold');

% heatmap settings
axList(7).XAxis.TickLabelColor      = 'k';
axList(7).YAxis.TickLabelColor      = 'k';
axList(7).XLabel.Color              = 'k';
axList(7).XLabel.String             = 'Baseline firing rate (Hz)';
axList(7).YLabel.Color              = 'k';
axList(7).YLabel.String             = 'Response firing rate (Hz)';

%% save figure

% export figure
exportgraphics(resultsFigure, fullfile(params.savePath, params.figureName), 'BackgroundColor', 'white', 'Resolution', 600);
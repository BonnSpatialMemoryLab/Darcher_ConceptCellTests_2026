%==========================================================================
% This script generates a figure that compares the number of
% false positives and false negatives in concept cell detection for
% different statistical tests on simulated data.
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
params.dataPath                             = fullfile(dataRoot, 'example_responses', 'main_with_bursts');
params.resultsPath                          = fullfile(dataRoot, 'example_responses', 'main_with_bursts', 'test_results', 'test_results.mat');
params.savePath                             = fullfile(dataRoot, 'figures');
params.figureName                           = 'Fig4_SimulationResponses_20260217.png';
params.alphaLevel                           = 0.05;
params.numberOfPercentiles                  = 15;
params.percentiles                          = linspace(0, 100, params.numberOfPercentiles + 1);
params.clim                                 = [0, 100];
params.cticks                               = [0, 20, 40, 60, 80, 100];
params.testLabels                           = {'Paired permutation test'; ...
    'ZETA-test'; ...
    'Bin-wise permutation test'; ...
    'Bin-wise rank-sum test'; ...
    'Bin-wise signed-rank test'; ...
    'Median spike count test'};
params.testColors                           = [0, 0.4470, 0.7410; 0.9290, 0.6940, 0.1250; 0.3010, 0.7450, 0.9330; 0.4940, 0.1840, 0.5560; 0.4660, 0.6740, 0.1880; 0.8500, 0.3250, 0.0980];

%% data

% load data
data                                        = load_data(params.dataPath);

% is simulated responses
isResponse                                  = logical(str2double(data.response))';

% results data
results                                     = load(params.resultsPath);

% sanity check for matching unit numbers
assert(numel(results.pPairedTest) == numel(isResponse), ...
    'Mismatch between number of units in data and test results.');

%% percentile splits

% number of trials
numberOfTrials                              = cellfun(@(x) size(x, 2), data.rasters);

% baseline firing rates
baselineFiringRates                         = data.fr_baseline;

% percentile split - number of trials
numberOfTrialsPercentiles                   = floor(prctile(numberOfTrials, params.percentiles));

% percentile split - baseline firing rates
baselineFRPercentiles                       = prctile(baselineFiringRates, params.percentiles);

%% create results figure

% figure
resultsFigure       = figure('Units', 'centimeters', 'Position', [1, 1, 19, 14.5], 'Color', 'w');

% define main axis
mainAxes            = axes('Units', 'normalized', 'Position', [0, 0, 1, 1], 'XColor', 'none', 'YColor', 'none');

% create axes of subplots
axList              = gobjects(16, 1);

%% axes

% heatmaps
axList(1)           = axes('Units', 'centimeters', 'Position', [1, 5, 2.8, 2.8]);
axList(2)           = axes('Units', 'centimeters', 'Position', [3.9, 5, 2.8, 2.8]);
axList(3)           = axes('Units', 'centimeters', 'Position', [7.1, 5, 2.8, 2.8]);
axList(4)           = axes('Units', 'centimeters', 'Position', [10, 5, 2.8, 2.8]);
axList(5)           = axes('Units', 'centimeters', 'Position', [13.2, 5, 2.8, 2.8]);
axList(6)           = axes('Units', 'centimeters', 'Position', [16.1, 5, 2.8, 2.8]);
axList(7)           = axes('Units', 'centimeters', 'Position', [1, 1, 2.8, 2.8]);
axList(8)           = axes('Units', 'centimeters', 'Position', [3.9, 1, 2.8, 2.8]);
axList(9)           = axes('Units', 'centimeters', 'Position', [7.1, 1, 2.8, 2.8]);
axList(10)          = axes('Units', 'centimeters', 'Position', [10, 1, 2.8, 2.8]);
axList(11)          = axes('Units', 'centimeters', 'Position', [13.2, 1, 2.8, 2.8]);
axList(12)          = axes('Units', 'centimeters', 'Position', [16.1, 1, 2.8, 2.8]);

% line plots
axList(13)          = axes('Units', 'centimeters', 'Position', [1.1, 11, 3.5, 2.8]);
axList(14)          = axes('Units', 'centimeters', 'Position', [5.7, 11, 3.5, 2.8]);
axList(15)          = axes('Units', 'centimeters', 'Position', [10.7, 11, 3.5, 2.8]);
axList(16)          = axes('Units', 'centimeters', 'Position', [15.3, 11, 3.5, 2.8]);

% colorbar axis
cbAx                    = axes(resultsFigure, 'Units', 'centimeters', 'Position', [7.2, 0.5, 5.6, 1], 'Visible', 'off');
clim(cbAx, params.clim);
cb                      = colorbar(cbAx, 'southoutside');

% line plot labels
annotation(resultsFigure, 'textbox', [0.11, 0.97, 0.3, 0.03], ...
    'String', 'Effect of trial number', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', ...
    'LineStyle', 'none', 'FontSize', 8, 'FontWeight', 'bold');
annotation(resultsFigure, 'textbox', [0.62, 0.97, 0.3, 0.03], ...
    'String', 'Effect of baseline firing', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', ...
    'LineStyle', 'none',  'FontSize', 8, 'FontWeight', 'bold');

% subfigure labels
text(mainAxes, 0, 14.28, 'a', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 9.5, 14.28, 'b', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 0, 8.58, 'c', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');

%% axis settings

% percentile axis
percentileVals      = 1:params.numberOfPercentiles;
percentileTicks     = ([percentileVals, percentileVals(end) + 1] - 0.5);

% heatmap settings
set(axList(1:12), 'XColor', 'none', 'YColor', 'none', 'TickLength', [0, 0], 'Box', 'off');
set(axList(7), 'XTick', percentileTicks, 'XTickLabel', numberOfTrialsPercentiles, ...
    'YTick', percentileTicks, 'YTickLabel', round(baselineFRPercentiles, 1));
axList(7).XAxis.TickLabelColor      = 'k';
axList(7).YAxis.TickLabelColor      = 'k';
axList(7).XLabel.Color              = 'k';
axList(7).XLabel.String             = 'Number of trials';
axList(7).YLabel.Color              = 'k';
axList(7).YLabel.String             = 'Baseline firing rate (Hz)';

% line plot settings
axList(13).XLabel.String            = 'Number of trials';
axList(13).YLabel.String            = 'False positives (%)';
axList(14).XLabel.String            = 'Number of trials';
axList(14).YLabel.String            = 'False negatives (%)';
axList(15).XLabel.String            = 'Baseline firing rates (Hz)';
axList(15).YLabel.String            = 'False positives (%)';
axList(16).XLabel.String            = 'Baseline firing rates (Hz)';
axList(16).YLabel.String            = 'False negatives (%)';

% set hold on
for iAx = 13:16
    axes(axList(iAx));
    hold on;
end

% set x-axis
set(axList(13), 'XTick', percentileTicks, 'XTickLabel', numberOfTrialsPercentiles);
set(axList(14), 'XTick', percentileTicks, 'XTickLabel', numberOfTrialsPercentiles, 'YTick', params.cticks);
set(axList(15), 'XTick', percentileTicks, 'XTickLabel', round(baselineFRPercentiles, 1));
set(axList(16), 'XTick', percentileTicks, 'XTickLabel', round(baselineFRPercentiles, 1), 'YTick', params.cticks);

%% plot results for different tests

% bin labels for printing
trialEdges                          = numberOfTrialsPercentiles(:);
baselineEdges                       = baselineFRPercentiles(:);
trialBinLabels                      = compose('%d-%d', [[trialEdges(1); trialEdges(2:(end - 1)) + 1], trialEdges(2:end)]);
baselineBinLabels                   = compose('%.1f-%.1f', [baselineEdges(1:(end - 1)), baselineEdges(2:end)]);

% preallocate
falsePositivesPlotHandles           = gobjects(size(params.testLabels));
cAxis                               = 1;

% loop through tests
for iTest = 1:size(params.testLabels, 1)

    % select test
    switch iTest
        case 1; testDecision = results.pPairedTest      < params.alphaLevel;
        case 2; testDecision = results.pZeta            < params.alphaLevel;
        case 3; testDecision = results.pMaxBin          < params.alphaLevel;
        case 4; testDecision = results.pRanksum         < params.alphaLevel;
        case 5; testDecision = results.pSignrank        < params.alphaLevel;
        case 6; testDecision = results.hMedianSpikeNumber;
        otherwise
            error('Unexpected test index %d.', iTest);
    end

    % preallocate tables
    falsePositives              = NaN(params.numberOfPercentiles, params.numberOfPercentiles);
    falsePositivesTrialNumber   = NaN(params.numberOfPercentiles, 1);
    falsePositivesBaselineFR    = NaN(params.numberOfPercentiles, 1);
    falseNegatives              = NaN(params.numberOfPercentiles, params.numberOfPercentiles);
    falseNegativesTrialNumber   = NaN(params.numberOfPercentiles, 1);
    falseNegativesBaselineFR    = NaN(params.numberOfPercentiles, 1);

    % fill tables
    for iNum = 1:params.numberOfPercentiles

        % index for this number of trials with inclusive upper edge
        isThisNumberOfTrials                = (numberOfTrials > numberOfTrialsPercentiles(iNum) | iNum == 1) & ...
            numberOfTrials <= numberOfTrialsPercentiles(iNum + 1);

        % failure cases as a function of trial number
        falsePositivesTrialNumber(iNum, 1)  = sum(~isResponse(isThisNumberOfTrials) & testDecision(isThisNumberOfTrials) == 1) / sum(~isResponse(isThisNumberOfTrials)) * 100; % percentage
        falseNegativesTrialNumber(iNum, 1)  = sum(isResponse(isThisNumberOfTrials) & testDecision(isThisNumberOfTrials) ~= 1) / sum(isResponse(isThisNumberOfTrials)) * 100; % percentage

        for iFR = 1:params.numberOfPercentiles

            % index for this baseline firing rate with inclusive last bin
            isThisFR                            = baselineFiringRates >= baselineFRPercentiles(iFR) & ...
                (baselineFiringRates < baselineFRPercentiles(iFR + 1) | iFR == params.numberOfPercentiles);

            % index for this number of trials and this baseline firing rate
            isThisCondition                     = isThisNumberOfTrials & isThisFR;

            % failure cases as a function of baseline firing rate
            falsePositivesBaselineFR(iFR, 1)    = sum(~isResponse(isThisFR) & testDecision(isThisFR) == 1) / sum(~isResponse(isThisFR)) * 100; % percentage
            falseNegativesBaselineFR(iFR, 1)    = sum(isResponse(isThisFR) & testDecision(isThisFR) ~= 1) / sum(isResponse(isThisFR)) * 100; % percentage

            % failure cases as a function of trial number and baseline firing rate
            falsePositives(iFR, iNum)           = sum(~isResponse(isThisCondition) & testDecision(isThisCondition) == 1) / sum(~isResponse(isThisCondition)) * 100; % percentage
            falseNegatives(iFR, iNum)           = sum(isResponse(isThisCondition) & testDecision(isThisCondition) ~= 1) / sum(isResponse(isThisCondition)) * 100; % percentage
        end
    end

    % print error rates by number of trials
    fprintf('\n%s\n', params.testLabels{iTest, 1});
    disp(table(trialBinLabels, round(falsePositivesTrialNumber, 1), round(falseNegativesTrialNumber, 1), ...
        'VariableNames', {'numberOfTrials', 'falsePositivesPercent', 'falseNegativesPercent'}));

    % print error rates by baseline firing rate
    disp(table(baselineBinLabels, round(falsePositivesBaselineFR, 1), round(falseNegativesBaselineFR, 1), ...
        'VariableNames', {'baselineFiringRateInHz', 'falsePositivesPercent', 'falseNegativesPercent'}));

    % print extremes with their bins
    errorRates          = {falsePositivesTrialNumber, falseNegativesTrialNumber, falsePositivesBaselineFR, falseNegativesBaselineFR};
    errorNames          = {'False positives by trials', 'False negatives by trials', 'False positives by baseline', 'False negatives by baseline'};
    errorLabels         = {trialBinLabels, trialBinLabels, baselineBinLabels, baselineBinLabels};
    for iRate = 1:numel(errorRates)

        % minimum and maximum of this error rate
        [minRate, minIdx]   = min(errorRates{iRate});
        [maxRate, maxIdx]   = max(errorRates{iRate});
        fprintf('%s: min %.1f %% at %s, max %.1f %% at %s\n', errorNames{iRate}, ...
            minRate, errorLabels{iRate}{minIdx}, maxRate, errorLabels{iRate}{maxIdx});
    end

    % print mean error rates across all samples
    meanFalsePositives  = sum(~isResponse & testDecision == 1) / sum(~isResponse) * 100; % percentage
    meanFalseNegatives  = sum(isResponse & testDecision ~= 1) / sum(isResponse) * 100; % percentage
    fprintf('Mean: false positives %.1f %%, false negatives %.1f %%\n', meanFalsePositives, meanFalseNegatives);

    % false positives
    axes(axList(cAxis));
    imagesc('XData', percentileVals, 'YData', percentileVals, 'CData', falsePositives);
    set(gca, 'YDir', 'normal');
    title('False positives', 'FontWeight', 'normal');
    set(gca, 'CLim', params.clim);

    % update axis counter
    cAxis   = cAxis + 1;

    % false negatives
    axes(axList(cAxis));
    imagesc('XData', percentileVals, 'YData', percentileVals, 'CData', falseNegatives);
    set(gca, 'YDir', 'normal');
    title('False negatives', 'FontWeight', 'normal');
    set(gca, 'XColor', 'none', 'YColor', 'none', 'TickLength', [0, 0], 'Box', 'off');
    set(gca, 'CLim', params.clim);

    % title
    fpAx                                    = axList(cAxis - 1);
    fnAx                                    = axList(cAxis);
    fpPix                                   = getpixelposition(fpAx, true);
    fnPix                                   = getpixelposition(fnAx, true);
    figPix                                  = getpixelposition(resultsFigure, true);
    figW                                    = figPix(3);
    figH                                    = figPix(4);
    pairLeft                                = fpPix(1) / figW;
    pairRight                               = (fnPix(1) + fnPix(3)) / figW;
    pairTop                                 = (fpPix(2) + fpPix(4)) / figH;
    pairWidth                               = pairRight - pairLeft;
    annotation(resultsFigure, 'textbox', [pairLeft, pairTop + 0.02, pairWidth, 0.03], ...
        'String', params.testLabels{iTest, 1}, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
        'LineStyle', 'none', 'FontSize', 8, 'FontWeight', 'bold');

    % update axis counter
    cAxis   = cAxis + 1;

    %% line plots

    % number of trials - false positives
    axes(axList(13));
    falsePositivesPlotHandles(iTest, 1) = plot(percentileVals, falsePositivesTrialNumber, 'Color', params.testColors(iTest, :), 'LineWidth', 1.5);
    ylim([0, 8]);

    % number of trials - false negatives
    axes(axList(14));
    plot(percentileVals, falseNegativesTrialNumber, 'Color', params.testColors(iTest, :), 'LineWidth', 1.5);
    ylim([0, 100]);

    % baseline firing rates - false positives
    axes(axList(15));
    plot(percentileVals, falsePositivesBaselineFR, 'Color', params.testColors(iTest, :), 'LineWidth', 1.5);
    ylim([0, 20]);

    % baseline firing rates - false negatives
    axes(axList(16));
    plot(percentileVals, falseNegativesBaselineFR, 'Color', params.testColors(iTest, :), 'LineWidth', 1.5);
    ylim([0, 100]);
end

%% final settings

% legend
legendOrder                 = [1, 4, 2, 5, 3, 6];
reorderedHandles            = falsePositivesPlotHandles(legendOrder);
reorderedLabels             = params.testLabels(legendOrder);
lgd                         = legend(reorderedHandles, reorderedLabels, 'numColumns', 3);
set(lgd, 'units','centimeters', 'position', [5.6, 9.5, 8, 0], 'box', 'off');

% font settings
set(axList(13:16), 'XLim', [percentileTicks(1), percentileTicks(end)], 'TickDir', 'out', 'Box', 'off');
set(findall(resultsFigure, '-property', 'FontName'), 'FontName', 'Arial');
set(findall(resultsFigure, '-property', 'FontSize'), 'FontSize', 8);
set(findall(resultsFigure, '-property', 'Box'), 'Box', 'off');
colormap(resultsFigure, sky);
axList(7).XAxis.FontSize        = 5.5;
axList(7).YAxis.FontSize        = 5.5;
axList(7).XAxis.Label.FontSize  = 8;
axList(7).YAxis.Label.FontSize  = 8;

% colorbar settings
cb.TickDirection        = 'out';
cb.Box                  = 'off';
cb.Ticks                = params.cticks;
cb.TickLabels           = compose('%.0f%%', cb.Ticks);

%% figure export

% save figure
exportgraphics(resultsFigure, fullfile(params.savePath, params.figureName), 'BackgroundColor', 'white', 'Resolution', 600);
%==========================================================================
% This script generates a figure with specific failure cases for
% empirical data.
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
params.exampleUnitPath                      = fullfile(dataRoot, 'example_responses', 'empirical_concept_cell_test_results', 'empirical_failure_cases_data');
params.savePath                             = fullfile(dataRoot, 'figures');
params.figureName                           = 'Fig5_EmpiricalFailureCases_20260409.png';
params.numberOfSurrogates                   = 10000; % number of surrogates for permutation tests
params.randomSeed                           = 1; % fixed random seed
params.alphaLevel                           = 0.05;
params.tests                                = {'PairedTest', 'Zeta', 'MaxBin', 'Ranksum', 'Signrank', 'MedianSpikeNumber'};
params.testHeadings                         = {'Paired permutation test', 'ZETA-test', 'Bin-wise permutation test', 'Bin-wise rank-sum test', 'Bin-wise signed-rank test', 'Median spike count test'};
params.exampleUnits                         = ...
    [3, 3, 33; 1, 2, 14; ...
    17, 2, 28; 17, 1, 0; ...
    1, 3, 29; NaN, NaN, NaN; ...
    3, 1, 51; 1, 1, 0; ...
    2, 1, 84; 15, 1, 54; ...
    NaN, NaN, NaN; 1, 1, 0];
params.binDuration                          = 0.05; % bin size for statistical tests in seconds
params.smoothingWindow                      = 5; % number of bins for smoothing
params.smoothingWindowPlot                  = 5; % number of bins for smoothing in firing rate plot
params.segmentStart                         = -2; % time of segment of interest onset in seconds
params.segmentEnd                           = 2; % time of segment of interest offset in seconds
params.baselineStart                        = -1; % time of baseline onset in seconds
params.baselineEnd                          = 0; % time of baseline offset in seconds
params.stimulusStart                        = 0; % time of stimulus onset in seconds
params.stimulusEnd                          = 1; % time of stimulus offset in seconds
params.responseWindowStart                  = 0.1; % time of earliest expected response onset in seconds
params.responseWindowEnd                    = 0.9; % time of latest expected response offset in seconds
params.medianSpikeNumberBaselineStart       = -0.7; % time of baseline onset in seconds (for median spike number test)
params.medianSpikeNumberBaselineEnd         = 0; % time of baseline offset in seconds (for median spike number test)
params.medianSpikeNumberStimulusStart       = 0.2; % time of stimulus onset in seconds (for median spike number test)
params.medianSpikeNumberStimulusEnd         = 0.9; % time of stimulus offset in seconds (for median spike number test)
params.medianSpikeNumberMeanStdThreshold    = 5; % median number of spikes threshold: number of standard deviations from baseline mean (for median spike number test)
params.medianSpikeNumberMinimum             = 2; % median number of spikes threshold: absolute number of spikes (for median spike number test)
params.segmentBinEdges                      = params.segmentStart:params.binDuration:params.segmentEnd; % segment bin edges in seconds
params.segmentBinCenters                    = movmean(params.segmentBinEdges, 2, 2, 'endpoints', 'discard'); % segment bin centers in seconds
params.isBaselineOrStimulusBin              = params.segmentBinCenters >= params.baselineStart & params.segmentBinCenters < params.stimulusEnd; % index for baseline and stimulus bins
params.baselineAndStimulusBinCenters        = params.segmentBinCenters(params.isBaselineOrStimulusBin); % bin centers of baseline and stimulus bins
params.isBaselineBin                        = params.baselineAndStimulusBinCenters >= params.baselineStart & params.baselineAndStimulusBinCenters < params.baselineEnd; % index for baseline bins
params.isResponseBin                        = params.baselineAndStimulusBinCenters >= params.responseWindowStart & params.baselineAndStimulusBinCenters < params.responseWindowEnd; % index for response bins

% fix random seed
rng(params.randomSeed);

%% figure

% create examples figure
examplesFigure      = figure('Units', 'centimeters', 'Position', [1, 1, 19, 11]);

% define main axis
mainAxes            = axes('Units', 'normalized', 'Position', [0, 0, 1, 1], 'XColor', 'none', 'YColor', 'none');

% create axes of subplots
axList              = gobjects(24, 1);

%% axes
% plots
axList(1)           = axes('Units', 'centimeters', 'Position', [1, 7, 2.4, 2.4]);
axList(2)           = axes('Units', 'centimeters', 'Position', [1, 6, 2.4, 1]);
axList(3)           = axes('Units', 'centimeters', 'Position', [3.9, 7, 2.4, 2.4]);
axList(4)           = axes('Units', 'centimeters', 'Position', [3.9, 6, 2.4, 1]);
axList(5)           = axes('Units', 'centimeters', 'Position', [7.2, 7, 2.4, 2.4]);
axList(6)           = axes('Units', 'centimeters', 'Position', [7.2, 6, 2.4, 1]);
axList(7)           = axes('Units', 'centimeters', 'Position', [10.1, 7, 2.4, 2.4]);
axList(8)           = axes('Units', 'centimeters', 'Position', [10.1, 6, 2.4, 1]);
axList(9)           = axes('Units', 'centimeters', 'Position', [13.4, 7, 2.4, 2.4]);
axList(10)          = axes('Units', 'centimeters', 'Position', [13.4, 6, 2.4, 1]);
axList(11)          = axes('Units', 'centimeters', 'Position', [16.3, 7, 2.4, 2.4]);
axList(12)          = axes('Units', 'centimeters', 'Position', [16.3, 6, 2.4, 1]);
axList(13)          = axes('Units', 'centimeters', 'Position', [1, 1.8, 2.4, 2.4]);
axList(14)          = axes('Units', 'centimeters', 'Position', [1, 0.8, 2.4, 1]);
axList(15)          = axes('Units', 'centimeters', 'Position', [3.9, 1.8, 2.4, 2.4]);
axList(16)          = axes('Units', 'centimeters', 'Position', [3.9, 0.8, 2.4, 1]);
axList(17)          = axes('Units', 'centimeters', 'Position', [7.2, 1.8, 2.4, 2.4]);
axList(18)          = axes('Units', 'centimeters', 'Position', [7.2, 0.8, 2.4, 1]);
axList(19)          = axes('Units', 'centimeters', 'Position', [10.1, 1.8, 2.4, 2.4]);
axList(20)          = axes('Units', 'centimeters', 'Position', [10.1, 0.8, 2.4, 1]);
axList(21)          = axes('Units', 'centimeters', 'Position', [13.4, 1.8, 2.4, 2.4]);
axList(22)          = axes('Units', 'centimeters', 'Position', [13.4, 0.8, 2.4, 1]);
axList(23)          = axes('Units', 'centimeters', 'Position', [16.3, 1.8, 2.4, 2.4]);
axList(24)          = axes('Units', 'centimeters', 'Position', [16.3, 0.8, 2.4, 1]);

% subfigure labels
text(mainAxes, 0.6, 10.48, 'a', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 6.8, 10.48, 'b', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 13, 10.48, 'c', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 0.6, 5.23, 'd', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 6.8, 5.23, 'e', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 13, 5.23, 'f', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');

%% plot examples

% example units directory
unitDir     = dir(fullfile(params.exampleUnitPath, '*Unit*.mat'));
unitNames   = {unitDir.name}';

% loop through examples
cAxis = 1;
for iExample = 1:size(params.exampleUnits, 1)

    % test title
    if mod(iExample, 2) > 0

        % title
        fpAx                                    = axList(cAxis);
        fnAx                                    = axList(cAxis + 2);
        fpPix                                   = getpixelposition(fpAx, true);
        fnPix                                   = getpixelposition(fnAx, true);
        figPix                                  = getpixelposition(examplesFigure, true);
        figW                                    = figPix(3);
        figH                                    = figPix(4);
        pairLeft                                = fpPix(1) / figW;
        pairRight                               = (fnPix(1) + fnPix(3)) / figW;
        pairTop                                 = (fpPix(2) + fpPix(4)) / figH;
        pairWidth                               = pairRight - pairLeft;
        annotation(examplesFigure, 'textbox', [pairLeft, pairTop + 0.06, pairWidth, 0.03], ...
            'String', params.testHeadings{1, ceil(iExample / 2)}, 'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'bottom', 'LineStyle', 'none', ...
            'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
    end

    % skip, if not observed
    if any(isnan(params.exampleUnits(iExample, :)))
        axes(axList(cAxis));
        if mod(iExample, 2) == 0
            title(axList(cAxis), {'False negative', '(not observed)'}, 'FontWeight', 'normal');
        else
            title(axList(cAxis), {'False positive', '(not observed)'}, 'FontWeight', 'normal');
        end
        axis off;
        cAxis = cAxis + 1;
        axes(axList(cAxis));
        axis off;
        cAxis = cAxis + 1;
        continue;
    end

    % find file of this unit
    isThisUnit                          = contains(unitNames, ['Unit_', ...
        num2str(params.exampleUnits(iExample, 1)), '_', ...
        num2str(params.exampleUnits(iExample, 2)), '_', ...
        num2str(params.exampleUnits(iExample, 3)), '_']) & ...
        contains(unitNames, params.tests{1, ceil(iExample / 2)});
    assert(sum(isThisUnit) == 1, 'Expected exactly one file for example %d.', iExample);

    % load data from this unit
    thisUnitName                        = unitNames{isThisUnit};
    thisUnit                            = load(fullfile(params.exampleUnitPath, thisUnitName));
    thisUnit                            = thisUnit.unit_data;
    spikeTimes                          = thisUnit.spike_times;
    isStimulusTrial                     = thisUnit.isStimulusTrial;

    % check, that unit does not have a negative response
    [~, tVal] = paired_permutation_test(spikeTimes, isStimulusTrial, params);
    if tVal < 0
        warning(['Example ', num2str(iExample), ' might be a negative response']);
    end

    % example-specific settings
    if contains(thisUnitName, 'FalsePositive')
        exampleType     = 'False positive';
    elseif contains(thisUnitName, 'FalseNegative')
        exampleType     = 'False negative';
    else
        error('Filename "%s" contains neither FalsePositive nor FalseNegative.', thisUnitName);
    end
    if contains(thisUnitName, 'PairedTest')
        pValue          = paired_permutation_test(spikeTimes, isStimulusTrial, params).bothTails;
    elseif contains(thisUnitName, 'Zeta')
        pValue          = zeta_test(spikeTimes, isStimulusTrial, params);
    elseif contains(thisUnitName, 'MaxBinTest')
        pValue          = binwise_permutation_test(spikeTimes, isStimulusTrial, params).bothTails;
    elseif contains(thisUnitName, 'RanksumTest')
        pValue          = binwise_ranksum_test(spikeTimes, isStimulusTrial, params);
    elseif contains(thisUnitName, 'SignrankTest')
        pValue          = binwise_signed_rank_test(spikeTimes, isStimulusTrial, params);
    elseif contains(thisUnitName, 'MedianSpikeNumberTest')
        pValue          = 1 - median_number_of_spikes_test(spikeTimes, isStimulusTrial, params);
    else
        error('Filename "%s" does not contain test.', thisUnitName);
    end

    % sanity check that test decision matches example type
    if (pValue < params.alphaLevel) ~= strcmp(exampleType, 'False positive')
        error('Test decision of example %d does not match its example type.', iExample);
    end

    % p-value for title
    pVal                = num2str(pValue, 2);

    % create raster plot
    axes(axList(cAxis));
    create_raster_plot(spikeTimes(isStimulusTrial));

    % line at stimulus onset
    xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);

    % raster plot settings
    xlim([params.segmentStart, params.segmentEnd]);
    ylim([0, size(spikeTimes(isStimulusTrial), 1) + 1]);
    set(gca, 'XColor', 'none', 'YColor', 'none');

    % example title
    if ~contains(thisUnitName, 'MedianSpikeNumberTest')
        title(axList(cAxis), {exampleType, ['({\itP} = ', pVal, ')']}, 'FontWeight', 'normal');
    else
        title(axList(cAxis), {exampleType, ''}, 'FontWeight', 'normal');
    end

    % update axis counter
    cAxis = cAxis + 1;

    % create firing rate plot
    axes(axList(cAxis));
    create_firing_rate_plot(spikeTimes(isStimulusTrial), params);

    % firing rate plot settings
    xline(params.stimulusStart, 'LineWidth', 1, 'LineStyle', '-', 'Color', [1, 0.2, 0, 0.7]);
    set(gca, 'Box', 'off', 'TickDir', 'out');
    xlim([params.segmentStart, params.segmentEnd]);
    yLim                    = ceil((get(gca, 'YLim') / 10)) * 10;
    yLim                    = [0, yLim(end)];
    set(gca, 'YLim', yLim);
    yticks(yLim);
    if iExample == 7
        xlabel('Time (s)');
        ylabel('Firing rate (Hz)');
    else
        ax                      = gca;
        ax.XAxis.TickLabelColor = 'none';
    end

    % update axis counter
    cAxis = cAxis + 1;
end

%% figure settings

% link axes
xlim(axList(3:2:end), [params.segmentStart, params.segmentEnd]);
linkaxes(axList(3:2:end), 'x');

% font settings
set(findall(examplesFigure, '-property', 'FontName'), 'FontName', 'Arial');
set(findall(examplesFigure, '-property', 'FontSize'), 'FontSize', 8);
colormap(examplesFigure, 'sky');

%% save figure

% export figure as vector graphic
exportgraphics(examplesFigure, fullfile(params.savePath, params.figureName), 'BackgroundColor', 'white', 'Resolution', 600);
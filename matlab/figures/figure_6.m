%==========================================================================
% This script generates a figure comparing the different tests.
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
params                  = struct();
params.empiricalData    = fullfile(dataRoot, 'example_responses', 'empirical_concept_cell_test_results', 'positiveTestMatrix.mat');
params.simulatedData    = fullfile(dataRoot, 'example_responses', 'main_with_bursts', 'test_results', 'test_results.mat');
params.simDataPath      = fullfile(dataRoot, 'example_responses', 'main_with_bursts');
params.savePath         = fullfile(dataRoot, 'figures');
params.figureName       = 'Fig6_Comparison_20260409.png';
params.tests            = {'PairedTest', 'Zeta', 'MaxBin', 'Ranksum', 'Signrank', 'MedianSpikeNumber'};
params.testHeadings     = {'Paired permutation test', 'ZETA-test', 'Bin-wise permutation test', 'Bin-wise rank-sum test', 'Bin-wise signed-rank test', 'Median spike count test'};
params.clim             = [0, 100];

%% data

% load empirical data
empRes                  = load(params.empiricalData);
testMatrixEmp           = empRes.testTable;
testMatrixEmp           = testMatrixEmp(:, params.tests);
testMatrixEmp           = table2array(testMatrixEmp);

% load simulated data
simRes                  = load(params.simulatedData);
testMatrixSim           = cat(2, simRes.hPairedTest, simRes.hZeta, simRes.hMaxBin, simRes.hRanksum, simRes.hSignrank, simRes.hMedianSpikeNumber);

% load simulated data response classification
data                    = load_data(params.simDataPath);
isResponseSimulated     = logical(str2double(data.response))';

% sanity check for matching unit numbers
assert(size(testMatrixSim, 1) == numel(isResponseSimulated), ...
    'Mismatch between number of units in data and test results.');

%% compute positive predictive value

% loop through tests
ppValue                 = NaN(1, size(params.testHeadings, 2));
for iTest = 1:size(params.testHeadings, 2)

    % positive predictive value
    ppValue(1, iTest)       = sum(isResponseSimulated(testMatrixSim(:, iTest) == 1)) / sum(testMatrixSim(:, iTest), 'omitnan');
end

% display positive predictive values
for iTest = 1:size(params.testHeadings, 2)
    fprintf('Positive predictive value of %s: %.3f\n', params.testHeadings{1, iTest}, ppValue(1, iTest));
end

%% figure

% create examples figure
examplesFigure      = figure('Units', 'centimeters', 'Position', [1, 1, 19, 13.5]);

% define main axis
mainAxes            = axes('Units', 'normalized', 'Position', [0, 0, 1, 1], 'XColor', 'none', 'YColor', 'none');

% create axes of subplots
axList              = gobjects(8, 1);

%% axes

% first plots
axList(1)           = axes('Units', 'centimeters', 'Position', [4.3, 6.7, 5.3, 5.3]);
axList(2)           = axes('Units', 'centimeters', 'Position', [13.8, 6.7, 5.3, 5.3]);
axList(3)           = axes('Units', 'centimeters', 'Position', [1, 6.7, 2.8, 5.3]);
axList(4)           = axes('Units', 'centimeters', 'Position', [10.5, 6.7, 2.8, 5.3]);
cbAxis              = axes('Units', 'centimeters', 'Position', [1, 1.38, 3.2, 0.2], 'Visible', 'off');

% additional plots
axList(5)           = axes('Units', 'centimeters', 'Position', [1, 2, 2.7, 2.7]);
axList(6)           = axes('Units', 'centimeters', 'Position', [5.52, 2, 2.7, 2.7]);
axList(7)           = axes('Units', 'centimeters', 'Position', [10.5, 2, 2.7, 2.7]);
axList(8)           = axes('Units', 'centimeters', 'Position', [15.02, 2, 2.7, 2.7]);

% subfigure labels
text(mainAxes, 0.05, 13.03, 'a', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 9.5, 13.03, 'b', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 0.05, 5.63, 'c', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 9.5, 5.63, 'd', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold');
text(mainAxes, 4.8, 13, 'Simulated data', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
text(mainAxes, 14.3, 13, 'Empirical data', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
text(mainAxes, 4.8, 5.6, 'Simulated data', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
text(mainAxes, 14.3, 5.6, 'Empirical data', 'Units', 'centimeters', 'FontName', 'Arial', 'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');

% maxtrix labels
labelPositions = [5, 0.8; 10, 0.8; 14.5, 0.8; 5, 0.4; 10, 0.4; 14.5, 0.4];
for iTest = 1:size(params.testHeadings, 2)
    text(mainAxes, labelPositions(iTest, 1), labelPositions(iTest, 2), ...
        [num2str(iTest), ': ', params.testHeadings{1, iTest}], ...
        'Units', 'centimeters', ...
        'HorizontalAlignment', 'left', ...
        'VerticalAlignment', 'middle', ...
        'FontWeight', 'normal', 'FontSize', 8);
end

%% plot test overview

% loop through simulated and empirical data
agreeRatio              = cell(1, 2);
agreementMatrixCol      = cell(1, 2);
agreementMatrixRow      = cell(1, 2);
for iData = 1:2

    % choose data
    if iData == 1
        testMatrix      = testMatrixSim;
    elseif iData == 2
        testMatrix      = testMatrixEmp;
    end

    % agreement matrix between tests
    agreeRatio{1, iData}            = zeros(size(testMatrix, 2), size(testMatrix, 2));
    agreementMatrixCol{1, iData}    = zeros(size(testMatrix, 2), size(testMatrix, 2));
    agreementMatrixRow{1, iData}    = zeros(size(testMatrix, 2), size(testMatrix, 2));
    for iCol = 1:size(testMatrix, 2)
        colMask         = testMatrix(:, iCol) == 1;
        for iRow = 1:size(testMatrix, 2)
            rowMask                                     = testMatrix(:, iRow) == 1;
            agreeRatio{1, iData}(iRow, iCol)            = nnz(colMask & rowMask) / size(testMatrix, 1) * 100; % percent
            if iCol > iRow
                agreeRatio{1, iData}(iRow, iCol)            = NaN;
            end
            if iCol ~= iRow
                agreementMatrixCol{1, iData}(iRow, iCol) = nnz(colMask & rowMask) / nnz(colMask) * 100; % percent
                agreementMatrixRow{1, iData}(iCol, iRow) = nnz(~colMask & ~rowMask) / nnz(~rowMask) * 100; % percent
            else
                agreementMatrixCol{1, iData}(iRow, iCol) = NaN;
                agreementMatrixRow{1, iData}(iCol, iRow) = NaN;
            end
        end
    end

    % plot bars
    axes(axList(iData + 2));
    responses   = diag(agreeRatio{1, iData});
    colorMap    = sky;
    colorMapIdx = round(responses / range(params.clim) * size(colorMap, 1));
    colorMapIdx(colorMapIdx > size(colorMap, 1))    = size(colorMap, 1);
    colorMapIdx(colorMapIdx == 0)                   = 1;
    barColors   = colorMap(colorMapIdx, :);
    b           = barh(responses, 'FaceColor', 'flat');
    b.CData     = barColors;
    set(axList(iData + 2), 'YDir', 'reverse', 'XLim', [0, ceil(max(responses) / 20) * 20], 'Box', 'off', 'TickDir', 'out');
    ylim([0.5, size(responses, 1) + 0.5]);
    if iData == 1
        xticks(0:20:60);
        xticklabels({'0%','20%','40%','60%'});
        set(axList(iData + 2), 'XTickLabelRotation', 0);
    elseif iData == 2
        xticks(0:10:20);
        xticklabels({'0%','10%','20%'});
    end
    t1                  = title({'Data classified', 'as response (%)'}, 'FontWeight', 'normal', 'FontSize', 8);
    t1.Position(1)      = t1.Position(1) - 0.6;

    % plot percentages as text inside the bar, at the left
    for iBar = 1:length(responses)
        text(0.07 * diff(get(axList(iData + 2), 'XLim')), ...
            iBar, num2str(round(responses(iBar), 2, 'significant')), ...
            'HorizontalAlignment', 'left', ...
            'VerticalAlignment', 'middle', ...
            'Parent', axList(iData + 2), 'FontSize', 8);
    end

    % plot heatmap
    axes(axList(iData));
    imagesc(agreeRatio{1, iData});
    set(axList(iData), 'Clim', params.clim);
    set(axList(iData), 'TickDir', 'out', 'XColor', 'none', 'YColor', 'none');
    axList(iData).XAxis.TickLabelColor  = 'k';
    axList(iData).XAxis.TickValues      = 1:(size(testMatrix, 2) - 1);
    axList(iData).XAxis.FontSize        = 8;
    axList(iData).YAxis.TickLabelColor  = 'k';
    axList(iData).YAxis.TickValues      = 2:size(testMatrix, 2);
    axList(iData).YAxis.FontSize        = 8;
    t2                  = title({'Data classified', 'as response by both tests (%)'}, 'FontWeight', 'normal', 'FontSize', 8);
    t2.Position(1)      = t2.Position(1) - 0.6;

    % overlay values
    for iRow = 1:size(agreeRatio{1, iData}, 1)
        for iCol = 1:size(agreeRatio{1, iData}, 2)
            if ~isnan(agreeRatio{1, iData}(iRow, iCol))
                text(iCol, iRow, num2str(round(agreeRatio{1, iData}(iRow, iCol), 2, 'significant')), ...
                    'color', 'k', 'horizontalAlignment', 'center', 'FontSize', 8);
            end
        end
    end

    % plot white rectangles
    hold on;
    for iCol = 1:size(testMatrix, 2)
        for iRow = 1:size(testMatrix, 2)
            if iCol >= iRow
                rectangle('Position', [(iCol - 0.5), (iRow - 0.5), 1, 1], 'FaceColor', 'white', 'EdgeColor', 'white');
            end
        end
    end
end

% colorbar
cb                          = colorbar(cbAxis, 'southoutside');
cbAxis.CLim                 = params.clim;
cb.Ticks                    = 0:20:100;
cb.TickDirection            = 'out';
cb.Box                      = 'off';
cb.Ruler.TickLabelRotation  = 0;
cb.Ruler.TickLabelGapOffset = -1;
cb.YLabel.String            = 'Agreement (%)';
cb.Label.Position(2)        = cb.Label.Position(2) + 0.3;

% correlation
[rho, pCorr]            = corr(agreeRatio{1, 1}(~isnan(agreeRatio{1, 1}) & ~isnan(agreeRatio{1, 2}) & ~logical(eye(size(agreeRatio{1, 1})))), ...
    agreeRatio{1, 2}(~isnan(agreeRatio{1, 1}) & ~isnan(agreeRatio{1, 2}) & ~logical(eye(size(agreeRatio{1, 1})))), 'type', 'Spearman');

% display correlation between simulated and empirical agreement
fprintf('Spearman correlation of agreement: rho = %.3f, p = %.3g\n', rho, pCorr);

%% plot disagreeement matrices

% loop through matrices
for iMatrix = 5:8

    % choose agreement matrix
    if iMatrix == 5
        agreementMatrix         = agreementMatrixCol{1, 1};
        thisXlabel              = 'Response in test:';
        thisYlabel              = {'Agreement', 'with test:'};
    elseif iMatrix == 6
        agreementMatrix         = agreementMatrixRow{1, 1};
        thisXlabel              = 'No response in test:';
        thisYlabel              = '';
    elseif iMatrix == 7
        agreementMatrix         = agreementMatrixCol{1, 2};
        thisXlabel              = 'Response in test:';
        thisYlabel              = {'Agreement', 'with test:'};
    elseif iMatrix == 8
        agreementMatrix         = agreementMatrixRow{1, 2};
        thisXlabel              = 'No response in test:';
        thisYlabel              = '';
    end

    % plot heatmap
    axes(axList(iMatrix));
    imagesc(agreementMatrix);
    set(axList(iMatrix), 'Clim', [0, 100]);
    set(axList(iMatrix), 'TickDir', 'out', 'XColor', 'none', 'YColor', 'none');
    axList(iMatrix).XAxisLocation           = 'top';

    % x-labels
    xl                                      = xlabel(axList(iMatrix), thisXlabel, 'FontSize', 8);
    xl.Color                                = 'k';
    axList(iMatrix).XAxis.TickLabelColor    = 'k';
    axList(iMatrix).XAxis.TickValues        = 1:size(testMatrix, 2);

    % y-labels
    yl                                      = ylabel(axList(iMatrix), thisYlabel, 'FontSize', 8);
    yl.Color                                = 'k';
    axList(iMatrix).YAxis.TickLabelColor    = 'k';
    axList(iMatrix).YAxis.TickValues        = 1:size(testMatrix, 2);

    % overlay values
    for iRow = 1:size(agreementMatrix, 1)
        for iCol = 1:size(agreementMatrix, 2)
            if ~isnan(agreementMatrix(iRow, iCol)) && iCol ~= iRow
                text(iCol, iRow, num2str(round(agreementMatrix(iRow, iCol))), ...
                    'color', 'k', 'horizontalAlignment', 'center', 'FontSize', 7);
            elseif iCol == iRow
                rectangle('Position', [(iCol - 0.45), (iRow - 0.45), 0.9, 0.9], 'FaceColor', 'white', 'EdgeColor', 'white');
            end
        end
    end

    % plot column means
    ax1     = axes('Units', 'centimeters', 'Position', [axList(iMatrix).Position(1), axList(iMatrix).Position(2) - 0.5, axList(iMatrix).Position(3), 0.45]);
    imagesc(mean(agreementMatrix, 1, 'omitnan'));
    set(ax1, 'Clim', [0, 100]);
    set(ax1, 'TickDir', 'out', 'XColor', 'none', 'YColor', 'none');
    yl1                     = ylabel(ax1 , 'Mean', 'FontSize', 8);
    yl1.Color               = 'k';
    yl1.Rotation            = 0;
    yl1.Position(1)         = yl1.Position(1) + 0.2;
    yl1.Position(2)         = yl1.Position(2) + 0.32;

    % overlay values
    for iCol = 1:size(agreementMatrix, 1)
        if ~isnan(mean(agreementMatrix(:, iCol), 1, 'omitnan'))
            text(iCol, 1, num2str(round(mean(agreementMatrix(:, iCol), 'omitnan'))), ...
                'color', 'k', 'horizontalAlignment', 'center', 'FontSize', 7);
        end
    end

    % plot agreement means
    ax2     = axes('Units', 'centimeters', 'Position', [axList(iMatrix).Position(1) + 2.75, axList(iMatrix).Position(2), 0.45, axList(iMatrix).Position(4)]);
    imagesc(mean(agreementMatrix, 2, 'omitnan'));
    set(ax2, 'Clim', [0, 100]);
    set(ax2, 'TickDir', 'out', 'XColor', 'none', 'YColor', 'none');
    ax2.XAxisLocation       = 'top';
    xl2                     = xlabel(ax2 , 'Mean', 'FontSize', 8);
    xl2.Color               = 'k';
    xl2.Position(2)         = xl2.Position(2) + 0.7;

    % overlay values
    for iRow = 1:size(agreementMatrix, 2)
        if ~isnan(mean(agreementMatrix(iRow, :), 2, 'omitnan'))
            text(1, iRow, num2str(round(mean(agreementMatrix(iRow, :), 'omitnan'))), ...
                'color', 'k', 'horizontalAlignment', 'center', 'FontSize', 7);
        end
    end

    % plot agreement means
    ax3     = axes('Units', 'centimeters', 'Position', [axList(iMatrix).Position(1) + 2.75, axList(iMatrix).Position(2) - 0.5, 0.45, 0.45]);
    imagesc(mean(agreementMatrix, 'all', 'omitnan'));
    set(ax3, 'Clim', [0, 100]);
    set(ax3, 'TickDir', 'out', 'XColor', 'none', 'YColor', 'none');

    % overlay value
    text(1, 1, num2str(round(mean(agreementMatrix, 'all', 'omitnan'))), 'color', 'k', 'horizontalAlignment', 'center', 'FontSize', 7);
end

%% figure settings

% font settings
set(findall(examplesFigure, '-property', 'FontName'), 'FontName', 'Arial');
colormap(examplesFigure, 'sky');

%% save figure

% export figure
exportgraphics(examplesFigure, fullfile(params.savePath, params.figureName), 'BackgroundColor', 'white', 'Resolution', 600);
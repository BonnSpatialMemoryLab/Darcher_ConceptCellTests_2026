%==========================================================================
% This script applies different analysis methods to identify
% concept cells in simulated example data.
%
% Tim Guth, 2026
%==========================================================================

%% settings

% start
clc; close all; clear;

% add functions
addpath(fileparts(mfilename('fullpath')));
[matlabRoot, repoRoot, dataRoot] = setup_paths();

%% define relevant parameters

% parameters
params                                      = struct();
params.dataPath                             = fullfile(repoRoot, 'example_responses', 'mat'); % path to data
params.saveFolderName                       = 'test_results'; % folder for saving results
params.savePath                             = fullfile(params.dataPath, params.saveFolderName); % <dataset>/test_results
params.numberOfSurrogates                   = 10000; % number of surrogates for permutation tests
params.randomSeed                           = 1; % fixed random seed
params.alphaLevel                           = 0.05; % alpha level
params.binDuration                          = 0.05; % bin size for statistical tests in seconds
params.smoothingWindow                      = 5; % number of bins for smoothing
params.segmentStart                         = -2; % time of segment of interest onset in seconds
params.segmentEnd                           = 2; % time of segment of interest offset in seconds
params.baselineStart                        = -1; % time of baseline onset in seconds
params.baselineEnd                          = 0; % time of baseline offset in seconds
params.stimulusStart                        = 0; % time of stimulus onset in seconds, needs to be zero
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

% assert parameters
assert_params(params);

% create results folder
if ~isfolder(params.savePath)
    mkdir(params.savePath);
end

% save settings
save(fullfile(params.savePath, 'settings.mat'));

%% data

% load data
data                            = load_data(params.dataPath);

% data during stimulus presentation
stimulusData                    = data.rasters';

% data during additional baselines
baselineData                    = data.supp_rasters';

% sanity check for matching unit numbers
assert(numel(stimulusData) == numel(baselineData), ...
    'Mismatch between number of stimulus and baseline rasters.');

%% apply tests

% preallocate
pPairedTest                     = NaN(size(stimulusData));
pZeta                           = NaN(size(stimulusData));
pMaxBin                         = NaN(size(stimulusData));
pMaxBinRight                    = NaN(size(stimulusData));
pMaxBinLeft                     = NaN(size(stimulusData));
pRanksum                        = NaN(size(stimulusData));
pSignrank                       = NaN(size(stimulusData));
hPairedTest                     = NaN(size(stimulusData));
hZeta                           = NaN(size(stimulusData));
hMaxBin                         = NaN(size(stimulusData));
hRanksum                        = NaN(size(stimulusData));
hSignrank                       = NaN(size(stimulusData));
hMedianSpikeNumber              = NaN(size(stimulusData));

% loop through units
parfor iUnit = 1:size(stimulusData, 1)

    % display progress
    disp(iUnit);

    % fix random seed
    rng(params.randomSeed);

    %% get data of this unit

    % spike times during stimulus presentation and additional baseline spike times
    spikeTimes                      = cat(1, stimulusData{iUnit, 1}', baselineData{iUnit, 1}');

    % index for stimulus trials
    isStimulusTrial                 = cat(1, true(size(stimulusData{iUnit, 1}')), false(size(baselineData{iUnit, 1}')));

    %% apply tests

    % paired t-test permutation test
    results                         = paired_permutation_test(spikeTimes, isStimulusTrial, params);
    pPairedTest(iUnit, 1)           = results.bothTails;
    hPairedTest(iUnit, 1)           = pPairedTest(iUnit, 1) < params.alphaLevel;

    % ZETA test
    pZeta(iUnit, 1)                 = zeta_test(spikeTimes, isStimulusTrial, params);
    hZeta(iUnit, 1)                 = pZeta(iUnit, 1) < params.alphaLevel;

    % binwise permutation test
    results                         = binwise_permutation_test(spikeTimes, isStimulusTrial, params);
    pMaxBin(iUnit, 1)               = results.bothTails;
    pMaxBinRight(iUnit, 1)          = results.rightTail;
    pMaxBinLeft(iUnit, 1)           = results.leftTail;
    hMaxBin(iUnit, 1)               = pMaxBin(iUnit, 1) < params.alphaLevel;

    % binwise ranksum test
    pRanksum(iUnit, 1)              = binwise_ranksum_test(spikeTimes, isStimulusTrial, params);
    hRanksum(iUnit, 1)              = pRanksum(iUnit, 1) < params.alphaLevel;

    % binwise signed rank test
    pSignrank(iUnit, 1)             = binwise_signed_rank_test(spikeTimes, isStimulusTrial, params);
    hSignrank(iUnit, 1)             = pSignrank(iUnit, 1) < params.alphaLevel;

    % median spike number test
    hMedianSpikeNumber(iUnit, 1)    = median_number_of_spikes_test(spikeTimes, isStimulusTrial, params);
end

% sanity-check: are there any NaNs in p-values and test decisions
if any(isnan([pPairedTest, pZeta, pMaxBin, pRanksum, pSignrank, hMedianSpikeNumber]), 'all')
    error('Results contain NaNs.');
end

%% save

% save results
save(fullfile(params.savePath, 'test_results.mat'), ...
    'params', 'pPairedTest', 'pZeta', 'pRanksum', 'pSignrank', 'pMaxBin', 'pMaxBinRight', 'pMaxBinLeft', ...
    'hPairedTest', 'hMedianSpikeNumber', 'hZeta', 'hRanksum', 'hSignrank', 'hMaxBin');
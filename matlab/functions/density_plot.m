function out = density_plot(time, spikes, idx, doNormalize, bound)
% density_plot plots spike waveforms as a density plot.
%
% Input:
%   time                    - time points of the waveform data points (x-axis)
%   spikes                  - spike waveforms
%   idx (optional)          - which spikes to plot
%   doNormalize (optional)  - whether to normalize the density plot
%   bound (optional)        - structure with lower and upper bound of the figure
%
% Adapted from Reber et al., PLOS Biology, 2019.
%
% Tim Guth, 2026

% waveforms for plotting
if nargin < 3 || isempty(idx)
    wavs = spikes;
else
    wavs = spikes(idx, :);
end

% whether to do a normalization
if nargin < 4 || isempty(doNormalize)
    doNormalize = true;
end

% figure bounds
if nargin < 5 || isempty(bound)
    lbound  = floor(min(min(wavs))); % lower bound of the figure
    ubound  = ceil(max(max(wavs))); % upper bound of the figure
else
    lbound  = bound.lbound; % lower bound of the figure
    ubound  = bound.ubound; % upper bound of the figure
end

% settings for the 2D histogram
numXbins    = size(spikes, 2);
ybins       = linspace(lbound, ubound, 150);
ybinSize    = ybins(2) - ybins(1);
numYbins    = length(ybins);

% preallocate 2D histogram that contains bin counts
n   = zeros(numXbins, numYbins); % spike-time * microvolt

% loop through spike-time bins
for k = 1:numXbins

    % loop through voltage bins
    for j = 1:numYbins
        n(k, j) = sum(wavs(:, k) <= ybins(j) + ybinSize / 2 & wavs(:, k) > ybins(j) - ybinSize / 2);
    end
end

% normalization by highest count
if doNormalize
    n = n ./ max(n(:));
end

% clip extreme outliers
cutoff          = 5 * std(n(:));
n(n > cutoff)   = cutoff;

% plot the 2D histogram
pcolor(time, ybins, n');
shading interp;

%% output
out             = [];
out.lbound      = lbound;
out.ubound      = ubound;
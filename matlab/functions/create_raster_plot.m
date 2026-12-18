function create_raster_plot(spikeTimes)
% create_raster_plot creates a raster plot for concept cells including a
% baseline and a stimulus period.
%
% Input:    spikeTimes                              - n x 1 cell array with spike times
%                                                     during all stimulus-presentation trials
%
% Tim Guth, 2025

%% create raster plot

% loop through cues
for iCue = 1:size(spikeTimes, 1)

    % plot vertical tick for each spike
    yVal                    = iCue * ones(size(spikeTimes{iCue, 1}));
    for iSpike = 1:numel(spikeTimes{iCue, 1})
        line([spikeTimes{iCue, 1}(iSpike), spikeTimes{iCue, 1}(iSpike)], [yVal(iSpike) - 0.4, yVal(iSpike) + 0.4], 'Color', [0, 0, 0, 0.7], 'LineWidth', 1);
    end
end

% figure settings
set(gca, 'YDir', 'reverse', 'Box', 'off', 'TickDir', 'out');

end

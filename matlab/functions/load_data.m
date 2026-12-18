function data = load_data(dataPath)
% load_data loads and concatenates all simulated spike data.
%
% Input:
%   dataPath            - path to mat files with data
%
% Output:
%   data                - structure containing concatenated data
%
% Tim Guth, 2026

% file paths
filePaths           = dir(fullfile(dataPath, '*.mat'));

% load first file
disp('loading file 1');
tmp                 = load(fullfile(dataPath, filePaths(1).name), 'data');
data                = tmp.data;

% create valid field names
oldNames            = fieldnames(data);
newNames            = regexprep(oldNames, '[^a-zA-Z0-9_]', '');
newNames            = regexprep(newNames, '_+$', '');
data                = cell2struct(struct2cell(data), newNames);

% concatenate remaining files
for iFile = 2:numel(filePaths)

    % display progress
    disp(['loading file ', num2str(iFile)]);

    % load next file
    tmp                 = load(fullfile(dataPath, filePaths(iFile).name), 'data');

    % create valid field names
    oldNames            = fieldnames(tmp.data);
    newNames            = regexprep(oldNames, '[^a-zA-Z0-9_]', '');
    newNames            = regexprep(newNames, '_+$', '');
    tmp.data            = cell2struct(struct2cell(tmp.data), newNames);

    % loop through fields
    for iField = 1:numel(newNames)

        % concatenate fields
        thisField           = newNames{iField};
        data.(thisField)    = [data.(thisField), tmp.data.(thisField)];
    end
end
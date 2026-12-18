%==========================================================================
% Helper function to glue the repo together when cloned. 
% Relieves the need for hardcoded paths etc.
% Returns the repo location as repoRoot for pulling the example responses. 
%
% Alana Darcher, 2026
%==========================================================================

function [matlabRoot, repoRoot, dataRoot] = setup_paths()

% folder of this file and the repo root
matlabRoot = fileparts(mfilename('fullpath'));
repoRoot = fileparts(matlabRoot);

% add all MATLAB code to the path
addpath(genpath(matlabRoot));

% base folder for data and results (CONCEPTCELL_DATA if set, otherwise the repo)
dataRoot = getenv('CONCEPTCELL_DATA');
if isempty(dataRoot)
    dataRoot = repoRoot;
end

% check that data folder exists
if ~isfolder(dataRoot)
    error('Data folder %s does not exist.', dataRoot);
end

% make sure the output folder for figures exists
if ~isfolder(fullfile(dataRoot, 'figures'))
    mkdir(fullfile(dataRoot, 'figures'));
end

end
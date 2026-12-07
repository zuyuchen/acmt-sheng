function setup_acmt(acmtPath)
%SETUP_ACMT  Put Gary Scavone's acmt toolkit (Air Column Modeling Toolkit) on the MATLAB path.
%   setup_acmt('/path/to/acmt') adds that folder. With no argument it looks for an "acmt" folder
%   next to this project folder, or inside it. Get acmt from https://github.com/garyscavone/acmt
%   (this project was developed against commit 2a12c94, Nov 30 2026).
persistent done
if ~isempty(done) && nargin == 0, return; end
here = fileparts(mfilename('fullpath'));
if nargin < 1
    candidates = {fullfile(here, '..', 'acmt'), fullfile(here, 'acmt')};
    acmtPath = '';
    for k = 1:numel(candidates)
        if exist(fullfile(candidates{k}, 'tmm.m'), 'file'), acmtPath = candidates{k}; break; end
    end
    if isempty(acmtPath)
        error(['setup_acmt: acmt not found. Clone https://github.com/garyscavone/acmt next to this ' ...
               'folder, or call setup_acmt(''/path/to/acmt'').']);
    end
end
addpath(acmtPath);
done = true;
end

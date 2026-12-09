function P = make_pipe(name, varargin)
%MAKE_PIPE  Pipe description used by pipe_response.
%   P = make_pipe(name, 'L', L, 'hole', [zh rh tw], 'slot', [zs hs ws tw], 'Ltop', Ltop, 'holeOpen', true, ...
%                 'radType', 'kuang', 'holeModel', 'Kuang2016')   % model choices default to sheng_constants
c = sheng_constants();
P = struct('name', name, 'rp', c.rp, 'L', [], 'hole', [], 'slot', [], 'Ltop', 0, 'holeOpen', false, ...
           'radType', c.radType, 'holeModel', c.holeModel);
for k = 1:2:numel(varargin)
    P.(varargin{k}) = varargin{k+1};
end
end

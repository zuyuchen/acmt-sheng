function P = make_pipe(name, varargin)
%MAKE_PIPE  Pipe description used by pipe_response.
%   P = make_pipe(name, 'L', L, 'hole', [zh rh tw], 'slot', [zs hs ws tw], 'Ltop', Ltop, 'holeOpen', true)
c = sheng_constants();
P = struct('name', name, 'rp', c.rp, 'L', [], 'hole', [], 'slot', [], 'Ltop', 0, 'holeOpen', false);
for k = 1:2:numel(varargin)
    P.(varargin{k}) = varargin{k+1};
end
end

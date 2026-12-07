function M = build_models()
%BUILD_MODELS  The four pipe models, all tuned to the same first input-impedance peak (c.fp).
%   P0  Hikichi (2003): Gaussian reflection function (same delay, peak and area as P1's first echo)
%   P1  lossy cylinder, unflanged end
%   P2  P1 + closed finger hole
%   P3  P2 + tuning slot with the Rucz correction (Kuang 2016)
c = sheng_constants();
[M.pipe.P1, M.geo.P1] = tune_pipe(@(L) make_pipe('P1', 'L', L), c.fp, 0.15, 0.35);
[M.pipe.P2, M.geo.P2] = tune_pipe(@(L) make_pipe('P2', 'L', L, 'hole', c.hole), c.fp, 0.15, 0.35);
[M.pipe.P3, M.geo.P3] = tune_pipe(@(z) make_pipe('P3', 'hole', c.hole, ...
    'slot', [z, c.slot_hs, c.slot_ws, c.slot_tw], 'Ltop', c.Ltop), c.fp, 0.10, 0.35);
nr = round(0.03 * c.fs);
for name = {'P1', 'P2', 'P3'}
    r = reflection_from_zin(M.pipe.(name{1}), c.fs);
    M.refl.(name{1}) = r(1:nr);
end
w = -M.refl.P1(1:round(0.004*c.fs));
area = sum(w);  [pk, ipk] = max(w);
T = (ipk - 1) / c.fs;
sig = area / (pk * sqrt(2*pi)) / c.fs;
M.refl.P0 = -gaussian_reflection(c.fs, T, sig, area, nr);
M.geo.P0 = [T*1e3, sig*1e3, -area];       % delay (ms), width (ms), area
M.pipe.P0 = M.pipe.P1;                    % P0 radiates through the same cylinder as P1
M.names = {'P0', 'P1', 'P2', 'P3'};
M.Z0 = c.Z0;
end

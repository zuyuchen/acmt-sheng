%EXAMPLE_SINGLE_NOTE  Minimal use of the simulator: one sheng note with Kuang's pipe (P3), 1000 Pa.
c = sheng_constants();
P = tune_pipe(@(z) make_pipe('P3', 'hole', c.hole, 'slot', [z, c.slot_hs, c.slot_ws, c.slot_tw], ...
                             'Ltop', c.Ltop), c.fp, 0.10, 0.35);
r = reflection_from_zin(P, c.fs);
r = r(1:round(0.03*c.fs));                             % 30 ms of reflection function is plenty
pb = blowing_ramp(c.fs, 1.0, 1000, 0.03);              % blowing pressure (Pa)
out = simulate_reed(r, c.Z0, c.fs, pb);
y = radiate(out.Uin, P, c.fs);
y = 0.5 * y / max(abs(y));
[f0, a] = harmonic_levels(y(end/2:end), c.fs);
fprintf('Sounding frequency %.1f Hz\n', f0);
% sound(y, c.fs);                                      % uncomment to listen

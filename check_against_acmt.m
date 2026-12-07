%CHECK_AGAINST_ACMT  Verifies this project's transfer-matrix cascade against acmt's own tmm.m.
%   For the plain cylinder (P1) and the cylinder with a closed finger hole (P2), pipe_response must
%   give the same input impedance as acmt's tmm (with the same loss, radiation and tonehole models).
c = sheng_constants();
f = linspace(50, 4000, 4000);
L = 0.23;  zh = c.hole(1);  rh = c.hole(2);  th = c.hole(3);
bore = [0 L; c.rp c.rp];
holes = [zh; rh; th; 0; 0; 0];                           % closed hole, acmt holeData format

Zmine = pipe_response(make_pipe('P1', 'L', L), f) / c.Z0;
Zacmt = tmm(bore, [], c.radType, f, c.lossType, c.T);
fprintf('P1 cylinder:     max |Z_mine - Z_acmt| / |Z_acmt| = %.2e\n', max(abs(Zmine(:) - Zacmt(:)) ./ abs(Zacmt(:))));

Zmine = pipe_response(make_pipe('P2', 'L', L, 'hole', c.hole), f) / c.Z0;
Zacmt = tmm(bore, holes, c.radType, f, c.lossType, c.T);
fprintf('P2 closed hole:  max |Z_mine - Z_acmt| / |Z_acmt| = %.2e\n', max(abs(Zmine(:) - Zacmt(:)) ./ abs(Zacmt(:))));

Popen = make_pipe('P2open', 'L', L, 'hole', c.hole, 'holeOpen', true);
fprintf('Finger hole open: first Zin peak %.0f Hz (closed: %.0f Hz); reed f_r = %.0f Hz\n', ...
        first_peak(Popen, 4000), first_peak(make_pipe('P2', 'L', L, 'hole', c.hole)), c.reed.fr);

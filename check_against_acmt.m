%CHECK_AGAINST_ACMT  Verifies this project's transfer-matrix cascade against acmt's own tmm.m.
%   For the plain cylinder (P1) and the cylinder with a closed finger hole (P2), pipe_response must
%   give the same input impedance as acmt's tmm when set to acmt's own radiation and tonehole models.
%   It then shows how much Kuang's printed formulas (the project default) differ from acmt's.
c = sheng_constants();
f = linspace(50, 4000, 4000);
L = 0.23;  zh = c.hole(1);  rh = c.hole(2);  th = c.hole(3);
bore = [0 L; c.rp c.rp];
holes = [zh; rh; th; 0; 0; 0];                           % closed hole, acmt holeData format

acm = {'radType', 'unflanged-silva-noncausal', 'holeModel', 'Lefebvre2012'};
Zmine = pipe_response(make_pipe('P1', 'L', L, acm{:}), f) / c.Z0;
Zacmt = tmm(bore, [], acm{2}, f, c.lossType, c.T);
fprintf('P1 cylinder:     max |Z_mine - Z_acmt| / |Z_acmt| = %.2e\n', max(abs(Zmine(:) - Zacmt(:)) ./ abs(Zacmt(:))));

Zmine = pipe_response(make_pipe('P2', 'L', L, 'hole', c.hole, acm{:}), f) / c.Z0;
Zacmt = tmm(bore, holes, acm{2}, f, c.lossType, c.T);
fprintf('P2 closed hole:  max |Z_mine - Z_acmt| / |Z_acmt| = %.2e\n', max(abs(Zmine(:) - Zacmt(:)) ./ abs(Zacmt(:))));

Popen = make_pipe('P2open', 'L', L, 'hole', c.hole, 'holeOpen', true);
fprintf('Finger hole open: first Zin peak %.0f Hz (closed: %.0f Hz); reed f_r = %.0f Hz\n', ...
        first_peak(Popen, 4000), first_peak(make_pipe('P2', 'L', L, 'hole', c.hole)), c.reed.fr);

% Kuang's printed formulas (default) vs acmt's models: shift of the first three Zin peaks
fprintf('\nKuang formulas vs acmt models (same lengths):\n');
ff = linspace(50, 4000, 80000);
for k = 1:2
    if k == 1, nm = 'P1'; args = {'L', L}; else, nm = 'P2'; args = {'L', L, 'hole', c.hole}; end
    zk = abs(pipe_response(make_pipe(nm, args{:}), ff));
    za = abs(pipe_response(make_pipe(nm, args{:}, acm{:}), ff));
    pk = @(z) ff(find(z(2:end-1) > z(1:end-2) & z(2:end-1) > z(3:end), 3) + 1);
    fprintf('%s peaks  Kuang: %s Hz   acmt: %s Hz\n', nm, mat2str(round(10*pk(zk))/10), mat2str(round(10*pk(za))/10));
end

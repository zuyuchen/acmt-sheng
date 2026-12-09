%PLOT_ZIN  Input impedance and reflection functions of the tuned pipe models.
%   Builds P0-P3 with build_models (all tuned to the same first resonance), simulates P1 at 1000 Pa to
%   get the sounding frequency f0, then plots |Zin|/Z0 for P1-P3 with the reed frequency f_r and the
%   harmonics of f0 marked, and r(t) for P0-P3. Saves zin_comparison.png next to this file.

c = sheng_constants();
M = build_models();
fprintf('Tuned: P1 L = %.2f cm, P2 L = %.2f cm, P3 slot centre = %.2f cm\n', ...
        100*M.geo.P1, 100*M.geo.P2, 100*M.geo.P3);

% sounding frequency of P1 at 1000 Pa (steady state, 0.4-0.8 s)
out = simulate_reed(M.refl.P1, M.Z0, c.fs, blowing_ramp(c.fs, 0.8, 1000, 0.01));
f0 = harmonic_levels(out.Uin(round(0.4*c.fs)+1:end), c.fs);
fprintf('Sounding frequency (P1, 1000 Pa): f0 = %.1f Hz; reed f_r = %.0f Hz; pipe f1 = %.0f Hz\n', ...
        f0, c.reed.fr, c.fp);

f = linspace(50, 4000, 8000);
names = {'P1', 'P2', 'P3'};
labels = {'P1: lossy cylinder, unflanged end', 'P2: P1 + closed finger hole', 'P3: P2 + tuning slot (Kuang)'};
fig = figure('Color', 'w', 'Position', [100 100 1250 460]);

% ---------------------------------------------------------------- |Zin|
subplot(1, 2, 1);
hz = zeros(1, 3);
for k = 1:3
    z = abs(pipe_response(M.pipe.(names{k}), f)) / c.Z0;
    hz(k) = semilogy(f, z, 'LineWidth', 1.4);
    hold on;
    [fpk, hpk] = peaks3(f, z, 10);
    if k == 1, fpk1 = fpk; hpk1 = hpk; end
    fprintf('%s resonances: %s Hz   ratios: %s\n', names{k}, mat2str(round(fpk(1:3))), mat2str(round(100*fpk(1:3)/fpk(1))/100));
end
hm = mark_frequencies(f0, c.reed.fr, fpk1, hpk1, [0.05 300], 4000);
xlabel('Frequency (Hz)');
ylabel('|Z_{in}| / Z_0');
title({'Input impedance, all tuned to f_{p1} = 353 Hz', ...
       sprintf('f_0 = %.1f Hz (P1, 1000 Pa), f_r = %.0f Hz; triangles = P1 resonances', f0, c.reed.fr)});
legend([hz hm], [labels, {'pipe resonances f_{p1}, f_{p2}, ... (P1)', sprintf('sounding frequency f_0 = %.1f Hz', f0), ...
       'harmonics 2f_0, 3f_0, ...', sprintf('reed frequency f_r = %.0f Hz', c.reed.fr)}], 'Location', 'southwest', 'FontSize', 8);

% ---------------------------------------------------------------- r(t)
subplot(1, 2, 2);
t = (0:numel(M.refl.P1) - 1) / c.fs * 1e3;
all4 = {'P0', 'P1', 'P2', 'P3'};
for k = 1:4
    plot(t, M.refl.(all4{k}), 'LineWidth', 1.1);
    hold on;
end
xlim([0 4]);
grid on;
xlabel('Time (ms)');
ylabel('r(t)');
title('Reflection functions');
legend({'P0  Gaussian (Hikichi)', 'P1', 'P2', 'P3'}, 'Location', 'southeast');

here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
print(fig, fullfile(here, 'zin_comparison.png'), '-dpng', '-r200');
fprintf('Saved %s\n', fullfile(here, 'zin_comparison.png'));

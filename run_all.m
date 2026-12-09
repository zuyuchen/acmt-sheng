%RUN_ALL  MUMT 618 final project: how much does the resonator model matter in sheng synthesis?
%   Builds pipe models P0-P3 (all tuned to the same first resonance), runs a blowing-pressure sweep,
%   prints a results table, and writes figures/ and audio/ next to this file.
%   Works in MATLAB (R2016b or later) and GNU Octave.
close all;
if ~exist('makeFigures', 'var'), makeFigures = true; end   % set false to skip plotting
here = fileparts(mfilename('fullpath'));  if isempty(here), here = pwd; end
figdir = fullfile(here, 'figures');  auddir = fullfile(here, 'audio');
if ~exist(figdir, 'dir'), mkdir(figdir); end
if ~exist(auddir, 'dir'), mkdir(auddir); end

c = sheng_constants();  fs = c.fs;
M = build_models();
names = M.names;
col = struct('P0', [0.53 0.53 0.53], 'P1', [0.12 0.47 0.71], 'P2', [0.17 0.63 0.17], 'P3', [0.84 0.15 0.16]);
pressures = [400 600 800 1000 1200 1400];
NH = 12;  dur = 0.8;  ss = round(0.4*fs)+1 : round(dur*fs);

fprintf('Tuned geometry: P1 L = %.2f cm, P2 L = %.2f cm, P3 slot centre = %.2f cm\n', ...
        100*M.geo.P1, 100*M.geo.P2, 100*M.geo.P3);
fprintf('P0 Gaussian: delay %.3f ms, sigma %.4f ms, area %.3f\n', M.geo.P0);

res = struct();
for i = 1:numel(names)
    nm = names{i};
    for j = 1:numel(pressures)
        p0 = pressures(j);
        out = simulate_reed(M.refl.(nm), M.Z0, fs, blowing_ramp(fs, dur, p0, 0.01));
        y = radiate(out.Uin, M.pipe.(nm), fs);
        [f0, arad] = harmonic_levels(y(ss), fs, NH);
        [~, auin] = harmonic_levels(out.Uin(ss), fs, NH);
        k = (1:NH) * f0;
        sc = sum(k .* arad.^2) / sum(arad.^2);                 % Kuang Eq. 18 with b0 = 0
        nwin = round(0.005*fs);
        env = sqrt(conv(y.^2, ones(1, nwin)/nwin, 'same'));
        mx = mean(env(ss));
        AT = (find(env > 0.9*mx, 1) - find(env > 0.1*mx, 1)) / fs * 1e3;
        res.(nm).f0(j) = f0;  res.(nm).sc(j) = sc;  res.(nm).AT(j) = AT;
        res.(nm).rad_db(j, :) = 20*log10(arad / max(arad));
        res.(nm).uin_db(j, :) = 20*log10(auin / max(auin));
        res.(nm).reed_pp_mm(j) = 1e3 * (max(out.x(ss)) - min(out.x(ss)));
        if p0 == 1000, res.(nm).out1000 = out;  res.(nm).env1000 = env; end
    end
end

fprintf('\n%-4s %8s %10s %12s %10s\n', 'pipe', 'p0 (Pa)', 'f0 (Hz)', 'centroid', 'AT (ms)');
for i = 1:numel(names)
    for j = 1:numel(pressures)
        fprintf('%-4s %8d %10.2f %12.0f %10.1f\n', names{i}, pressures(j), res.(names{i}).f0(j), ...
                res.(names{i}).sc(j), res.(names{i}).AT(j));
    end
end

% hybrid: P1's oscillation radiated through P3's transfer function (feedback vs. filter)
j1000 = find(pressures == 1000);
yh = radiate(res.P1.out1000.Uin, M.pipe.P3, fs);
[~, ah] = harmonic_levels(yh(ss), fs, NH);
hyb_db = 20*log10(ah / max(ah));

% sanity check: opening the finger hole should silence the pipe
Popen = make_pipe('P3open', 'hole', c.hole, 'slot', [M.geo.P3, c.slot_hs, c.slot_ws, c.slot_tw], ...
                  'Ltop', c.Ltop, 'holeOpen', true);
ro = reflection_from_zin(Popen, fs);
oo = simulate_reed(ro(1:numel(M.refl.P1)), M.Z0, fs, blowing_ramp(fs, 0.6, 1000));
xs = oo.x(round(0.3*fs):end);
fprintf('\nSanity: finger hole open -> first Zin peak %.0f Hz, reed peak-to-peak %.2e mm (closed: %.2f mm)\n', ...
        first_peak(Popen, 4000), 1e3*(max(xs) - min(xs)), res.P3.reed_pp_mm(j1000));
fprintf('Max |dB| difference P1 vs P3, flow harmonics 1-12 @1000 Pa: %.1f dB; radiated: %.1f dB\n', ...
        max(abs(res.P3.uin_db(j1000,:) - res.P1.uin_db(j1000,:))), max(abs(res.P3.rad_db(j1000,:) - res.P1.rad_db(j1000,:))));

% ------------------------------------------------------------------ figures
if makeFigures
set(0, 'defaultfigurevisible', 'off');
fz = linspace(50, 4000, 8000);
h = figure('Position', [0 0 1200 400]);
subplot(1, 2, 1);
hz = zeros(1, 3);  k = 0;
for nm = {'P1', 'P2', 'P3'}
    k = k + 1;  zz = abs(pipe_response(M.pipe.(nm{1}), fz)) / M.Z0;
    hz(k) = semilogy(fz, zz, 'Color', col.(nm{1}), 'LineWidth', 1.3); hold on;
    if k == 1, [fpk, hpk] = peaks3(fz, zz, 10); end
end
f0P1 = res.P1.f0(j1000);
hm = mark_frequencies(f0P1, c.reed.fr, fpk, hpk, [0.05 300], 4000);
xlabel('Frequency (Hz)'); ylabel('|Z_{in}| / Z_0'); title('Input impedance');
legend([hz hm], {'P1', 'P2', 'P3', 'pipe resonances (P1)', sprintf('f_0 = %.1f Hz (P1, 1000 Pa)', f0P1), ...
       'harmonics of f_0', sprintf('reed f_r = %.0f Hz', c.reed.fr)}, 'Location', 'southwest', 'FontSize', 8);
subplot(1, 2, 2);
t = (0:numel(M.refl.P1)-1) / fs * 1e3;
for i = 1:numel(names)
    plot(t, M.refl.(names{i}), 'Color', col.(names{i}), 'LineWidth', 1.1); hold on;
end
xlim([0 4]); xlabel('Time (ms)'); ylabel('r(t)'); title('Reflection functions'); legend(names); grid on;
print(h, fullfile(figdir, 'fig1_impedance_reflection.png'), '-dpng', '-r120');

h = figure('Position', [0 0 1200 400]);
for s = 1:2
    subplot(1, 2, s);
    for i = 1:numel(names)
        if s == 1, v = res.(names{i}).uin_db(j1000, :); else, v = res.(names{i}).rad_db(j1000, :); end
        plot(1:NH, v, 'o-', 'Color', col.(names{i}), 'LineWidth', 1.2); hold on;
    end
    if s == 2, plot(1:NH, hyb_db, 'x--', 'Color', [0.58 0.40 0.74], 'LineWidth', 1.2); end
    xlabel('Harmonic number'); ylabel('Level re strongest (dB)'); grid on;
    if s == 1, title('Flow into pipe U_{in}, 1000 Pa'); legend(names);
    else, title('Radiated pressure, 1000 Pa'); legend([names, {'P1 osc. + P3 radiation'}]); end
end
print(h, fullfile(figdir, 'fig2_harmonics_1000Pa.png'), '-dpng', '-r120');

h = figure('Position', [0 0 1200 400]);
subplot(1, 2, 1);
for i = 1:numel(names)
    plot(pressures, 1200*log2(res.(names{i}).f0 / res.P1.f0(1)), 'o-', 'Color', col.(names{i}), 'LineWidth', 1.2); hold on;
end
xlabel('Blowing pressure (Pa)'); ylabel('f0 (cents re P1 at 400 Pa)'); title('Sounding frequency'); legend(names); grid on;
subplot(1, 2, 2);
for i = 1:numel(names)
    plot(pressures, res.(names{i}).sc, 'o-', 'Color', col.(names{i}), 'LineWidth', 1.2); hold on;
end
xlabel('Blowing pressure (Pa)'); ylabel('Spectral centroid (Hz)'); title('Spectral centroid (Kuang Eq. 18)'); legend(names); grid on;
print(h, fullfile(figdir, 'fig3_f0_centroid_vs_pressure.png'), '-dpng', '-r120');

h = figure('Position', [0 0 1200 400]);
subplot(1, 2, 1);
tt = (0:round(dur*fs)-1) / fs * 1e3;
for i = 1:numel(names)
    e = res.(names{i}).env1000;  plot(tt, e / mean(e(ss)), 'Color', col.(names{i})); hold on;
end
xlim([0 150]); xlabel('Time (ms)'); ylabel('RMS envelope (norm.)'); title('Attack at 1000 Pa'); legend(names); grid on;
subplot(1, 2, 2);
for i = 1:numel(names)
    plot(pressures, res.(names{i}).AT, 'o-', 'Color', col.(names{i}), 'LineWidth', 1.2); hold on;
end
xlabel('Blowing pressure (Pa)'); ylabel('Attack time 10-90 % (ms)'); title('Attack time'); legend(names); grid on;
print(h, fullfile(figdir, 'fig4_attack.png'), '-dpng', '-r120');
end

% ------------------------------------------------------------------ audio
for i = 1:numel(names)
    N = round(1.6*fs);  t = (0:N-1)/fs;
    pb = 1000 * min(t/0.03, 1) .* max(min((1.5 - t)/0.08, 1), 0);
    out = simulate_reed(M.refl.(names{i}), M.Z0, fs, pb);
    y = radiate(out.Uin, M.pipe.(names{i}), fs);
    audiowrite(fullfile(auddir, [names{i} '_1000Pa.wav']), 0.5 * y / max(abs(y)), fs);
end
N = round(3*fs);  t = (0:N-1)/fs;
pb = min(t/0.03, 1) .* (600 + 800*min(max((t - 0.3)/2.2, 0), 1)) .* max(min((2.9 - t)/0.08, 1), 0);
out = simulate_reed(M.refl.P3, M.Z0, fs, pb);
y = radiate(out.Uin, M.pipe.P3, fs);
audiowrite(fullfile(auddir, 'P3_crescendo_600-1400Pa.wav'), 0.5 * y / max(abs(y)), fs);

save(fullfile(here, 'results.mat'), 'res', 'pressures', 'hyb_db');
fprintf('\nFigures in %s, audio in %s\n', figdir, auddir);

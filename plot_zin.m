%PLOT_ZIN  Input impedance and reflection functions of the tuned pipe models (slide 14).
%   Builds P0-P3 with build_models (all tuned to the same first resonance), then plots
%   |Zin|/Z0 for P1-P3 and r(t) for P0-P3. Saves zin_comparison.png next to this file.
%   MATLAB R2016b or later, no toolboxes.

c = sheng_constants();
M = build_models();

fprintf('Tuned: P1 L = %.2f cm, P2 L = %.2f cm, P3 slot centre = %.2f cm\n', ...
        100*M.geo.P1, 100*M.geo.P2, 100*M.geo.P3);

f = linspace(50, 4000, 8000);
names = {'P1', 'P2', 'P3'};
labels = {'P1  lossy cylinder', 'P2  + closed finger hole', 'P3  + tuning slot (Kuang)'};

fig = figure('Color', 'w', 'Position', [100 100 1200 420]);

% ---------------------------------------------------------------- |Zin|
subplot(1, 2, 1);
for k = 1:3
    z = abs(pipe_response(M.pipe.(names{k}), f)) / c.Z0;
    semilogy(f, z, 'LineWidth', 1.3);
    hold on;
    % print the first three resonance peaks and their ratios
    i = find(z(2:end-1) > z(1:end-2) & z(2:end-1) > z(3:end)) + 1;
    fprintf('%s peaks: %s Hz   ratios: %s\n', names{k}, mat2str(round(f(i(1:3)))), ...
            mat2str(round(100*f(i(1:3))/f(i(1)))/100));
end
yl = ylim;
for n = 1:8                                    % harmonics of the ichi pipe's measured tone (Hikichi 2003)
    plot([n n]*483.7, yl, ':', 'Color', [0.6 0.6 0.6], 'HandleVisibility', 'off');
end
ylim(yl);
grid on;
xlabel('Frequency (Hz)');
ylabel('|Z_{in}| / Z_0');
title('Input impedance, all tuned to f_1 = 353 Hz');
legend(labels, 'Location', 'northeast');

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

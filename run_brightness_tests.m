%RUN_BRIGHTNESS_TESTS  How the reed's initial offset x0 changes the tone and its onset, for P1
%   (cylinder) and P3 (with slot), at 1000 Pa reached in 10 ms. Output: Kuang's Eq. 17.
%   x0 = 0, 0.05, 0.10 mm (Hikichi uses x0 = 0 for the sho); harmonic levels and harmonic-by-harmonic
%   onset of P1 and P3. Add rows to 'cases' to try other reed settings (e.g. the clearance b).
%   Writes figures/fig9_x0_spectra_onset.png, figures/fig10_onset_P1_vs_P3.png and audio/tests/.
close all;
if ~exist('makeFigures', 'var'), makeFigures = true; end
here = fileparts(mfilename('fullpath'));  if isempty(here), here = pwd; end
c = sheng_constants();  fs = c.fs;
M = build_models();
dur = 0.8;  ss = round(0.4*fs)+1 : round(dur*fs);  K = 12;  h = 1:K;
pb = blowing_ramp(fs, dur, 1000, 0.01);
auddir = fullfile(here, 'audio', 'tests');  if ~exist(auddir, 'dir'), mkdir(auddir); end

%        name     label               b (m)     x0 (m)
cases = {'base',  'x0 0',             0.01e-3,  0;
         'x0050', 'x0 0.05 mm',       0.01e-3,  0.05e-3;
         'x0100', 'x0 0.10 mm',       0.01e-3,  0.10e-3};
pipes = {'P1', 'P3'};
fprintf('\n%-7s %-4s %9s %10s %11s %10s   %s\n', 'case', 'pipe', 'f0 (Hz)', 'centroid', 'swing (mm)', 'AT (ms)', 'h1-h12 (dB re strongest)');
for ci = 1:size(cases, 1)
    reed = c.reed;  reed.b = cases{ci, 3};  reed.x0 = cases{ci, 4};
    for pi_ = 1:2
        nm = pipes{pi_};
        out = simulate_reed(M.refl.(nm), M.Z0, fs, pb, reed);
        y = radiate(out.Uin, M.pipe.(nm), fs);
        ys = y(ss);
        [f0, a] = harmonic_levels(ys, fs, K);
        S = onset_envelopes(y, fs, f0, K, ss);
        S.f0 = f0;  S.centroid = sum(h*f0 .* a.^2)/sum(a.^2);  S.swing = max(out.x(ss)) - min(out.x(ss));
        R.(cases{ci, 1}).(nm) = S;
        fprintf('%-7s %-4s %9.2f %10.0f %11.2f %10.1f   %s\n', cases{ci, 1}, nm, f0, S.centroid, 1e3*S.swing, S.AT, mat2str(round(S.lev)));
        if ~strcmp(cases{ci, 1}, 'base')
            write_note(fullfile(auddir, sprintf('%s_1000Pa_%s.wav', nm, cases{ci, 1})), M.refl.(nm), M.pipe.(nm), 'pipe', reed);
        end
    end
    fprintf('        P3 - P1 at h7-h11 (dB): %s;  max |t50 difference| %.1f ms\n', ...
            mat2str(round(10*(R.(cases{ci, 1}).P3.lev(7:11) - R.(cases{ci, 1}).P1.lev(7:11)))/10), ...
            max(abs(R.(cases{ci, 1}).P3.T50 - R.(cases{ci, 1}).P1.T50)));
end
fprintf('\nListening examples written to %s\n', auddir);

if makeFigures
    figdir = fullfile(here, 'figures');  if ~exist(figdir, 'dir'), mkdir(figdir); end
    c1 = [0.12 0.47 0.71];  c3 = [0.84 0.15 0.16];
    xs = {'base', 'x0050', 'x0100'};  xl = {'x_0 = 0', 'x_0 = 0.05 mm', 'x_0 = 0.10 mm'};
    col = [0.12 0.31 0.47; 0.88 0.51 0.08; 0.48 0.2 0.58];

    % fig 9: steady levels and time to 50 % per harmonic, for each x0
    fh = figure('Color', 'w', 'Position', [0 0 1300 480], 'Visible', 'off');
    lg1 = {};  lg2 = {};
    for j = 1:3
        A = R.(xs{j});
        subplot(1, 2, 1); plot(h, A.P1.lev, 'o-', 'Color', col(j, :)); hold on; plot(h, A.P3.lev, 'x--', 'Color', col(j, :));
        subplot(1, 2, 2); plot(h, A.P1.T50, 'o-', 'Color', col(j, :)); hold on; plot(h, A.P3.T50, 'x--', 'Color', col(j, :));
        lg1 = [lg1, {[xl{j} ', P1'], [xl{j} ', P3']}];
        lg2 = [lg2, {sprintf('%s, P1 (attack %.1f ms)', xl{j}, A.P1.AT), sprintf('%s, P3 (attack %.1f ms)', xl{j}, A.P3.AT)}];
    end
    subplot(1, 2, 1); legend(lg1, 'Location', 'southwest', 'FontSize', 8); grid on; ylim([-46 3]); xticks(h);
    xlabel('Harmonic number'); ylabel('Steady level (dB re strongest)'); title('Radiated harmonic levels');
    subplot(1, 2, 2); legend(lg2, 'Location', 'northwest', 'FontSize', 8); grid on; xticks(h);
    xlabel('Harmonic number'); ylabel('Time to 50 % of steady level (ms)'); title('When each harmonic builds up');
    print(fh, fullfile(figdir, 'fig9_x0_spectra_onset.png'), '-dpng', '-r130');

    % fig 10: stacked onset envelopes, P1 vs P3
    fh = figure('Color', 'w', 'Position', [0 0 1300 760], 'Visible', 'off');
    show = {'base', 'x0050'};  stitle = {'Symmetric reed (x_0 = 0, b = 0.01 mm)', 'Offset reed (x_0 = 0.05 mm, b = 0.01 mm)'};
    nshow = round(0.2*fs);  tm = (0:nshow-1)/fs*1e3;  sst = round(0.15*fs):nshow;
    for s = 1:2
        subplot(1, 2, s);  A = R.(show{s});
        for k = 1:K
            plot(tm, k + 0.42*A.P1.E(k, 1:nshow)/mean(A.P1.E(k, sst)), '-', 'Color', c1, 'LineWidth', 1.3); hold on;
            plot(tm, k + 0.42*A.P3.E(k, 1:nshow)/mean(A.P3.E(k, sst)), '--', 'Color', c3, 'LineWidth', 1.1);
            text(201, k + 0.2, sprintf('%.0f dB', A.P1.lev(k)), 'FontSize', 8, 'Color', [0.35 0.35 0.35]);
        end
        xlim([0 200]); yticks(1:K); grid on; xlabel('Time (ms)'); title(stitle{s});
        if s == 1
            ylabel('Harmonic number (envelope, each normalised to its steady level)');
            legend({'P1 (cylinder)', 'P3 (with slot)'}, 'Location', 'southeast');
        end
    end
    print(fh, fullfile(figdir, 'fig10_onset_P1_vs_P3.png'), '-dpng', '-r130');

    fprintf('Figures saved in %s\n', figdir);
end
save(fullfile(here, 'brightness_results.mat'), 'R', 'cases');

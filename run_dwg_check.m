%RUN_DWG_CHECK  Digital-waveguide version of the plain cylinder P1, checked against the convolution simulator.
close all;
if ~exist('makeFigures', 'var'), makeFigures = true; end
here = fileparts(mfilename('fullpath'));  if isempty(here), here = pwd; end
c = sheng_constants();  fs = c.fs;
[P1, L1] = tune_pipe(@(L) make_pipe('P1', 'L', L), c.fp, 0.15, 0.35);
r1 = reflection_from_zin(P1, fs);  r1 = r1(1:round(0.03*fs));
[bq, N, perr] = dwg_design(P1);
fprintf('Waveguide: N = %d samples, biquad [%s], max pole radius %.3f, impedance-peak error %.2f Hz\n', ...
        N, num2str(bq, '%.4f '), max(abs(roots([1 bq(4) bq(5)]))), perr);
pressures = [400 600 800 1000 1200 1400];
ss = round(0.4*fs)+1 : round(0.8*fs);
fprintf('\n%8s %12s %12s %10s %14s %10s %10s\n', 'p0 (Pa)', 'f0 conv', 'f0 DWG', 'cents', 'max dB (1-12)', 't conv', 't DWG');
for j = 1:numel(pressures)
    pb = blowing_ramp(fs, 0.8, pressures(j), 0.01);
    tic; oc = simulate_reed(r1, c.Z0, fs, pb); tc = toc;
    tic; od = simulate_dwg(bq, N, fs, pb);     td = toc;
    [f0c, ac] = harmonic_levels(oc.Uin(ss), fs);
    [f0d, ad] = harmonic_levels(od.Uin(ss), fs);
    dd = max(abs(20*log10(ac/max(ac)) - 20*log10(ad/max(ad))));
    fprintf('%8d %12.3f %12.3f %10.3f %14.3f %9.2fs %9.2fs\n', pressures(j), f0c, f0d, 1200*log2(f0d/f0c), dd, tc, td);
    if pressures(j) == 1000, oc1 = oc; od1 = od; hc = 20*log10(ac/max(ac)); hd = 20*log10(ad/max(ad)); end
end
if makeFigures
    figdir = fullfile(here, 'figures');  if ~exist(figdir, 'dir'), mkdir(figdir); end
    set(0, 'defaultfigurevisible', 'off');
    h = figure('Position', [0 0 1400 400]);
    ff = linspace(50, 4000, 8000);
    subplot(1, 3, 1);
    semilogy(ff, abs(pipe_response(P1, ff))/c.Z0, 'b'); hold on;
    R = dwg_response(ff, bq, N);
    semilogy(ff, abs(c.Z0*(1 + R)./(1 - R))/c.Z0, 'r--');
    xlabel('Frequency (Hz)'); ylabel('|Z_{in}| / Z_0'); title('Input impedance'); legend('transfer matrix', 'waveguide'); grid on;
    subplot(1, 3, 2);
    plot(1:12, hc, 'bo-', 1:12, hd, 'rx--'); xlabel('Harmonic number'); ylabel('Level re strongest (dB)');
    title('Flow into pipe, 1000 Pa'); legend('convolution', 'waveguide'); grid on;
    subplot(1, 3, 3);
    i0 = round(0.5*fs); n6 = round(0.006*fs); seg = i0:i0+n6-1;
    lags = -60:60; xc = arrayfun(@(k) oc1.p2(seg) * od1.p2(seg + k).', lags); [~, im] = max(xc);
    t = (0:n6-1)/fs*1e3;
    plot(t, oc1.p2(seg), 'b', t, od1.p2(seg + lags(im)), 'r--'); xlabel('Time (ms)'); ylabel('Pipe-foot pressure (Pa)');
    title('Steady state, 1000 Pa (time-aligned)'); legend('convolution', 'waveguide'); grid on;
    print(h, fullfile(figdir, 'fig6_dwg_vs_convolution.png'), '-dpng', '-r120');
end

%RUN_DWG_CHECK  Digital-waveguide versions of P1 and P2 built with acmt's dwg class, checked against the
%   convolution simulator driven by the TMM reflection function (the models used in run_all).
%   Set lossType = 'invfreqz' before running to use acmt's invfreqz wall-loss fit instead of 'shelf'.
%   P3 has no waveguide version: acmt's dwg class has no tuning-slot element (see README, future work).
close all;
if ~exist('makeFigures', 'var'), makeFigures = true; end
if ~exist('lossType', 'var'), lossType = 'shelf'; end
here = fileparts(mfilename('fullpath'));  if isempty(here), here = pwd; end
c = sheng_constants();  fs = c.fs;
[P.P1, L1] = tune_pipe(@(L) make_pipe('P1', 'L', L), c.fp, 0.15, 0.35);
[P.P2, L2] = tune_pipe(@(L) make_pipe('P2', 'L', L, 'hole', c.hole), c.fp, 0.15, 0.35);
names = {'P1', 'P2'};
pressures = [400 600 800 1000 1200 1400];
dur = 0.8;  ss = round(0.4*fs)+1 : round(dur*fs);
Nr = round(0.03*fs);
Nf = 2^18;  fz = (1:Nf/2)*fs/Nf;  sel = fz < 4000;  fz = fz(sel);
db = @(a) 20*log10(a/max(a));
for i = 1:2
    nm = names{i};
    W = acmt_dwg_pipe(P.(nm), lossType);
    rT = reflection_from_zin(P.(nm), fs);  rT = rT(1:Nr);      % TMM reflection function
    rD = dwg_reflection(W, Nr);                                  % waveguide reflection function
    zT = abs(pipe_response(P.(nm), fz)) / c.Z0;
    R = fft(rD, Nf);  R = R(2:Nf/2+1);  zD = abs((1 + R) ./ (1 - R));  zD = zD(sel);
    [fT, hT] = peaks3(fz, zT);  [fD, hD] = peaks3(fz, zD);
    fprintf('\n%s waveguide (%s losses): impedance peaks %s Hz vs TMM %s Hz; heights %s vs %s\n', nm, lossType, ...
            mat2str(round(10*fD)/10), mat2str(round(10*fT)/10), mat2str(round(10*hD)/10), mat2str(round(10*hT)/10));
    % 1) implementation check: same pipe (waveguide r(t)) through both simulators
    pb = blowing_ramp(fs, dur, 1000, 0.01);
    oD = simulate_dwg(W, fs, pb);
    oC = simulate_reed(rD, c.Z0, fs, pb);
    [f1, a1] = harmonic_levels(oD.Uin(ss), fs);  [f2, a2] = harmonic_levels(oC.Uin(ss), fs);
    fprintf('%s coupling check at 1000 Pa (waveguide vs convolution with the waveguide''s own r(t)): %.4f cents, %.3f dB\n', ...
            nm, 1200*log2(f1/f2), max(abs(db(a1) - db(a2))));
    % 2) model check: waveguide vs convolution with the TMM r(t), over the pressure sweep
    fprintf('%8s %12s %12s %10s %14s %10s %10s\n', 'p0 (Pa)', 'f0 conv', 'f0 DWG', 'cents', 'max dB (1-12)', 't conv', 't DWG');
    for j = 1:numel(pressures)
        pb = blowing_ramp(fs, dur, pressures(j), 0.01);
        tic; oc = simulate_reed(rT, c.Z0, fs, pb); tc = toc;
        tic; od = simulate_dwg(W, fs, pb);         td = toc;
        [f0c, ac] = harmonic_levels(oc.Uin(ss), fs);
        [f0d, ad] = harmonic_levels(od.Uin(ss), fs);
        fprintf('%8d %12.3f %12.3f %10.3f %14.3f %9.2fs %9.2fs\n', pressures(j), f0c, f0d, ...
                1200*log2(f0d/f0c), max(abs(db(ac) - db(ad))), tc, td);
        if pressures(j) == 1000
            S.(nm) = struct('zT', zT, 'zD', zD, 'hc', db(ac), 'hd', db(ad), 'pc', oc.p2, 'pd', od.p2, 'rT', rT, 'rD', rD, 'f0', f0c);
        end
    end
end

if makeFigures
    figdir = fullfile(here, 'figures');  if ~exist(figdir, 'dir'), mkdir(figdir); end
    h = figure('Color', 'w', 'Position', [0 0 1500 750], 'Visible', 'off');
    t = (0:Nr-1)/fs*1e3;
    for i = 1:2
        nm = names{i};  s = S.(nm);
        subplot(2, 4, 4*(i-1) + 1);
        hz = semilogy(fz, s.zT, 'b', fz, s.zD, 'r--', 'LineWidth', 1.1);
        [fpk, hpk] = peaks3(fz, s.zT, 10);
        hm = mark_frequencies(s.f0, c.reed.fr, fpk, hpk, [0.05 300], 4000);
        xlabel('Frequency (Hz)'); ylabel('|Z_{in}| / Z_0'); title([nm ': input impedance']);
        legend([hz.' hm], {'TMM', 'acmt dwg', 'pipe resonances (TMM)', sprintf('f_0 = %.1f Hz (1000 Pa)', s.f0), ...
               'harmonics of f_0', sprintf('reed f_r = %.0f Hz', c.reed.fr)}, 'Location', 'southwest', 'FontSize', 7);
        subplot(2, 4, 4*(i-1) + 2);
        plot(t, s.rT, 'b', t, s.rD, 'r--', 'LineWidth', 1.1); xlim([0 4]);
        xlabel('Time (ms)'); ylabel('r(t)'); title([nm ': reflection function']);
        legend('TMM (low-passed 8 kHz)', 'acmt dwg', 'Location', 'southeast'); grid on;
        subplot(2, 4, 4*(i-1) + 3);
        plot(1:12, s.hc, 'bo-', 1:12, s.hd, 'rx--'); xlabel('Harmonic number'); ylabel('dB re strongest');
        title([nm ': flow into pipe, 1000 Pa']); legend('convolution (TMM)', 'acmt dwg'); grid on;
        subplot(2, 4, 4*(i-1) + 4);
        i0 = round(0.5*fs); n6 = round(0.006*fs); seg = i0:i0+n6-1;
        lags = -60:60;  xc = arrayfun(@(k) s.pc(seg) * s.pd(seg + k).', lags);  [~, im] = max(xc);
        tt = (0:n6-1)/fs*1e3;
        plot(tt, s.pc(seg), 'b', tt, s.pd(seg + lags(im)), 'r--'); xlabel('Time (ms)'); ylabel('Pipe-foot pressure (Pa)');
        title([nm ': steady state, 1000 Pa (aligned)']); legend('convolution (TMM)', 'acmt dwg', 'Location', 'southoutside', 'Orientation', 'horizontal'); grid on; ylim([-1200 1200]);
    end
    print(h, fullfile(figdir, 'fig6_dwg_vs_convolution.png'), '-dpng', '-r120');
    fprintf('\nSaved %s\n', fullfile(figdir, 'fig6_dwg_vs_convolution.png'));
end


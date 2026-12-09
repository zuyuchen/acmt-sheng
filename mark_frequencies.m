function h = mark_frequencies(f0, fr, fpk, hpk, yl, fmax)
%MARK_FREQUENCIES  Mark an impedance plot (current axes, log y) with the frequencies that matter for the reed:
%   pipe resonances fpk (heights hpk)  -> black downward triangles, labelled 1, 2, 3 ... (= f_p1, f_p2, ...)
%   sounding frequency f0             -> solid black line, labelled f_0
%   harmonics 2f0, 3f0, ...           -> grey dashed lines, labelled 2f_0, 3f_0, ...
%   reed natural frequency fr         -> red dash-dot line, labelled f_r
%   Minor log gridlines are switched off so they are not mistaken for markers.
%   Returns handles [resonances, f0, harmonics, reed] for the legend.
hold on;
grey = [0.45 0.45 0.45];
for n = 2:floor(fmax/f0)
    hH = plot([n n]*f0, yl, '--', 'Color', grey, 'LineWidth', 0.9);
    text(n*f0, 0.8*yl(2), sprintf('%df_0', n), 'Color', grey, 'FontSize', 8, ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'BackgroundColor', 'w', 'Margin', 0.5);
end
h0 = plot([f0 f0], yl, '-', 'Color', 'k', 'LineWidth', 1.3);
text(f0 + 15, 0.8*yl(2), 'f_0', 'FontSize', 9, 'FontWeight', 'bold', 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
hR = plot([fr fr], yl, '-.', 'Color', [0.8 0.1 0.1], 'LineWidth', 1.4);
text(fr - 15, 0.8*yl(2), 'f_r', 'Color', [0.8 0.1 0.1], 'FontSize', 9, 'FontWeight', 'bold', ...
     'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');
hP = plot(fpk, hpk*1.35, 'kv', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
for k = 1:numel(fpk)
    text(fpk(k), hpk(k)*1.9, sprintf('f_{p%d}', k), 'FontSize', 8, 'HorizontalAlignment', 'center');
end
ylim(yl);  xlim([0 fmax]);
grid on;  set(gca, 'XMinorGrid', 'off', 'YMinorGrid', 'off');
h = [hP h0 hH hR];
end

function write_note(fname, refl, P, mode, reed)
%WRITE_NOTE  1.6 s note at 1000 Pa (30 ms onset, 80 ms release), the same envelope as run_all's audio,
%   written as a WAV file normalised to half full scale. mode: 'pipe' (Kuang Eq. 17) or 'far'.
c = sheng_constants();  fs = c.fs;
if nargin < 5, reed = c.reed; end
N = round(1.6*fs);  t = (0:N-1)/fs;
pb = 1000 * min(t/0.03, 1) .* max(min((1.5 - t)/0.08, 1), 0);
out = simulate_reed(refl, c.Z0, fs, pb, reed);
y = radiate(out.Uin, P, fs, mode);
audiowrite(fname, 0.5 * y / max(abs(y)), fs);
end

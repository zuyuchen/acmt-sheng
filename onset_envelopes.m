function S = onset_envelopes(y, fs, f0, K, ss)
%ONSET_ENVELOPES  Envelope of each harmonic 1..K of y during the onset, by heterodyning at k*f0 and
%   low-passing twice with a 2-period moving average (which also nulls the neighbouring harmonics).
%   S.E (K x N) envelopes, S.T10/T50/T90 (1 x K) first times (ms) each harmonic reaches 10/50/90 % of
%   its steady level (mean over samples ss), S.lev steady levels (dB re strongest), and S.AT the
%   10-90 % attack time of an RMS envelope over 4 periods (a whole number of periods, so no ripple).
y = y(:).';  t = (0:numel(y)-1)/fs;
Lw = round(2*fs/f0);  ker = ones(1, Lw)/Lw;
S.E = zeros(K, numel(y));  S.T10 = zeros(1, K);  S.T50 = S.T10;  S.T90 = S.T10;
for k = 1:K
    e = 2*abs(conv(conv(y .* exp(-1i*2*pi*k*f0*t), ker, 'same'), ker, 'same'));
    es = mean(e(ss));
    S.E(k, :) = e;
    S.T10(k) = find(e > 0.1*es, 1)/fs*1e3;
    S.T50(k) = find(e > 0.5*es, 1)/fs*1e3;
    S.T90(k) = find(e > 0.9*es, 1)/fs*1e3;
end
st = mean(S.E(:, ss), 2).';
S.lev = 20*log10(st / max(st));
W = round(4*fs/f0);
env = sqrt(conv(y.^2, ones(1, W)/W, 'same'));  env = env / mean(env(ss));
S.AT = (find(env > 0.9, 1) - find(env > 0.1, 1))/fs*1e3;
end

function [f0, amps] = harmonic_levels(sig, fs, nh, f0guess)
%HARMONIC_LEVELS  f0 (parabolic peak interpolation) and the amplitudes of harmonics 1..nh.
if nargin < 3, nh = 12; end
if nargin < 4, f0guess = 480; end
sig = sig(:).' - mean(sig);
n = numel(sig);
w = 0.5 - 0.5*cos(2*pi*(0:n-1)/(n-1));         % Hann window
Nf = 2^18;
X = abs(fft(sig .* w, Nf));  X = X(1:Nf/2+1);
f = (0:Nf/2) * fs / Nf;
band = f > 0.8*f0guess & f < 1.2*f0guess;
[~, i0] = max(X .* band);
la = log(X(i0-1:i0+1) + 1e-30);
f0 = f(i0) + 0.5*(la(1) - la(3)) / (la(1) - 2*la(2) + la(3)) * (f(2) - f(1));
amps = zeros(1, nh);
for k = 1:nh
    sel = f > (k - 0.3)*f0 & f < (k + 0.3)*f0;
    amps(k) = max(X(sel));
end
end

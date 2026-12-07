function [r, f, Zin, H] = reflection_from_zin(P, fs, N, fcut)
%REFLECTION_FROM_ZIN  r(t) = IFFT{(Zin - Z0)/(Zin + Z0)} (Kuang Eq. 6), with a raised-cosine low-pass above fcut.
if nargin < 3, N = 2^14; end
if nargin < 4, fcut = 8000; end
c = sheng_constants();
f = (0:N/2) * fs / N;
f(1) = f(2) / 2;
[Zin, H] = pipe_response(P, f);
Z0 = c.rho * c.c0 / (pi * P.rp^2);
R = (Zin - Z0) ./ (Zin + Z0);
w = ones(size(f));
band = f > fcut;
w(band) = 0.5*(1 + cos(pi * min(max((f(band) - fcut) / (0.25*fs - fcut + 1e-9), 0), 1)));
w(f > 0.5*fs*0.95) = 0;
Rw = R .* w;
Rw(end) = real(Rw(end));
r = real(ifft([Rw, conj(Rw(end-1:-1:2))]));
end

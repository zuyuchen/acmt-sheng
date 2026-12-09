function y = radiate(Uin, P, fs)
%RADIATE  Radiated pressure at the radiating opening, following Kuang's Eq. 17:
%   y = IFFT{ H(f) Uin(f) } with H = P_out / U_in from pipe_response (pressure at the slot for P3,
%   at the open end for P0-P2). Band-limited to 10 kHz; arbitrary overall scale.
N = 2^nextpow2(2*numel(Uin));
f = (0:N/2) * fs / N;  f(1) = 1e-3;
[~, H] = pipe_response(P, f);
G = H .* (f < 10000);
G(1) = 0;  G(end) = real(G(end));
Gfull = [G, conj(G(end-1:-1:2))];
y = real(ifft(fft(Uin(:).', N) .* Gfull));
y = y(1:numel(Uin));
end

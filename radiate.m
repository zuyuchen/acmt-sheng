function y = radiate(Uin, P, fs, mode)
%RADIATE  Radiated signal from the flow into the pipe.
%   y = radiate(Uin, P, fs)         pressure at the radiating opening, Kuang's Eq. 17
%                                   (the slot for P3, the open end for P0-P2)
%   y = radiate(Uin, P, fs, 'far')  far field of the opening as a monopole, p_far ~ j*omega*U_open,
%                                   with U_open = P_slot/Z_s (P3) or P_end/Z_L (P0-P2)
%   Band-limited to 10 kHz; arbitrary overall scale.
if nargin < 4, mode = 'pipe'; end
N = 2^nextpow2(2*numel(Uin));
f = (0:N/2) * fs / N;  f(1) = 1e-3;
[~, H, Hu] = pipe_response(P, f);
if strcmp(mode, 'far')
    G = 1i*2*pi*f .* Hu;
else
    G = H;
end
G = G .* (f < 10000);
G(1) = 0;  G(end) = real(G(end));
Gfull = [G, conj(G(end-1:-1:2))];
y = real(ifft(fft(Uin(:).', N) .* Gfull));
y = y(1:numel(Uin));
end

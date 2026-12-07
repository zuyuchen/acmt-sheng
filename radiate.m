function y = radiate(Uin, P, fs)
%RADIATE  Far-field pressure ~ d/dt of radiated volume flow: IFFT{ j w H(f) Uin(f) } (arbitrary scale).
N = 2^nextpow2(2*numel(Uin));
f = (0:N/2) * fs / N;  f(1) = 1e-3;
[~, H] = pipe_response(P, f);
G = H .* (1i*2*pi*f) .* (f < 10000);
G(1) = 0;  G(end) = real(G(end));
Gfull = [G, conj(G(end-1:-1:2))];
y = real(ifft(fft(Uin(:).', N) .* Gfull));
y = y(1:numel(Uin));
end

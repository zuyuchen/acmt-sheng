function out = simulate_dwg(bq, N, fs, pblow, reed)
%SIMULATE_DWG  Reed + slit flow + digital-waveguide pipe.
%   Pipe: returning wave p-[n] = G(z) z^-N p+[n] (delay line + biquad, from dwg_design).
%   Reed and flow are identical to simulate_reed, with p_in = Z0 u_in + 2 p-, so the same
%   closed-form quadratic applies (here r0 = 0). Pipe cost per sample: one delay read, one biquad.
c = sheng_constants();
if nargin < 5, reed = c.reed; end
L = reed.L; W = reed.W; b = reed.b; Cc = reed.Cc;
m = reed.rho_r * W * L * reed.h * (1 + reed.alpha_m);
wr = 2*pi*reed.fr;  g = wr / reed.Q;  kf = 1.5*W*L/m;
dt = 1/fs;  sq = sqrt(2/c.rho);  Z0 = c.Z0;
b0 = bq(1); b1 = bq(2); b2 = bq(3); a1 = bq(4); a2 = bq(5);
Nn = numel(pblow);
buf = zeros(1, N);  widx = 1;           % circular delay line of past p+
x1 = 0; x2 = 0; y1 = 0; y2 = 0;         % biquad state
x = zeros(1, Nn + 1);  xprev = 0;
Uin = zeros(1, Nn);  p2 = zeros(1, Nn);
for n = 1:Nn
    dout = buf(widx);                                       % p+ from N samples ago
    pminus = b0*dout + b1*x1 + b2*x2 - a1*y1 - a2*y2;
    x2 = x1; x1 = dout; y2 = y1; y1 = pminus;
    xn = x(n);
    Ur = 0.4*W*L*(xn - xprev)/dt;
    F = W*sqrt(xn^2 + b^2) + 2*L*sqrt(0.16*xn^2 + b^2);
    P = pblow(n) - 2*pminus - Z0*Ur;
    a = Z0*Cc*F*sq;
    s = 0.5*(-a + sqrt(a^2 + 4*abs(P)));
    U = sign(P)*Cc*F*sq*s;
    u = U + Ur;
    p = Z0*u + 2*pminus;
    Uin(n) = u;  p2(n) = p;
    buf(widx) = 0.5*(p + Z0*u);                              % outgoing wave p+
    widx = mod(widx, N) + 1;
    fn = kf*(pblow(n) - p);
    x(n + 1) = (dt^2*(fn - wr^2*xn) + 2*xn - xprev*(1 - g*dt/2)) / (1 + g*dt/2);
    xprev = xn;
end
out.x = x(1:Nn);  out.Uin = Uin;  out.p2 = p2;
end

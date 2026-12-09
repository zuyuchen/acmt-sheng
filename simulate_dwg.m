function out = simulate_dwg(W, fs, pblow, reed)
%SIMULATE_DWG  Free reed + slit flow coupled to an acmt digital-waveguide pipe (dwg class, Scavone).
%   out = simulate_dwg(W, fs, pblow)   W from acmt_dwg_pipe (P1 or P2), input end anechoic.
%
%   Each sample, following acmt's dwgex6 pattern:
%     p-  = W.getNextPminus()          wave returning to the reed end (one scattering pass)
%     pressure at the pipe foot  p2 = p+ + p- ,  flow  Uin = (p+ - p-) / Z0
%       => p2 = Z0 Uin + 2 p-, the same form as simulate_reed with r0 = 0, so the same closed-form
%          quadratic for the slit flow applies
%     W.processInput(p+), with p+ = p- + Z0 Uin
%   Reed and flow equations are identical to simulate_reed (Kuang Eqs. 3-4, inertia term dropped).
c = sheng_constants();
if nargin < 4, reed = c.reed; end
L = reed.L; Wd = reed.W; b = reed.b; Cc = reed.Cc;
m = reed.rho_r * Wd * L * reed.h * (1 + reed.alpha_m);
wr = 2*pi*reed.fr;  g = wr / reed.Q;  kf = 1.5*Wd*L/m;
dt = 1/fs;  sq = sqrt(2/c.rho);  Z0 = c.Z0;
W.reset();
Nn = numel(pblow);
x = zeros(1, Nn + 1);  xprev = 0;
Uin = zeros(1, Nn);  p2 = zeros(1, Nn);
for n = 1:Nn
    pminus = W.getNextPminus();
    xn = x(n);
    Ur = 0.4*Wd*L*(xn - xprev)/dt;
    F = Wd*sqrt(xn^2 + b^2) + 2*L*sqrt(0.16*xn^2 + b^2);
    P = pblow(n) - 2*pminus - Z0*Ur;
    a = Z0*Cc*F*sq;
    s = 0.5*(-a + sqrt(a^2 + 4*abs(P)));
    u = sign(P)*Cc*F*sq*s + Ur;
    p = Z0*u + 2*pminus;
    Uin(n) = u;  p2(n) = p;
    W.processInput(pminus + Z0*u);
    fn = kf*(pblow(n) - p);
    x(n + 1) = (dt^2*(fn - wr^2*xn) + 2*xn - xprev*(1 - g*dt/2)) / (1 + g*dt/2);
    xprev = xn;
end
out.x = x(1:Nn);  out.Uin = Uin;  out.p2 = p2;
end

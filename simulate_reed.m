function out = simulate_reed(r, Z0, fs, pblow, reed)
%SIMULATE_REED  Time-domain free reed + pipe (Hikichi 2003 / Kuang 2016).
%   Reed:  x'' + (wr/Q) x' + wr^2 (x - x0) = 1.5 W L / m (p - p2)         (Kuang Eq. 3; Hikichi Eq. 1)
%   Flow:  p - p2 = rho/2 (U / (C F(x)))^2   [flow-inertia term dropped]  (Kuang Eq. 4)
%          F(x) = W sqrt(x^2 + b^2) + 2 L sqrt((0.6 x0 + 0.4 x)^2 + b^2)   (Hikichi; x0 = 0 for the sho)
%   Pipe:  p2 = Z0 Uin + r * (p2 + Z0 Uin),  Uin = U + 0.4 W L dx/dt        (Kuang Eq. 5)
%   r(1) (the t = 0 sample) is folded into an effective impedance so the scheme stays explicit.
c = sheng_constants();
if nargin < 5, reed = c.reed; end
L = reed.L; W = reed.W; b = reed.b; Cc = reed.Cc;
x0 = 0;  if isfield(reed, 'x0'), x0 = reed.x0; end   % initial (rest) displacement of the tip
m = reed.rho_r * W * L * reed.h * (1 + reed.alpha_m);
wr = 2*pi*reed.fr;  g = wr / reed.Q;  kf = 1.5*W*L/m;
dt = 1/fs;  sq = sqrt(2/c.rho);

r = r(:).';
r0 = r(1);
rr = fliplr(r(2:end));                % reversed tail, for a dot product with the history
M = numel(rr);
Z0e = Z0 * (1 + r0) / (1 - r0);
N = numel(pblow);
hist = zeros(1, N + M);               % q(n) = p2(n) + Z0 Uin(n), left-padded with zeros
x = zeros(1, N + 1);  U = zeros(1, N);  p2 = zeros(1, N);  Uin = zeros(1, N);
x(1) = x0;  xprev = x0;
for n = 1:N
    xn = x(n);
    Ur = 0.4*W*L*(xn - xprev)/dt;
    hn = (rr * hist(n:n+M-1).') / (1 - r0);
    F = W*sqrt(xn^2 + b^2) + 2*L*sqrt((0.6*x0 + 0.4*xn)^2 + b^2);
    % p - p2 = rho/2 (U/(C F))^2 and p2 = Z0e (U + Ur) + hn  ->  quadratic in s = sqrt|p - p2|
    Pd = pblow(n) - hn - Z0e*Ur;
    a = Z0e * Cc * F * sq;
    s = 0.5*(-a + sqrt(a^2 + 4*abs(Pd)));
    Un = sign(Pd) * Cc * F * sq * s;
    Uinn = Un + Ur;
    p2n = Z0e*Uinn + hn;
    U(n) = Un;  Uin(n) = Uinn;  p2(n) = p2n;
    hist(n + M) = p2n + Z0*Uinn;
    fn = kf * (pblow(n) - p2n);
    xnext = (dt^2*(fn - wr^2*(xn - x0)) + 2*xn - xprev*(1 - g*dt/2)) / (1 + g*dt/2);   % centred differences
    xprev = xn;
    x(n + 1) = xnext;
end
out.x = x(1:N);  out.U = U;  out.p2 = p2;  out.Uin = Uin;
end

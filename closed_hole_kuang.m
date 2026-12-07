function [Za, Zs] = closed_hole_kuang(f, rp, rh, tw)
%CLOSED_HOLE_KUANG  Closed finger hole exactly as printed in Kuang Eqs. 14-15: Lefebvre & Scavone's inner
%   correction t_i (without its frequency factor) and a Dalmont-type closed series correction t_a.
%   Optional alternative to acmt's tmmTonehole; select with c.holeModel = 'Kuang2016'.
c = sheng_constants();
k = 2*pi*f / c.c0;
d = rh / rp;
ZH = c.rho * c.c0 / (pi * rh^2);
ta = -rh * d^2 / (1.78 / tanh(1.84*tw/rh) + 0.94 + 0.54*d + 0.285*d^2);
tm = (1 + 0.207*d^3) * rh * d / 8;
ti = (0.822 - 0.095*d - 1.566*d^2 + 2.138*d^3 - 1.64*d^4 + 0.502*d^5) * rh;
Za = 1i * k * ZH * ta;
Zs = 1i * ZH * (k*ti - 1 ./ tan(k*(tw + tm)));
end

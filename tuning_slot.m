function [Za, Zs] = tuning_slot(f, rp, hs, ws, tw, useRucz)
%TUNING_SLOT  Open rectangular slot ("sound window") as a radiating side hole (Kuang Eqs. 10-13).
%   useRucz = true applies the hs/ws factor of Rucz et al. (2015) to the series length correction.
%   Air constants come from sheng_constants (acmt's thermoConstants).
if nargin < 6, useRucz = true; end
c = sheng_constants();
k = 2*pi*f / c.c0;
rw = sqrt(hs*ws/pi);                 % equivalent radius (same area)
d = rw / rp;
ZH = c.rho * c.c0 / (hs*ws);
ti = (0.82 - 1.4*d^2 + 0.75*d^2.7) * rw;
tm = (1 + 0.207*d^3) * rw * d / 8;
kr = k * rw;
Rmag = (1 + 0.323*kr - 0.077*kr.^2) ./ (1 + 0.323*kr + (1 - 0.077)*kr.^2);
dL = 0.8216 * rw ./ (1 + (0.77*kr).^2 ./ (1 + 0.77*kr));
asp = hs / ws;
ecc2 = 1 - 1/asp^2;
Keps = 2/pi * (1 - ecc2)^0.25 * ellipke(ecc2);     % elliptical-aperture correction K(eps)
R = -Rmag .* exp(-2i * k .* Keps .* dL);           % pressure reflection at the aperture (-> -1 at low f)
% NOTE: Kuang's Eq. 11 prints Zr = Z (1-R)/(1+R). With R -> -1 that makes the slot almost closed
% (the pipe then still sounds with the finger hole open). The physical radiation impedance is:
Zr = ZH * (1 + R) ./ (1 - R);
Zs = 1i * k * ZH * (ti + tw + tm) + Zr;            % Eq. 10
if useRucz, fac = hs/ws; else, fac = 1; end
ta = -0.28 * d^4 * rw * fac;                       % Eq. 13
Za = 1i * k * ZH * ta;                             % Eq. 12
end

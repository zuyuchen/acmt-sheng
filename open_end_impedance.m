function ZL = open_end_impedance(f, a, radType)
%OPEN_END_IMPEDANCE  Radiation impedance (Pa s/m^3) of the pipe's open top end, radius a.
%   radType = 'kuang': Kuang et al. (2016), text after Eq. 8, ZL = Z0 [0.25 (k a)^2 + j 0.61 k a].
%   Any other value is passed to acmt's radiation.m (e.g. 'unflanged-silva-noncausal').
c = sheng_constants();
if strcmp(radType, 'kuang')
    k = 2*pi*f / c.c0;
    ZL = (c.rho*c.c0/(pi*a^2)) * (0.25*(k*a).^2 + 1i*0.61*k*a);
else
    ZL = radiation(a, f, c.T, radType);
end
ZL = ZL(:).';
end

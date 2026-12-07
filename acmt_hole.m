function T = acmt_hole(f, rp, rh, height, state, model)
%ACMT_HOLE  Finger-hole transfer matrix. Default: acmt's tmmTonehole (Lefebvre & Scavone 2012),
%   open (state 1) or closed (state 0). model = 'Kuang2016' uses Kuang's Eqs. 14-15 (closed only).
c = sheng_constants();
if nargin < 6, model = c.holeModel; end
if strcmp(model, 'Kuang2016')
    if state, error('acmt_hole: the Kuang2016 option covers the closed hole only.'); end
    [Za, Zs] = closed_hole_kuang(f, rp, rh, height);
    T = tm_tee(Za, Zs);
    return
end
G = sectionLosses(rh, rh, 0, f, c.T, c.lossType);
[T.A, T.B, T.C, T.D] = tmmTonehole(rh/rp, rh, height, state, G, model, c.T);
end

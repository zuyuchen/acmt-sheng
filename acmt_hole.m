function T = acmt_hole(f, rp, rh, height, state, model)
%ACMT_HOLE  Finger-hole transfer matrix (struct A, B, C, D).
%   model = 'Kuang2016': Kuang's Eqs. 14-15 as printed (closed hole). An open hole has no printed model
%   in Kuang, so it falls back to acmt's tmmTonehole (Lefebvre & Scavone 2012).
%   Any other model name is passed to acmt's tmmTonehole ('Lefebvre2012', 'Dalmont2002', 'Keefe1990').
c = sheng_constants();
if nargin < 6, model = c.holeModel; end
if strcmp(model, 'Kuang2016') && ~state
    [Za, Zs] = closed_hole_kuang(f, rp, rh, height);
    T = tm_tee(Za, Zs);
    return
end
if strcmp(model, 'Kuang2016'), model = 'Lefebvre2012'; end
G = sectionLosses(rh, rh, 0, f, c.T, c.lossType);
[T.A, T.B, T.C, T.D] = tmmTonehole(rh/rp, rh, height, state, G, model, c.T);
end

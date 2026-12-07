function [Zin, H] = pipe_response(P, f)
%PIPE_RESPONSE  Input impedance at the reed (Pa s/m^3) and output transfer function H = U_out / U_in.
%   Cylinders, the finger hole and the open-end radiation come from acmt (Scavone): sectionLosses,
%   tmmCylCone, tmmTonehole and radiation. The rectangular tuning slot (Kuang Eqs. 10-13) is this
%   project's tuning_slot.m. The cascade follows Kuang et al. (2016), Fig. 3 and Eq. 7.
%   H: without a slot, the flow out of the open end; with a slot, the flow radiated by the slot
%   (Kuang Eq. 17 computes the pressure at the slot; radiate.m uses j*omega*U_slot).
c = sheng_constants();
f = f(:).';
rp = P.rp;
ZL = radiation(rp, f, c.T, c.radType);              % acmt: open top end, not normalized
ZL = ZL(:).';
one = ones(size(f));
M = struct('A', one, 'B', 0*one, 'C', 0*one, 'D', one);
pos = 0;
if ~isempty(P.hole)
    zh = P.hole(1); rh = P.hole(2); th = P.hole(3);
    M = tm_mul(M, acmt_cylinder(f, zh - pos, rp)); pos = zh;
    M = tm_mul(M, acmt_hole(f, rp, rh, th, double(P.holeOpen)));
end
if isempty(P.slot)
    M = tm_mul(M, acmt_cylinder(f, P.L - pos, rp));
    Zin = (M.A.*ZL + M.B) ./ (M.C.*ZL + M.D);
    H = 1 ./ (M.C.*ZL + M.D);
    return
end
zs = P.slot(1); hs = P.slot(2); ws = P.slot(3); tw = P.slot(4);
M = tm_mul(M, acmt_cylinder(f, zs - pos, rp));
[Za, Zs] = tuning_slot(f, rp, hs, ws, tw, true);
Tup = acmt_cylinder(f, P.Ltop, rp);
Zup = (Tup.A.*ZL + Tup.B) ./ (Tup.C.*ZL + Tup.D);   % pipe above the slot, seen from the slot
Zright = Za/2 + Zup;
Znode = 1 ./ (1./Zs + 1./Zright);
Zslot_in = Za/2 + Znode;
Zin = (M.A.*Zslot_in + M.B) ./ (M.C.*Zslot_in + M.D);
U1 = 1 ./ (M.C.*Zslot_in + M.D);                    % flow reaching the slot, per unit U_in
H = (U1 .* Znode) ./ Zs;                            % flow radiated through the slot
end

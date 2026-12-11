function [Zin, H, Hu] = pipe_response(P, f)
%PIPE_RESPONSE  Input impedance at the reed (Pa s/m^3) and output transfer function H = P_out / U_in.
%   Cascade after Kuang et al. (2016), Fig. 3 and Eq. 7. Lossy cylinders and air constants come from
%   acmt (sectionLosses, tmmCylCone, thermoConstants). The open-end radiation and the finger hole follow
%   Kuang by default (P.radType = 'kuang', P.holeModel = 'Kuang2016'), with acmt's models as options.
%   The rectangular tuning slot (Kuang Eqs. 10-13) is tuning_slot.m.
%   H follows Kuang's Eq. 17: P_out = (D Zin - B)/(AD - BC) * U_in, the pressure at the radiating
%   opening, i.e. at the slot when there is one, otherwise at the open end of the pipe.
%   Hu = U_open / U_in is the flow out of that opening (U_slot = P_slot/Z_s, or U_end = P_end/Z_L),
%   used by radiate(..., 'far') for the far field.
f = f(:).';
rp = P.rp;
ZL = open_end_impedance(f, rp, P.radType);
one = ones(size(f));
M = struct('A', one, 'B', 0*one, 'C', 0*one, 'D', one);
pos = 0;
if ~isempty(P.hole)
    zh = P.hole(1); rh = P.hole(2); th = P.hole(3);
    M = tm_mul(M, acmt_cylinder(f, zh - pos, rp)); pos = zh;
    M = tm_mul(M, acmt_hole(f, rp, rh, th, double(P.holeOpen), P.holeModel));
end
if isempty(P.slot)
    M = tm_mul(M, acmt_cylinder(f, P.L - pos, rp));
    Zload = ZL;                                       % radiating opening = open end
else
    zs = P.slot(1); hs = P.slot(2); ws = P.slot(3); tw = P.slot(4);
    M = tm_mul(M, acmt_cylinder(f, zs - pos, rp));
    [Za, Zs] = tuning_slot(f, rp, hs, ws, tw, true);
    Tup = acmt_cylinder(f, P.Ltop, rp);
    Zup = (Tup.A.*ZL + Tup.B) ./ (Tup.C.*ZL + Tup.D);  % pipe above the slot, seen from the slot
    Zright = Za/2 + Zup;
    Znode = 1 ./ (1./Zs + 1./Zright);
    Zload = Za/2 + Znode;                              % slot T-network, seen from below
end
Zin = (M.A.*Zload + M.B) ./ (M.C.*Zload + M.D);
Pout = (M.D.*Zin - M.B) ./ (M.A.*M.D - M.B.*M.C);      % Kuang Eq. 17: pressure at the end of the cascade
if isempty(P.slot)
    H = Pout;                                          % pressure at the open end
    Hu = Pout ./ ZL;                                   % flow out of the open end, U_end = P_end / Z_L
else
    H = Pout .* Znode ./ Zload;                        % pressure at the slot node (through the series Za/2)
    Hu = H ./ Zs;                                      % flow out of the slot, U_slot = P_slot / Z_s
end
end

function R = dwg_roundtrip(f, P1)
%DWG_ROUNDTRIP  Reflection seen from the reed end of pipe P1, R = (Zin - Z0)/(Zin + Z0), with Zin
%   from the acmt-based transfer-matrix model. This is the target the waveguide loop filter is fitted to.
c = sheng_constants();
Zin = pipe_response(P1, f(:).');
R = (Zin - c.Z0) ./ (Zin + c.Z0);
R = R(:);
end

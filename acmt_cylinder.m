function T = acmt_cylinder(f, L, a)
%ACMT_CYLINDER  Lossy cylinder transfer matrix from acmt (sectionLosses + tmmCylCone), as a struct.
c = sheng_constants();
[G, Zc] = sectionLosses(a, a, L, f, c.T, c.lossType);
[T.A, T.B, T.C, T.D] = tmmCylCone(a, a, L, G, Zc);
end

function T = tm_tee(Za, Zs)
%TM_TEE  Symmetric T network for a side hole (Kuang Eq. 9): series Za/2, shunt Zs, series Za/2.
T.A = 1 + Za ./ (2*Zs);
T.B = Za .* (1 + Za ./ (4*Zs));
T.C = 1 ./ Zs;
T.D = T.A;
end

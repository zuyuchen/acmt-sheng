function T = tm_mul(T1, T2)
%TM_MUL  Element-wise product of two transfer-matrix structs (cascade T1 then T2).
T.A = T1.A.*T2.A + T1.B.*T2.C;
T.B = T1.A.*T2.B + T1.B.*T2.D;
T.C = T1.C.*T2.A + T1.D.*T2.C;
T.D = T1.C.*T2.B + T1.D.*T2.D;
end

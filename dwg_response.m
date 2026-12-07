function R = dwg_response(f, bq, N)
%DWG_RESPONSE  Reflection seen by the reed for the waveguide: biquad G(z) times an N-sample delay.
%   bq = [b0 b1 b2 a1 a2]
c = sheng_constants();
z1 = exp(-2i*pi*f/c.fs);
G = (bq(1) + bq(2)*z1 + bq(3)*z1.^2) ./ (1 + bq(4)*z1 + bq(5)*z1.^2);
R = G .* z1.^N;
end

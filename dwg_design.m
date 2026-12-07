function [bq, N, peakErr] = dwg_design(P1)
%DWG_DESIGN  Waveguide model of the cylinder P1: an N-sample delay line plus one biquad loop filter.
%   Independent of acmt's dwg class: for each candidate N, one biquad is fitted to exp(+jwN) * R(f), where
%   R(f) is P1's input reflection from the acmt-based transfer matrices, by the
%   Steiglitz-McBride iteration (linear least squares, no toolbox). The stable fit whose first five
%   impedance peaks best match the TMM cylinder is kept.
c = sheng_constants();
f = linspace(60, 6000, 600).';
w = 2*pi*f / c.fs;
T = dwg_roundtrip(f, P1);
wt = 1 ./ sqrt(f/500 + 1);
ff = linspace(50, 4000, 8000);
ref = peak_freqs(abs(pipe_response(P1, ff)), ff, 5);
best = inf;  bq = [];  N = [];
for Nc = 55:67
    tgt = T .* exp(1i*w*Nc);
    z1 = exp(-1i*w);  z2 = z1.^2;
    a = [1 0 0];
    for it = 1:20                                  % Steiglitz-McBride
        den = a(1) + a(2)*z1 + a(3)*z2;
        A = [ones(size(z1)), z1, z2, -tgt.*z1, -tgt.*z2] .* (wt ./ den);
        rhs = tgt .* wt ./ den;
        p = [real(A); imag(A)] \ [real(rhs); imag(rhs)];
        a = [1, p(4), p(5)];
    end
    cand = p.';
    if max(abs(roots([1, cand(4), cand(5)]))) >= 0.99, continue; end
    pk = peak_freqs(abs(zin_of(dwg_response(ff, cand, Nc))), ff, 5);
    if numel(pk) < 5, continue; end
    err = max(abs(pk - ref));
    if err < best, best = err; bq = cand; N = Nc; end
end
peakErr = best;
end

function Z = zin_of(R)
c = sheng_constants();
Z = c.Z0 * (1 + R) ./ (1 - R);
end

function pk = peak_freqs(z, f, n)
i = find(z(2:end-1) > z(1:end-2) & z(2:end-1) > z(3:end)) + 1;
pk = f(i(1:min(n, numel(i))));
end

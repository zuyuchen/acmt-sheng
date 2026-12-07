function [P, x] = tune_pipe(make, target, lo, hi)
%TUNE_PIPE  Bisection on one length so that the first Zin peak equals target (Hz).
%   make is a function handle x -> pipe struct.
for it = 1:40
    mid = 0.5*(lo + hi);
    if first_peak(make(mid)) > target, lo = mid; else, hi = mid; end
end
x = 0.5*(lo + hi);
P = make(x);
end

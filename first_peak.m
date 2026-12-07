function fpk = first_peak(P, fmax)
%FIRST_PEAK  Frequency of the first local maximum of |Zin|.
if nargin < 2, fmax = 1500; end
f = linspace(50, fmax, 20000);
z = abs(pipe_response(P, f));
i = find(z(2:end-1) > z(1:end-2) & z(2:end-1) > z(3:end), 1) + 1;
fpk = f(i);
end

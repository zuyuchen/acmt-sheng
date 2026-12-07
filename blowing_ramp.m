function p = blowing_ramp(fs, dur, p0, trise)
%BLOWING_RAMP  Linear rise from 0 to p0 over trise seconds, then constant.
if nargin < 4, trise = 0.02; end
t = (0:round(dur*fs)-1) / fs;
p = p0 * min(t / trise, 1);
end

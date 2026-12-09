function [fp, hp] = peaks3(f, z, n)
%PEAKS3  First n (default 3) peaks of |Z|: frequencies and heights, refined by parabolic interpolation on log|Z|.
if nargin < 3, n = 3; end
z = z(:).';  f = f(:).';
i = find(z(2:end-1) > z(1:end-2) & z(2:end-1) > z(3:end)) + 1;  i = i(1:min(n, numel(i)));
fp = zeros(1, numel(i));  hp = z(i);
for k = 1:numel(i)
    l = log(z(i(k)-1:i(k)+1));
    fp(k) = f(i(k)) + 0.5*(l(1) - l(3))/(l(1) - 2*l(2) + l(3))*(f(2) - f(1));
end
end

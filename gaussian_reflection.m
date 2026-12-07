function g = gaussian_reflection(fs, T, sigma, area, N)
%GAUSSIAN_REFLECTION  Gaussian pulse of given delay T (s), width sigma (s) and area (sum of samples).
t = (0:N-1) / fs;
g = exp(-0.5*((t - T)/sigma).^2);
g = g * area / sum(g);
end

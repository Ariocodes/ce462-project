function [sigma, flag] = estimate_noise(y)
% ESTIMATE_NOISE  Blind noise estimate from the DEGRADED image only (no clean image involved).
% y: degraded image, double, range [0,255]
% sigma: estimated std of the Gaussian-like noise (gray levels)
% flag: logical mask of suspected impulse (salt-and-pepper) pixels
% Idea: noise is added AFTER the blur, so it dominates the finest-scale detail of the image.
% The 2x2 Haar "diagonal" coefficient d = (a-b-c+dd)/2 of pure noise has std = sigma, and the
% median absolute value (MAD) / 0.6745 is a robust estimate of that std.

[H, W] = size(y);
H2 = 2*floor(H/2);
W2 = 2*floor(W/2);
a = y(1:2:H2, 1:2:W2);
b = y(2:2:H2, 1:2:W2);
c = y(1:2:H2, 2:2:W2);
d = y(2:2:H2, 2:2:W2);
dd = (a - b - c + d) / 2;

% Pass 1: rough estimate (inflated a little by impulses)
sigma0 = median(abs(dd(:))) / 0.6745;

% Impulse detection: a pixel stuck at 0 or 255 that also disagrees strongly with its 3x3 median.
% ASSUMPTION to check on your data: impulses are exactly 0/255
med  = medfilt2(y, [3 3], 'symmetric');
flag = (y <= 0 | y >= 255) & (abs(y - med) > 3*sigma0);

% Pass 2: re-estimate using only 2x2 blocks that contain no flagged pixel
fb = flag(1:2:H2,1:2:W2) | flag(2:2:H2,1:2:W2) | flag(1:2:H2,2:2:W2) | flag(2:2:H2,2:2:W2);
sigma = median(abs(dd(~fb))) / 0.6745;
end

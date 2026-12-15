function [xhat, info] = restore_image(y8, P)
% CALLS:
%   estimate_noise.m
%   make_dct_dict.m
%   omp_masked_patch.m


% v0 pipeline: blind noise estimate -> masked OMP over DCT dictionary -> patch averaging.
% y8 : uint8 DEGRADED image.   
% P : parameter struct from default_params().
% This function must never see a clean image. It receives the degraded image only.
tic;
y = double(y8);
[H, W] = size(y);
p = P.patch;


% make_dct_dict.m
D = make_dct_dict(p, P.m);

% 1. blind estimates from y (estimate_noise.m)
[sigma, flag] = estimate_noise(y); 
valid = ~flag;


rows = unique([1:P.step:H-p+1, H-p+1]); % patch top-left corners (always cover the borders)
cols = unique([1:P.step:W-p+1, W-p+1]);
acc = zeros(H, W);  
cnt = zeros(H, W);
nnzTot = 0;  
nPatch = 0;


for r = rows
    for c = cols
        yp = y(r:r+p-1, c:c+p-1);
        vp = valid(r:r+p-1, c:c+p-1);
        
        % 2. sparse code (omp_masked_patch.m)
        [xp, k] = omp_masked_patch(D, yp(:), vp(:), P.C * sigma, P.Kmax);

        acc(r:r+p-1, c:c+p-1) = acc(r:r+p-1, c:c+p-1) + reshape(xp, p, p);
        cnt(r:r+p-1, c:c+p-1) = cnt(r:r+p-1, c:c+p-1) + 1;
        nnzTot = nnzTot + k;  
        nPatch = nPatch + 1;
    end
end
xhat = uint8(round(min(max(acc ./ cnt, 0), 255))); % 3. aggregate overlapping patches

info.sigma = sigma;
info.flagPct = 100 * mean(flag(:));
info.avgNnz = nnzTot / nPatch; % report this: average non-zeros per patch
info.seconds = toc;
end

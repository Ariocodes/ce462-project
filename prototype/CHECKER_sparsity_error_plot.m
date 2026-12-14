% P03_SPARSITY_ERROR_PLOT
% WHAT THIS SCRIPT DOES:
%   Shows how the reconstruction error of a patch goes down as OMP adds more atoms
%   (sparsity vs. error), and how many atoms OMP actually uses per patch.
%
% WHY IS THIS USEFUL?
%   - It shows the trade-off at the heart of the sparse model:
%       few atoms  -> large error (image too smooth)
%       many atoms -> small error, but we start copying the NOISE back into the image
%   - It shows WHERE our stopping rule cuts: OMP stops when the error reaches the noise level.
%
% NOTE: Only the DEGRADED image is used. No clean image is needed for this plot.
%
% OUTPUT FILE (saved in results/):
%   sparsity_error_kodim05.png

root    = fileparts(mfilename('fullpath'));
dataDir = fullfile(root, 'project_images');
resDir  = fullfile(root, 'results');
if ~isfolder(resDir), mkdir(resDir); end


%% STEP 1: Load one representative degraded image and the settings
id = 'kodim05';                                   % representative image (can be changed)
y  = double(imread(fullfile(dataDir, 'degraded', ['degraded_' id '.png'])));
[H, W] = size(y);

P = default_params();                             % same settings as the real pipeline
p = P.patch;                                      % 8x8 patches
D = make_dct_dict(p, P.m);                        % same 256-atom DCT dictionary

[sigma, flag] = estimate_noise(y);                % estimated noise level (from degraded image only)
valid = ~flag;                                    % pixels we trust (not salt-and-pepper)


%% STEP 2: Run OMP on many patches and record the error after each new atom
Kplot = 20;          % let OMP add up to 20 atoms so we see the whole curve
step  = 8;           % use every 8th patch position (enough patches, much faster)

rows = 1:step:H-p+1;
cols = 1:step:W-p+1;
nP   = numel(rows) * numel(cols);

R       = nan(nP, Kplot+1);   % error curve of every patch (row = patch, column = number of atoms)
nnzList = zeros(nP, 1);       % how many atoms the REAL pipeline uses for each patch
i = 0;

for r = rows
    for c = cols
        i  = i + 1;
        yp = y(r:r+p-1, c:c+p-1);       % one 8x8 noisy patch
        vp = valid(r:r+p-1, c:c+p-1);   % which of its pixels we trust
        nv = nnz(vp);

        % (a) Error curve: error bound = 0, so OMP never stops early and adds all 20 atoms.
        [~, ~, h] = omp_masked_patch(D, yp(:), vp(:), 0, Kplot);
        if numel(h) == Kplot+1
            R(i, :) = h / sqrt(nv);     % divide by sqrt(#pixels) -> error per pixel (gray levels)
        end

        % (b) The real pipeline: OMP stops when error <= C * sigma (our stopping rule).
        [~, nnzList(i)] = omp_masked_patch(D, yp(:), vp(:), P.C * sigma, P.Kmax);
    end
end

meanErr = mean(R, 1, 'omitnan');        % average error curve over all patches
fprintf('%s: sigma_hat = %.1f, stop threshold = %.1f, avg atoms per patch = %.2f\n', ...
        id, sigma, P.C*sigma, mean(nnzList));


%% STEP 3: Draw the two plots side by side
f = figure('Color', 'w', 'Position', [100 100 1200 420]);
tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

% Left: error vs number of atoms
nexttile;
plot(0:Kplot, meanErr, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 4); hold on;
yline(P.C * sigma, 'r--', 'OMP stops here (C \cdot \sigma)', 'LineWidth', 1.2);
yline(sigma, 'k:', 'estimated noise level \sigma', 'LabelHorizontalAlignment', 'left');
xlabel('number of atoms used (sparsity k)');
ylabel('residual error per pixel (gray levels)');
title(sprintf('Sparsity vs. error (%s)', id));
grid on;

% Right: how many atoms OMP actually picked per patch
nexttile;
histogram(nnzList, -0.5:1:P.Kmax+0.5);
xline(mean(nnzList), 'r--', sprintf('average = %.2f', mean(nnzList)), 'LineWidth', 1.2);
xlabel('atoms used per patch');
ylabel('number of patches');
title('Atoms chosen by OMP with our stopping rule');
grid on;

exportgraphics(f, fullfile(resDir, ['sparsity_error_' id '.png']), 'Resolution', 150);
fprintf('Saved sparsity_error_%s.png in %s\n', id, resDir);

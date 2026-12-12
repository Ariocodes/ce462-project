% P02_VISUALIZE_DICTIONARY
% WHAT THIS SCRIPT DOES:
%   Shows the dictionary our algorithm uses, and measures how similar its atoms are.
%
% WHAT IS THE DICTIONARY?
%   A collection of small 8x8 "building block" patterns called ATOMS.
%   Our algorithm rebuilds every 8x8 patch of the image by adding up only a FEW of these atoms.
%   (That "only a few" idea is what SPARSE means.)
%
% WHICH DICTIONARY DO WE USE?
%   An overcomplete DCT dictionary: 256 atoms for 64-pixel patches.
%   A normal DCT would have exactly 64 atoms. We use 256 (4 times more), so it is REDUNDANT:
%   more choices -> the algorithm can find a better match with fewer atoms.
%
% NOTE: No image is used here (clean or degraded). The DCT dictionary is built from a formula.
%
% OUTPUT FILES (saved in results/):
%   dictionary_dct.png        : picture of all 256 atoms
%   dictionary_coherence.png  : chart showing how similar the atoms are to each other

root   = fileparts(mfilename('fullpath'));    % folder of this script
resDir = fullfile(root, 'results');           % output folder
if ~isfolder(resDir), mkdir(resDir); end      % create it if it does not exist


%% STEP 1: Build the dictionary (same one the restoration uses)
P = default_params();        % our settings: patch = 8, m = 16
p = P.patch;                 % patch size: 8x8 pixels
D = make_dct_dict(p, P.m);   % D is a 64 x 256 matrix: each COLUMN is one atom
[n, K] = size(D);            % n = 64 pixels per patch, K = 256 atoms


%% STEP 2: Measure the dictionary
% Redundancy = number of atoms / number of pixels = 256 / 64 = 4
%
% Mutual coherence (mu) = how similar the two MOST similar atoms are.
%   mu = 0 -> all atoms are completely different (ideal)
%   mu = 1 -> two atoms are identical (worst)
% We find it by comparing every atom with every other atom (inner product).
G  = D' * D;                     % 256 x 256 table: similarity of every atom pair
Go = abs(G - diag(diag(G)));     % remove the diagonal (an atom compared with itself = 1)
mu = max(Go(:));                 % the largest similarity = mutual coherence

fprintf('Dictionary size     : %d x %d  (%d atoms, each %dx%d)\n', n, K, K, p, p);
fprintf('Redundancy          : %.1fx\n', K/n);
fprintf('Mutual coherence mu : %.4f\n', mu);

% Theory link (l0 problem):
%   If a patch truly uses fewer than (1 + 1/mu)/2 atoms, OMP is GUARANTEED to find the exact
%   sparsest answer. With a high mu this number is very small, so OMP has no guarantee here
%   and works as a fast greedy APPROXIMATION of the l0 problem.
fprintf('OMP guarantee holds only if a patch uses fewer than %.2f atoms\n', (1 + 1/mu)/2);


%% STEP 3: Draw all 256 atoms as a 16 x 16 grid of small 8x8 tiles
% Top-left  = low frequency  (smooth, slowly changing patterns)
% Bottom-right = high frequency (fine, fast changing patterns)
% Top row = horizontal stripes only, left column = vertical stripes only,
% inside = mixtures of both (checkerboard-like).
m   = P.m;                       % 16 atoms per row/column of the grid
gap = 1;                         % 1-pixel white line between tiles
S   = m*p + (m+1)*gap;           % total size of the grid picture
img = ones(S, S);                % start with a white picture

for i = 1:m
    for j = 1:m
        a = reshape(D(:, (i-1)*m + j), p, p);   % take one atom (column) and make it 8x8

        % Stretch the atom's values to [0,1] so it is visible as gray levels
        rng_ = max(a(:)) - min(a(:));
        if rng_ < 1e-12
            a = 0.5 * ones(p);                  % the first (DC) atom is flat -> show as gray
        else
            a = (a - min(a(:))) / rng_;
        end

        % Place the tile at its position in the grid
        r0 = (i-1)*(p+gap) + gap + 1;
        c0 = (j-1)*(p+gap) + gap + 1;
        img(r0:r0+p-1, c0:c0+p-1) = a;
    end
end

f1 = figure('Color', 'w', 'Position', [100 100 700 720]);
imshow(imresize(img, 4, 'nearest'));            % enlarge 4x so the tiles are easy to see
title(sprintf('Overcomplete 2-D DCT dictionary: %d atoms of %dx%d (%.0fx redundant)', K, p, p, K/n));
exportgraphics(f1, fullfile(resDir, 'dictionary_dct.png'), 'Resolution', 150);


%% STEP 4: Chart of atom similarities
% Each bar counts how many atom pairs have a given similarity.
% The red line marks the largest one (mu).
vals = Go(triu(true(K), 1));     % every atom pair counted once
f2 = figure('Color', 'w', 'Position', [850 100 600 400]);
histogram(vals, 50);
xline(mu, 'r--', sprintf('\\mu = %.3f', mu), 'LabelVerticalAlignment', 'middle');
xlabel('|\langle d_i, d_j \rangle|  (similarity of two atoms)');
ylabel('number of atom pairs');
title('How similar are the atoms to each other?');
grid on;
exportgraphics(f2, fullfile(resDir, 'dictionary_coherence.png'), 'Resolution', 150);

fprintf('Saved dictionary_dct.png and dictionary_coherence.png in %s\n', resDir);

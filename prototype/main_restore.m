% Run the pipeline on the degraded images and save results to enhanced/
% THIS SCRIPT MUST NEVER READ project_images/clean.

root = fileparts(mfilename('fullpath'));
dataDir = fullfile(root, 'project_images');
outDir = fullfile(root, 'enhanced');
if ~isfolder(outDir), mkdir(outDir); end
if ~isfolder(fullfile(root,'results')), mkdir(fullfile(root,'results')); end

P = default_params();
idx = 1:24;     % <-- first try ONE image (idx = 1). Then set idx = 1:24 for the full run.
P.step = 4;     % <-- quick test; set to 2 (or 1) for the real run

L = struct('image', {}, 'sigma', {}, 'flagPct', {}, 'avgNnz', {}, 'seconds', {});

for i = idx
    id  = sprintf('kodim%02d', i);
    y8  = imread(fullfile(dataDir, 'degraded', ['degraded_' id '.png']));
    [x8, info] = restore_image(y8, P);
    imwrite(x8, fullfile(outDir, ['restored_' id '.png']));
    L(end+1) = struct('image', id, 'sigma', info.sigma, 'flagPct', info.flagPct, 'avgNnz', info.avgNnz, 'seconds', info.seconds); %#ok<SAGROW>
    fprintf('%s: sigma_hat %.1f, impulse %.2f%%, avg nnz/patch %.2f, %.0f s\n', id, info.sigma, info.flagPct, info.avgNnz, info.seconds);
end
writetable(struct2table(L), fullfile(root, 'results', 'restore_log.csv'));

if isscalar(idx)   % quick visual check: degraded | restored
    figure; imshowpair(y8, x8, 'montage');
    title('Degraded (left) | Restored v0 (right)');
end

% THIS IS WHERE THE MAGIC HAPPENS (the main runner)
% ALL THE MIGHTY COME TOGETHER HERE TO MAKE THE IMPOSSIBLE HAPPEN


% Run the pipeline on the degraded images and save results to enhanced/
% THIS SCRIPT MUST NEVER READ project_images/clean.

root = fileparts(mfilename('fullpath'));
dataDir = fullfile(root, 'project_images');
outDir = fullfile(root, 'enhanced');
resDir = fullfile(root, 'results');

% if directories no :(   ==>   then directories yes :P
if ~isfolder(outDir)
    mkdir(outDir); 
end
if ~isfolder(fullfile(root, resDir))
    mkdir(fullfile(root, resDir));
end


P = default_params();   % fetching default parameters
idx = 1:24;     % image id
L = struct('image', {}, 'sigma', {}, 'flagPct', {}, 'avgNnz', {}, 'seconds', {});

for i = idx
    id  = sprintf('kodim%02d', i);


    % ----------- THE RESTORATION STEPS -----------
    % read the image from here:
    y8  = imread(fullfile(dataDir, 'degraded', ['degraded_' id '.png']));
    % restore the image from here (function is called)
    [x8, info] = restore_image(y8, P);
    % write the image to here:
    imwrite(x8, fullfile(outDir, ['restored_' id '.png']));
    % ---------------------------------------------


    L(end+1) = struct('image', id, 'sigma', info.sigma, 'flagPct', info.flagPct, 'avgNnz', info.avgNnz, 'seconds', info.seconds); %#ok<SAGROW>
    fprintf('%s: sigma_hat %.1f, impulse %.2f%%, avg nnz/patch %.2f, %.0f s\n', id, info.sigma, info.flagPct, info.avgNnz, info.seconds);
end
writetable(struct2table(L), fullfile(root, 'results', 'restore_log.csv'));

if isscalar(idx)   % quick visual check: degraded | restored
    figure; imshowpair(y8, x8, 'montage');
    title('Degraded (left) | Restored v0 (right)');
end

% EVALUATE_ALL: scores all 24 restored images (Table 2), compares with Table 1, and saves
% EVALUATION ONLY!!!!: this script opens the clean images.




root = fileparts(mfilename('fullpath'));

dataDir = fullfile(root, 'project_images');
resDir = fullfile(root, 'results');

% Clean | Degraded | Enhanced figures are saved here: 
trDir = fullfile(resDir, 'comparison_figures');

if ~isfolder(trDir)
    mkdir(trDir); 
end


T1 = evaluate_folder(fullfile(dataDir,'degraded'), 'degraded_', fullfile(dataDir,'clean'));
T2 = evaluate_folder(fullfile(root,'enhanced'),    'restored_', fullfile(dataDir,'clean'));
writetable(T2, fullfile(resDir, 'table2_restored.csv'));
disp(T2);



% ---- Table 1 vs Table 2 averages ----
% This part compares degraded VS restored.
name   = {'PSNR','MSE','SSIM','MS-SSIM','BRISQUE','NIQE','PIQE'};
higher = [1 0 1 1 0 0 0];                 % 1 = higher is better
a1 = T1{end,2:end};  a2 = T2{end,2:end};
fprintf('\n%-8s %12s %12s   %s\n', 'metric', 'degraded', 'restored', 'change');
for k = 1:7
    better = (a2(k) > a1(k)) == logical(higher(k));
    fprintf('%-8s %12.3f %12.3f   %s\n', name{k}, a1(k), a2(k), ternary(better, 'improved', 'WORSE'));
end



% ---- 3-panel figures: Clean | Degraded | Enhanced ----
% This part makes the comparing png files.
for i = 1:24
    id = sprintf('kodim%02d', i);
    c = imread(fullfile(dataDir,'clean',[id '.png']));
    d = imread(fullfile(dataDir,'degraded',['degraded_' id '.png']));
    e = imread(fullfile(root,'enhanced',['restored_' id '.png']));
    f = figure('Visible','off','Position',[100 100 1500 330]);
    tiledlayout(1,3,'TileSpacing','compact','Padding','compact');
    nexttile; imshow(c); title('Original (clean)');
    nexttile; imshow(d); title(sprintf('Degraded (PSNR %.2f dB)', T1.PSNR(i)));
    nexttile; imshow(e); title(sprintf('Enhanced (PSNR %.2f dB)', T2.PSNR(i)));
    exportgraphics(f, fullfile(trDir, [id '.png']), 'Resolution', 150);
    close(f);
end


fprintf('\nSaved table2_restored.csv and 24 comparison_figures in %s\n', resDir);

function s = ternary(c, a, b)
    if c
        s = a; 
    else
        s = b; 
    end
end

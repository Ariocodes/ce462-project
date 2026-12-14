% Confirm MATLAB, toolbox and metric functions work
root    = fileparts(mfilename('fullpath'));
dataDir = fullfile(root, 'project_images');

needed = {'imread','imwrite','medfilt2','psnr','immse','ssim','multissim','brisque','niqe','piqe','exportgraphics','montage'};
for i = 1:numel(needed)
    fprintf('  %-15s %s\n', needed{i}, ternary(exist(needed{i}) > 0, 'found', 'MISSING')); %#ok<EXIST>
end
% checking whether the files exists (FILE CHECK)
fprintf('\nImage folders:\n');
fprintf('  clean    : %s\n', ternary(isfolder(fullfile(dataDir,'clean')), 'ok', 'NOT FOUND'));
fprintf('  degraded : %s\n', ternary(isfolder(fullfile(dataDir,'degraded')), 'ok', 'NOT FOUND'));


fprintf('\nRunning all 7 metrics on kodim01 (degraded vs clean)\n');
clean = imread(fullfile(dataDir,'clean','kodim01.png'));
deg   = imread(fullfile(dataDir,'degraded','degraded_kodim01.png'));
% printing image size, and class
fprintf('   image size: %dx%d, class: %s\n', size(deg,1), size(deg,2), class(deg));

% computing the values to see if they match (they MUST match since we haven't made any change yet)
m = compute_metrics(deg, clean); % calls the function in the other file for computing 

fprintf('   Results:     PSNR %.3f | MSE %.3f | SSIM %.3f | MS-SSIM %.3f | BRISQUE %.3f | NIQE %.3f | PIQE %.3f\n', m);
fprintf('   PDF Table 1: PSNR 16.833 | MSE 1348.446 | SSIM 0.160 | MS-SSIM 0.694 | BRISQUE 43.068 | NIQE 14.653 | PIQE 66.503\n');
fprintf('If the results and PDF values match, then our metric computer is working well.\n');

function s = ternary(c, a, b)
    if c, s = a; 
    else, s = b; 
    end
end

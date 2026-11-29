function T = evaluate_folder(imgDir, prefix, cleanDir)
% EVALUATE_FOLDER gives a score table for 24 images in the folder.
% This function opens the CLEAN images, so it is for SCORING ONLY. It must NEVER be called from the restoration code.
%
% INPUTS:
%       imgDir : folder with the images to score (e.g. the degraded or restored folder)
%       prefix : start of each file name in that folder (e.g. 'degraded_' or 'restored_')
%       cleanDir : folder with the clean (original) images
% OUTPUT:
%       T : a table with 25 rows (24 images + one Average row) and the 7 metrics as columns
%
% Example: the file 'degraded_kodim03.png' is compared with 'kodim03.png'.

names = strings(24,1); % empty list to store the 24 image names
M = zeros(24,7);       % empty 24x7 table of numbers: one row per image, one column per metric

for i = 1:24                                              % repeat for image 1 to 24
    id  = sprintf('kodim%02d', i);                        % build the name, e.g. i=3 gives 'kodim03'
    img = imread(fullfile(imgDir, [prefix id '.png']));   % load the image to be scored
    ref = imread(fullfile(cleanDir, [id '.png']));        % load the matching clean image
    M(i,:) = compute_metrics(img, ref);                   % get the 7 scores and store them in row i
    names(i) = id;                                        % remember the name for this row
end

vn = {'PSNR','MSE','SSIM','MSSSIM','BRISQUE','NIQE','PIQE'};   % column names, same order as compute_metrics

T = array2table([M; mean(M,1)], 'VariableNames', vn);  % add an Average row at the bottom, then turn the numbers into a table
T = addvars(T, [names; "Average"], 'Before', 1, 'NewVariableNames', 'Image');  % add a first column with the image names
end
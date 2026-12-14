% Reproduce Table 1 of the PDF from the DEGRADED images (for all the images).
% If the numbers match, the metric pipeline is correct. 
% Uses CLEAN images for EVALUATION ONLY.

root    = fileparts(mfilename('fullpath'));
dataDir = fullfile(root, 'project_images');

if ~isfolder(fullfile(root,'results'))
    mkdir(fullfile(root,'results')); 
end

T = evaluate_folder(fullfile(dataDir,'degraded'), 'degraded_', fullfile(dataDir,'clean'));
disp(T);
writetable(T, fullfile(root,'results','table1_reproduced.csv'));

expectedAvg = [17.384 1195.641 0.143 0.637 43.272 14.664 66.943];   % from the PDF, Average row
got  = T{end, 2:end};
name = {'PSNR','MSE','SSIM','MS-SSIM','BRISQUE','NIQE','PIQE'};
fprintf('\n%-8s %12s %12s\n', 'metric', 'results', 'PDF values');
for k = 1:7
    fprintf('%-8s %12.3f %12.3f\n', name{k}, got(k), expectedAvg(k));
end

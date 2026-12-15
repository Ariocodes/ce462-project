function m = compute_metrics(img, ref)
% USED BY evaluate_folder.m


% This function computes the 7 required  metrics for one image (To see progress. This function does the real scoring. 
% Evaluate_folder calls this function for all 24 images to build Table 1 and Table 2)

%   img, ref : uint8 grayscale images of equal size, and the reference values
%   m : [PSNR MSE SSIM MS-SSIM BRISQUE NIQE PIQE]
%   Full-reference (need ref): PSNR, MSE, SSIM, MS-SSIM.  No-reference: BRISQUE, NIQE, PIQE.

if size(img,3) > 1, img = rgb2gray(img); end
if size(ref,3) > 1, ref = rgb2gray(ref); end
m = [psnr(img, ref), immse(img, ref), ssim(img, ref), multissim(img, ref), brisque(img), niqe(img), piqe(img)];
end

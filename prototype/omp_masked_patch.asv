function [x, nnzCoef, resHist] = omp_masked_patch(D, y, valid, epsPix, Kmax)
% OMP_MASKED_PATCH  Error-bounded Orthogonal Matching Pursuit that ignores corrupted pixels.
%   D : n x K dictionary, unit-norm columns        
%   y : n x 1 noisy patch
%   valid : n x 1 logical, false = impulse pixel (do not trust y there)
%   epsPix : noise std per pixel (use C*sigma_hat)      
%   Kmax : max atoms
%   x : reconstructed FULL patch (corrupted pixels get filled in by the sparse model)
%   resHist: residual norm after 0..Kmax atoms (for the sparsity-vs-error plot)

nv     = nnz(valid);
epsTot = epsPix * sqrt(nv); % ||r|| bound grows with the number of trusted pixels
Dm  = D(valid, :);   ym = y(valid); % keep only trusted rows
nrm = max(sqrt(sum(Dm.^2, 1)), 1e-6); % masking changes atom norms -> renormalise
Dn  = Dm ./ nrm;
Kmax = min(Kmax, nv - 1);

r = ym;  S = zeros(1, 0);  coef = zeros(0, 1);
resHist = zeros(1, Kmax + 1);  resHist(1) = norm(r);
for k = 1:Kmax
    if norm(r) <= epsTot
        resHist(k:end) = norm(r); 
        break; 
    end
    c = abs(Dn' * r);   
    c(S) = 0; % correlation of every atom with the residual
    [~, j] = max(c); % 1. pick the best new atom
    S(end+1) = j;
    coef = Dn(:, S) \ ym; % 2. least-squares refit on ALL chosen atoms (the "orthogonal" part)
    r = ym - Dn(:, S) * coef; % 3. new residual
    resHist(k+1) = norm(r);
end

x = zeros(size(D, 1), 1);
if ~isempty(S)
    x = D(:, S) * (coef ./ nrm(S)'); % rebuild the whole patch with the UNmasked atoms
end

nnzCoef = numel(S);
end

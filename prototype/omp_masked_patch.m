function [bhat, nnzCoef, resHist] = omp_masked_patch(D, y, valid, epsPix, Kmax)
% OMP_MASKED_PATCH  OMP (course textbook p. 37) for one patch.
% Salt-and-pepper pixels are not used in the fit (masked OMP).
%   D       : n x m dictionary A (unit-norm columns)
%   y       : n x 1 noisy patch b
%   valid   : n x 1 logical, false = salt-and-pepper pixel (not trusted)
%   epsPix  : noise std per pixel (C * sigma_hat)
%   Kmax    : maximum number of atoms (sparsity parameter K)
%   bhat    : rebuilt full patch A*x (the masked pixels are filled in by the model)
%   nnzCoef : number of selected atoms, ||x||_0
%   resHist : ||r|| after 0..Kmax atoms (for the sparsity vs. error plot)

nv   = nnz(valid);
err  = epsPix * sqrt(nv);           % eps0 = C * sigma * sqrt(number of trusted pixels)
A    = D(valid, :);                 % only the trusted rows of A
b    = y(valid);                    % only the trusted pixels of b
Kmax = min(Kmax, nv - 1);

x = zeros(size(A,2), 1);            % x^0 = 0
r = b - A*x;                        % r^0 = b - A*x^0 = b
S = [];                             % S^0 = empty set
resHist = zeros(1, Kmax + 1);
resHist(1) = norm(r);

if norm(r) <= err                   % patch is already at the noise level
    resHist(:) = norm(r);
    Kmax = 0;
end

for k = 1:Kmax
    z   = (A'*r) ./ sum(A.^2)';             % Sweep: z_j* = a_j'r / ||a_j||^2
    eps = norm(r)^2 - (A'*r).*z;              %        eps(j)
    eps(S) = inf;                             % only j not in S^(k-1)
    [~, j0] = min(eps);                       % Update Support: j0
    S  = union(S, j0);                        % S^k = S^(k-1) U {j0}
    As = A(:,S);                              % A' = selected atoms
    x  = zeros(size(A,2), 1);
    x(S) = (As'*As) \ (As'*b);                % Update Solution: min ||Ax-b|| on S^k
    r  = b - A*x;                             % Update Residual: r^k = b - A x^k
    resHist(k+1) = norm(r);
    if norm(r) <= err                         % Stopping Rule: ||r^k|| <= eps0
        resHist(k+2:end) = norm(r);
        break;
    end
end

bhat    = D * x;                    % full patch with all rows of A
nnzCoef = numel(S);
end

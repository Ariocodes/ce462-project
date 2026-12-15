function D = make_dct_dict(p, m)
% USED BY restore_image.m


% MAKE_DCT_DICT  Overcomplete 2-D DCT dictionary, (p^2) x (m^2), unit-norm atoms.
%   p = patch side (8), 
%   m = number of 1-D frequencies (16)  ->  64 x 256, redundancy 4x.

D1 = zeros(p, m);
t = (0:p-1)';       % t = 0:7

for k = 0:m-1       % k = 0:15
    v = cos(t * k * pi / m);
    if k > 0
        v = v - mean(v); % only the first atom keeps a DC component
    end
    D1(:, k+1) = v / norm(v);
end

D = kron(D1, D1);   % separable 2-D atoms
end

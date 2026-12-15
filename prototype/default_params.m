function P = default_params()
% USED BY main_restore.m


% DEFAULT_PARAMS    All tunable settings in ONE place.

P.patch = 8;        % patch side length p (8x8 = 64-pixel patches)
P.m     = 16;       % 1-D DCT size; dictionary has m^2 = 256 atoms -> 4x redundancy for p = 8
P.step  = 4;        % patch stride. 1 = best quality / slowest, 4 = quick test
P.C     = 1.15;     % error-bound constant: stop OMP when ||r|| <= C * sigma_hat * sqrt(#valid pixels)
P.Kmax  = 10;       % hard cap on atoms per patch

end

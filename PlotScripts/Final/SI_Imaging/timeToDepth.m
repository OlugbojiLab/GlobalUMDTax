function depth = timeToDepth(t, vp, vs)
% Convert a Ps-RF lag time (s) to a conversion depth (km) with the mean
% crust and mantle velocities used throughout the analysis.
    if nargin < 2, vp = 8.1; end
    if nargin < 3, vs = 4.55; end
    depth = t ./ ((1 / vs) - (1 / vp));
end

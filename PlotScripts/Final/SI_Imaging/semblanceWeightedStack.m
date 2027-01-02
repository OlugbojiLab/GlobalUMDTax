function [stack, depth] = semblanceWeightedStack(RF, t, windowSize)
% Semblance-weighted stack of a receiver-function matrix.
%
%   RF          nStations-by-nSamples matrix, one trace per row
%   t           1-by-nSamples time axis in seconds
%   windowSize  semblance window in samples
%
%   stack       semblance-weighted mean trace (not rescaled)
%   depth       depth axis in km, from the time axis
%
% The semblance of a moving window is the ratio of the energy of the stack to
% the summed energy of its traces, squared; each trace is then weighted by
% the semblance at every sample before the mean is taken (after
% compute_semblance in CRISP-RF).
    nTraces = size(RF, 1);
    nSamples = size(RF, 2);
    semb = zeros(1, nSamples);
    for k = 1:(nSamples - windowSize + 1)
        w = RF(:, k:k + windowSize - 1);
        st = mean(w, 1);
        semb(k:k + windowSize - 1) = semb(k:k + windowSize - 1) ...
            + (sum(st .^ 2) / sum(w(:) .^ 2)) ^ 2;
    end
    semb = semb / max(semb);
    stack = mean(RF .* repmat(semb, nTraces, 1), 1);
    depth = timeToDepth(t);
end

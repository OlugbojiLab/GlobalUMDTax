function tr = NextPowerOfTwo(tr, doubleIfExact)
% NextPowerOfTwo: zero-pad a trace to the next power of two in length.
%
% tr = NextPowerOfTwo(tr)
% tr = NextPowerOfTwo(tr, doubleIfExact)
%
% tr             input trace (row or column) or gather (one trace per column)
% doubleIfExact  true: a trace that is already a power of two in length is
%                doubled; false (default): it is left as it is
%
% Padding a trace to a power of two makes the length of a frequency-domain
% operation exact and, with enough padding, keeps a circular shift from
% wrapping round the end of the trace. A row vector is padded along its
% row, a column vector and a matrix along their first dimension.
%
% Written for this repository.

if nargin < 2 || isempty(doubleIfExact)
    doubleIfExact = false;
end

if isrow(tr)
    n0 = numel(tr);
    n = 2^nextpow2(n0);
    if doubleIfExact && n == n0
        n = 2^nextpow2(n0+1);
    end
    tr = [tr, zeros(1, n-n0)];
else
    n0 = size(tr, 1);
    n = 2^nextpow2(n0);
    if doubleIfExact && n == n0
        n = 2^nextpow2(n0+1);
    end
    tr = [tr; zeros(n-n0, size(tr, 2))];
end

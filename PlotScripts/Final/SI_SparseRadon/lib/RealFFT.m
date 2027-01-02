function [spec, f] = RealFFT(s, t)
% RealFFT: half-spectrum (positive frequencies) of a real-valued signal.
%
% [spec, f] = RealFFT(s, t)
%
% s    input trace (vector) or gather (one trace per column), real
% t    time coordinate of s (vector, one sample per row of s)
% spec output spectrum, floor(n/2+1) rows by one column per trace,
%      complex, holding the frequencies 0 to Nyquist
% f    frequency coordinate of spec (Hz)
%
% A real trace of n samples needs only the floor(n/2+1) non-negative
% frequencies, which is half the size of the full transform. A trace of
% even length has a sample at Nyquist, one of odd length does not. The
% input is transformed at its own length: pad it first if a longer
% transform is wanted. A row vector is returned as a row, a column vector
% as a column. The inverse is InverseRealFFT.
%
% Written for this repository.

t = t(:);
ns = numel(t);
wasRow = isvector(s) && isrow(s);
if isvector(s)
    s = s(:);
end
if size(s, 1) ~= ns
    error('RealFFT: the trace has %d samples but the time axis has %d', size(s, 1), ns);
end
if ns < 2
    error('RealFFT: at least two samples are needed to define a sample interval');
end

F = fft(s, ns);
nf = floor(ns/2) + 1;
spec = F(1:nf, :);

dt = t(2) - t(1);
df = 1/(ns*dt);
f = df*(0:nf-1)';

if wasRow
    spec = spec.';
    f = f.';
end

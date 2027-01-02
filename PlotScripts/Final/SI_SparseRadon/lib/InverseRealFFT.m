function [r, t] = InverseRealFFT(spec, f)
% InverseRealFFT: real trace from its half-spectrum (positive frequencies).
%
% [r, t] = InverseRealFFT(spec, f)
%
% spec input spectrum of the frequencies 0 to Nyquist, as RealFFT returns
%      it (floor(n/2+1) rows, one column per trace)
% f    frequency coordinate of spec (Hz)
% r    output trace, real, of length n (2*rows-2 if spec ends at Nyquist,
%      2*rows otherwise); a row vector if spec was a row
% t    time coordinate of r, starting at zero
%
% The half-spectrum is completed to the conjugate-symmetric spectrum of a
% real signal and transformed back. A half-spectrum of m samples fits a
% trace of 2m-2 samples if its last sample is the Nyquist frequency, and of
% 2m samples if it is not: traces of length 4 and 5 both give 3
% frequencies, and only the first has a Nyquist sample. The last sample is
% taken as Nyquist when it is real to within rounding, so force it real
% before calling this if it may have been altered (as a phase shift does).
%
% Written for this repository.

f = f(:);
wasRow = isvector(spec) && isrow(spec);
if isvector(spec)
    spec = spec(:);
end
if size(spec, 1) ~= numel(f)
    error('InverseRealFFT: the spectrum has %d frequencies but f has %d', size(spec, 1), numel(f));
end
nf = size(spec, 1);
if nf < 2
    error('InverseRealFFT: at least two frequencies are needed to define a frequency step');
end

% is the last sample the Nyquist frequency?
rn = real(spec(end));
in = imag(spec(end));
small = 100*eps;
if rn == 0
    hasNyquist = abs(in) < small;
else
    hasNyquist = abs(in) < small*abs(rn);
end

if hasNyquist
    mirror = nf-1:-1:2;
else
    mirror = nf:-1:2;
end
symspec = [spec; conj(spec(mirror, :))];

r = real(ifft(symspec));
n = size(r, 1);
df = f(2) - f(1);
t = (1/(n*df))*(0:n-1)';

if wasRow
    r = r.';
    t = t.';
end

function [fltr, f] = BandpassSpectrum(dt, tmax, fmin, fmax, phase, maxAtten)
% BandpassSpectrum: the frequency spectrum of a bandpass filter.
%
% [fltr, f] = BandpassSpectrum(dt, tmax, fmin, fmax)
% [fltr, f] = BandpassSpectrum(dt, tmax, fmin, fmax, phase)
% [fltr, f] = BandpassSpectrum(dt, tmax, fmin, fmax, phase, maxAtten)
%
% dt        sample interval of the trace to be filtered (s)
% tmax      length of that trace (s)
% fmin      [f1 w1]: f1 is the 3 dB down point of the low cut and w1 the
%           1/e half-width of its Gaussian roll-off; [0 w1] for no low cut.
%           A single value is taken with w1 = 5 Hz.
% fmax      [f2 w2]: f2 is the 3 dB down point of the high cut and w2 the
%           1/e half-width of its Gaussian roll-off; [0 w2] for no high cut.
%           A single value is taken with w2 = 10 % of the Nyquist frequency.
% phase     constant phase rotation in degrees (default 0, zero phase)
% maxAtten  attenuation in dB outside the pass band (default 80)
% fltr      complex filter spectrum, one value per frequency (column)
% f         frequency coordinate of fltr (Hz, column)
%
% The trace to be filtered is taken to be padded to a power of two in
% length, as NextPowerOfTwo does, so its spectrum has half that many
% frequencies plus one. Each side of the pass band is a Gaussian centred on
% the frequency at which the filter reaches 3 dB, offset by its own width so
% that the stated point is where the 3 dB is actually reached. Outside the
% pass band the filter falls to maxAtten dB below unity, and the low cut
% also forces the zero frequency (the mean of the trace) to zero.
%
% A minimum-phase design is not included: no caller needs it, and it would
% need the Hilbert transform of the log spectrum.
%
% Written for this repository.

if nargin < 6 || isempty(maxAtten)
    maxAtten = 80;
end
if nargin < 5 || isempty(phase)
    phase = 0;
end
if isempty(fmin)
    fmin = [0 0];
end
if isempty(fmax)
    fmax = [0 0];
end
if phase == 1
    error('BandpassSpectrum: a minimum-phase design is not implemented; pass 0 or a rotation in degrees');
end

% frequency coordinate of the padded trace
nt = 2^nextpow2(tmax/dt + 1);
t = (0:nt-1)*dt;
fnyq = 1/(2*dt);
nf = floor(nt/2) + 1;
df = fnyq/(nf-1);
f = (0:nf-1)'*df;

% defaults for the widths
if numel(fmax) == 1
    fmax(2) = 0.1/(2*(t(2)-t(1)));
end
if numel(fmin) == 1
    fmin(2) = 5;
end

floorDb = 10^(-maxAtten/20);
dbdown = 3;                                % the roll-off reaches 3 dB at fmin(1), fmax(1)
offset = sqrt(log(10)*dbdown/20);          % centre a Gaussian of width w this far out

% low cut
if fmin(1) > 0
    fLo = fmin(1) + offset*fmin(2);
    lowCut = floorDb + GaussianSpectrum(f, fLo, fmin(2));
    lowCut(1) = 0;
else
    fLo = 0;
    lowCut = 1;
end

% high cut
if fmax(1) > 0
    fHi = fmax(1) - offset*fmax(2);
    highCut = floorDb + GaussianSpectrum(f, fHi, fmax(2));
else
    fHi = 0;
    highCut = 1;
end

% join the two cuts at their 3 dB points
fltr = ones(nf, 1);
nLo = min(floor(fLo/df), nf-1);
nHi = min(ceil(fHi/df), nf);
if fLo == 0 && fHi == 0
    fltr = ones(nf, 1);                                    % neither side cut
elseif nLo == 0
    fltr = [fltr(1:nHi); highCut(nHi+1:nf)];
elseif nHi == 0
    fltr = [lowCut(1:nLo+1); fltr(nLo+2:nf)];
else
    fltr = [lowCut(1:nLo+1); fltr(nLo+2:nf)] .* [fltr(1:nHi); highCut(nHi+1:nf)];
    fltr = fltr/max(abs(fltr));
end

fltr = fltr*exp(1i*pi*phase/180);

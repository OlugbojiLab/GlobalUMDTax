function [trout, tout] = StaticShift(trin, t, dt)
% StaticShift: shift a trace in time by a fixed amount.
%
% [trout, tout] = StaticShift(trin, t, dt)
%
% trin   input trace (row or column vector)
% t      its time coordinate (s)
% dt     shift (s): a sample at time t on input is at t+dt on output
% trout  shifted trace, same length and orientation as trin
% tout   time coordinate of trout, the same as t
%
% The shift is a linear phase ramp in the frequency domain, so it moves the
% trace by any fraction of a sample interval. The trace is zero-padded to a
% power of two first, so the shift does not wrap round from one end to the
% other, and frequencies above 0.9 of Nyquist are attenuated by 40 dB,
% where the ramp is no longer reliable. Samples shifted off either end are
% lost and the time axis is unchanged.
%
% Written for this repository.

if ~isvector(trin)
    error('StaticShift: one trace at a time (a row or a column vector)');
end
wasRow = isrow(trin);
trin = trin(:);
t = t(:);
if numel(t) ~= numel(trin)
    error('StaticShift: the trace has %d samples but the time axis has %d', numel(trin), numel(t));
end
nt = numel(trin);
dts = t(2) - t(1);
nshift = abs(ceil(dt/dts));

% pad far enough that the shift stays inside the padded trace
tr = trin;
while numel(tr) <= nt + nshift
    tr = NextPowerOfTwo(tr, true);
end
tp = t(1) + (0:numel(tr)-1)'*dts;

[Tr, f] = RealFFT(tr, tp);
ramp = exp(-1i*2*pi*dt*f) .* BandpassSpectrum(dts, max(tp)-t(1), [0 0], [0.9*max(f) 0.1*max(f)], 0, 40);
To = Tr .* ramp;
To(end) = real(To(end));                    % the Nyquist sample of a real trace is real
trout = InverseRealFFT(To, f);
trout = trout(1:nt);
tout = t;

if wasRow
    trout = trout.';
    tout = tout.';
end

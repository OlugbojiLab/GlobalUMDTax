function g = GaussianSpectrum(f, f0, width)
% GaussianSpectrum: a Gaussian curve sampled in frequency.
%
% g = GaussianSpectrum(f, f0, width)
%
% f      frequency vector or array (Hz)
% f0     frequency at the centre of the curve (Hz)
% width  half-width of the curve at 1/e of its height (Hz)
% g      exp(-((f-f0)/width).^2), the same size as f
%
% Unit height at f0, falling off by a factor e at f0 +/- width. Used as the
% shape of the roll-off on each side of a bandpass filter.
%
% Written for this repository.

g = exp(-((f-f0)/width).^2);

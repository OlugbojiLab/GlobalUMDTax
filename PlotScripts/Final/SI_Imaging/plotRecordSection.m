function plotRecordSection(ax, RF, depth, colours, removeMean, edgeWidth, scale, edgeColour)
% Draw a record section: one receiver-function trace per station, station
% index horizontal, depth vertical (increasing downwards).
%
%   ax      target axes
%   RF      nStations-by-nSamples matrix, one trace per row
%   depth   1-by-nSamples depth axis in km
%   colours two RGB rows: fill colour for positive and for negative amplitude
%   removeMean  true to subtract each trace's mean before scaling (default true)
%   edgeWidth   trace outline width in points, 0 for no outline (default 0.3)
%   scale       trace amplitude as a fraction of the station spacing (default 1)
%   edgeColour  outline colour, default black
%
% Each trace is mean-removed and normalised to its largest amplitude, then
% filled from its baseline with a thin outline.
    if nargin < 5, removeMean = true; end
    if nargin < 6, edgeWidth = 0.3; end
    if nargin < 7, scale = 1; end
    if nargin < 8, edgeColour = [0, 0, 0]; end
    hold(ax, 'on');
    n = size(RF, 1);
    for ii = 1:n
        tr = RF(ii, :);
        if removeMean
            tr = tr - mean(tr, 'omitnan');
        end
        amp = max(abs(tr), [], 'omitnan');
        if amp == 0 || isnan(amp)
            continue
        end
        tr = scale * tr / amp;
        x = ii + tr;
        pos = tr > 0;
        neg = tr < 0;
        if edgeWidth > 0
            edge = {'EdgeColor', edgeColour, 'LineWidth', edgeWidth};
        else
            edge = {'EdgeColor', 'none'};
        end
        if any(pos)
            fill(ax, [x(pos), repmat(ii, 1, nnz(pos))], ...
                 [depth(pos), fliplr(depth(pos))], colours(1, :), edge{:});
        end
        if any(neg)
            fill(ax, [x(neg), repmat(ii, 1, nnz(neg))], ...
                 [depth(neg), fliplr(depth(neg))], colours(2, :), edge{:});
        end
    end
    xlim(ax, [0.5, n + 0.5]);
    ylim(ax, [min(depth), max(depth)]);
    set(ax, 'YDir', 'reverse');
    box(ax, 'on');
end

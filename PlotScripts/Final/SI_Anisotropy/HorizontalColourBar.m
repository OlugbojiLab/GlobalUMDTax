function HorizontalColourBar(fig, position, cmap, cmapRange, barRange, ticks, tickLabels, labelText, fontSize)
% HorizontalColourBar draws a horizontal colour bar in its own axes, with the ticks under the bar and a
% label under the ticks. Used for the two colour keys of Supplementary Fig. 27 and the one of Fig. 29.
%
%   fig         figure handle
%   position    [x y w h] in normalized figure units
%   cmap        colour map the bar shows
%   cmapRange   value that cmap(1, :) and cmap(end, :) stand for, e.g. [-20 20]
%   barRange    values at the two ends of the bar, e.g. [1 4]
%   ticks       tick positions, tickLabels their labels (cell array of char)
%   labelText   label under the bar; TeX is interpreted
%   fontSize    font size of the ticks

ax = axes(fig, 'Position', position);
n = 256;
rgb = interp1(linspace(cmapRange(1), cmapRange(2), size(cmap, 1)), cmap, linspace(barRange(1), barRange(2), n));
image(ax, 'XData', barRange, 'YData', [0 1], 'CData', reshape(rgb, [1 n 3]));
set(ax, 'YTick', [], 'XTick', ticks, 'XTickLabel', tickLabels, 'FontSize', fontSize, 'TickDir', 'out', ...
        'Box', 'on', 'LineWidth', 1, 'XAxisLocation', 'bottom', 'XLim', barRange, 'YLim', [0 1]);
if ~isempty(labelText)
    text(ax, 0.5, -1.9, labelText, 'Units', 'normalized', 'HorizontalAlignment', 'center', ...
         'VerticalAlignment', 'top', 'FontSize', fontSize + 5, 'FontWeight', 'bold');
end

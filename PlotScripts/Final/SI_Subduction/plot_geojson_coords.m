function plot_geojson_coords(coords)
    if iscell(coords)
        for i = 1:length(coords)
            plot_geojson_coords(coords{i});
        end
    elseif isnumeric(coords)
        if ismatrix(coords) && size(coords, 2) == 2
            m_plot(coords(:,1), coords(:,2), '-', 'color', [0.8 0.8 0.8], 'linewidth', 1);
        elseif ndims(coords) == 3
            for i = 1:size(coords, 1)
                squeeze_coords = squeeze(coords(i,:,:));
                if size(squeeze_coords, 2) == 2
                    m_plot(squeeze_coords(:,1), squeeze_coords(:,2), '-', 'color', [0.8 0.8 0.8], 'linewidth', 1);
                end
            end
        end
    end
end

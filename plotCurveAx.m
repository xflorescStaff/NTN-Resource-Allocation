function ax = plotCurveAx(xData, yCell, plotName, textOpts, curveOpts, textData, wind_info, opts, ax)
    % wind_info.is      (0, no mini window, 1, mini window)
    % wind_info.xlim    (vec for xlim of miniwindow)
    % wind_info.ylim    (vec for ylim of miniwindow)
    % wind_info.xpos    (x position of miniwindow)
    % wind_info.ypos    (y position of miniwindow)
    % wind_info.xwid    (x width of miniwindow)
    % wind_info.ywid    (y width of miniwindow)

    Nc = size(yCell,2);
    % Nc = size(plotName,2);

    zmin = +inf;
    zmax = -inf;

    for i=1:Nc
        plot(ax, xData, yCell{i}, plotName{i}{:});
        hold on

        zmin = min( zmin, min(yCell{i}) );
        zmax = max( zmax, max(yCell{i}) );
    end
    
    xlabel(textData.xlabel, textOpts{:});
    ylabel(textData.ylabel, textOpts{:});
    xlim([min(xData), max(xData)]);
    ylim([0.99*zmin-1e-9, 1.01*zmax+1e-9]);
    
    if strcmp(textData.ylabel,'Proportion of Tasks Offloaded') &&strcmp(textData.ylabel,'Proportion of Feasible Tasks')
        ylim([0,1]);
    end

    if isfield(opts, 'title')
        title(opts.title);
    else
        legend('show')
        legend('Location','Best')
        legend('Interpreter',curveOpts.inteT, 'FontSize', curveOpts.fontS)
    end

    if opts.dB == 1
        set(gca, 'XScale', 'log');
        set(gca, 'YScale', 'log');
    end
    if opts.dB == 2
        set(gca, 'XScale', 'log');
    end
    grid on;

    if wind_info.is == 1
        axes_small = axes('Position', wind_info.inset_pos);
        for i=1:Nc
            plot(axes_small, xData, yCell{i}, plotName{i}{:});
            hold on
        end

        if opts.dB == 1
            set(gca, 'XScale', 'log');
            set(gca, 'YScale', 'log');
        end
        if opts.dB == 2
            set(gca, 'XScale', 'log');
        end

        
        xlim(wind_info.x_zoom_range);
        ylim(wind_info.y_zoom_range);
        grid on;
    end
     
    
end
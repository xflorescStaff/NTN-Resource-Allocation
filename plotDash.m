function state = plotDash(lab, fil)
    
    state = 0;
    [textOpts, curveOpts] = resSetOpts();

    filename = ['./results/', lab, '/', lab,fil '_res.mat'];
    if exist(filename, 'file') ~= 2
        fprintf('File %s does not exist!\n', filename);
        data = -1;
        error('File %s does not exist!\n', filename);
    end
    data = load(filename);
    [strTitle, curvTy] = res_getTitle(lab, fil, data);
    
    
    figure;
    t = tiledlayout('flow');
    if      curvTy =='n'
        curveOpts.labsi = { '02', '0', '0',  '0', '02'   };
        curveOpts.cml   = { 'cml', 'cml', 'cml', 'cml', 'cml'};
        vartv = 1;
    elseif  curvTy =='d'
        curveOpts.labsi = { '1', '1', '1',  '1', '1', '12' };
        curveOpts.cml   = { 'cml', 'cml', 'cml', 'cml', 'cml', 'cml'};
        vartv = 5;
    end
    
    
    ax = nexttile(t);
    
    wind_info       = struct();
    wind_info.is    = 0;
    wind_info.x_zoom_range = [1.4e7  2.3e7];
    wind_info.y_zoom_range = [3500 7500];  
    wind_info.inset_pos    = [0.55, 0.25, 0.25, 0.18];
    
    varType         = struct();
    varType.type    = 1;
    varType.var     = vartv;
    [data, ax] = plotCase(lab, fil, curveOpts, textOpts, wind_info, varType,  ax);
    % pause()
    
    
    
    
    ax1 = nexttile(t);
    wind_info       = struct();
    wind_info.is    = 0;
    wind_info.x_zoom_range = [1.4e7  2.3e7];
    wind_info.y_zoom_range = [3500 7500];  
    wind_info.inset_pos    = [0.55, 0.25, 0.25, 0.18];
    
    varType         = struct();
    varType.type    = 2;
    varType.var     = vartv;
    [data, ax1] = plotCase(lab, fil, curveOpts, textOpts, wind_info, varType,  ax1);
    
    
    
    
    
    ax2 = nexttile(t);
    curveOpts_o = curveOpts;
    curveOpts_o.labsi = { 'o', 'h', 's',  'u' };
    curveOpts_o.cml   = { 'c', 'c', 'c', 'c'};
    wind_info       = struct();
    wind_info.is    = 0;
    wind_info.x_zoom_range = [1.4e7  2.3e7];
    wind_info.y_zoom_range = [3500 7500];  
    wind_info.inset_pos    = [0.55, 0.25, 0.25, 0.18];
    
    varType         = struct();
    varType.type    = 0;
    varType.var     = vartv;
    [data, ax1] = plotCase(lab, fil, curveOpts_o, textOpts, wind_info, varType,  ax2);
    
    
    
    
    
    
    ax3 = nexttile(t);
    wind_info       = struct();
    wind_info.is    = 0;
    wind_info.x_zoom_range = [1.4e7  2.3e7];
    wind_info.y_zoom_range = [3500 7500];  
    wind_info.inset_pos    = [0.55, 0.25, 0.25, 0.18];
    
    varType         = struct();
    varType.type    = 5;
    varType.var     = vartv;
    [data, ax1] = plotCase(lab, fil, curveOpts, textOpts, wind_info, varType,  ax3);
    
    
    
    % Title
    
    set(gcf, 'Position', [0 0 1280 720])
    tl = gcf().Children; 
    title(tl, strTitle);
    
    
    
    dashName = 'new_dash';
    saveas(gcf,        ['./results/new_dash/',dashName ,'_', lab,fil, '_all.png'])
    exportgraphics(gcf,['./results/new_dash/',dashName ,'_', lab,fil, '_all.pdf'],'ContentType','vector')
    
    
    
    % Offloading for all cases
    figure
    to = tiledlayout('flow');
    for n_ = 1:data.N_
        ax = nexttile(to);
        if      curvTy =='n'
            curveOpts.cml   = { 'c', 'c', 'c', 'c', 'c'};
            vartv = 1;
        elseif  curvTy =='d'
            curveOpts.cml   = { 'c', 'c', 'c', 'c', 'c', 'c'};
            vartv = 5;
        end
        
        
        % curveOpts_o.labsi = { 'o', 'u', 'h',  's' };
        % curveOpts_o.cml   = { 'c', 'c', 'c', 'c'};
        
        wind_info       = struct();
        wind_info.is    = 0;
        wind_info.x_zoom_range = [1.4e7  2.3e7];
        wind_info.y_zoom_range = [3500 7500];  
        wind_info.inset_pos    = [0.55, 0.25, 0.25, 0.18];
        
        varType         = struct();
        varType.type    = 0;
        varType.var     = n_;
        curveOpts_n = curveOpts;
        curveOpts_n.title = 1;
        [data, ax] = plotCase(lab, fil, curveOpts_n, textOpts, wind_info, varType,  ax);
    end
    
    set(gcf, 'Position', [0 0 1280 720])
    tl = gcf().Children; 
    title(tl, strTitle);
    
    dashName = 'new2_dash';
    saveas(gcf,        ['./results/new_dash/',dashName ,'_', lab,fil, '_off.png'])
    exportgraphics(gcf,['./results/new_dash/',dashName ,'_', lab,fil, '_off.pdf'],'ContentType','vector')
    
    state = 1;
end
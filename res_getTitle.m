function [strTitle, curvTy] = res_getTitle(lab, fil, data)

    strTitle = '';
    delim = '';
    curvTy = '';
    if contains(lab, 'C-task')
        titleAdd = 'Task Density';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
    end
    if contains(lab, 'S-task')
        titleAdd = 'Task Size';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
    end
    if contains(lab, 'ti-task')
        titleAdd = 'Task Max Delay';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
    end
    if contains(lab, 'F-iot')
        titleAdd = 'IoT Comp. Resources';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
    end
    if contains(lab, 'F-UAV')
        titleAdd = 'UAV Comp. Resources';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
    end
    if contains(lab, 'R-rat')
        titleAdd = 'CDF Data';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
    end
    if contains(lab, 'd-max')
        titleAdd = 'Max Ground Distance';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
    end
    
    if contains(fil, 'nodes')
        titleAdd = 'By Nodes';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
        curvTy = 'n';
    end
    if contains(fil, 'dists')
        titleAdd = 'By Distribution';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
        curvTy = 'd';
    end
    if contains(fil, '_fair')
        titleAdd = '(Fair Alloc)';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
    end
    if contains(fil, 'nonfair')
        titleAdd = '(Unfair Alloc)';
        strTitle = [strTitle, delim, titleAdd];
        delim = ' - ';
    end
    strTitle = [strTitle, delim,'[ ept = ', num2str(data.def_pars{4}), ' ]'];
end
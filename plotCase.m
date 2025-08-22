function [data, ax] = plotCase(lab, fil, curveOpts, textOpts, wind_info, varType,  ax)
    % curveOpts.labsi is a vector that indicates if in the label of the curve we
    % include the node or distribution information
    % opts is options for curves

    filename = ['./results/', lab, '/', lab,fil '_res.mat'];
    if exist(filename, 'file') ~= 2
        fprintf('File %s does not exist!\n', filename);
        data = -1;
        return;
    end
    data = load(filename);

    str_cases   = data.str_cases;
    str_modes   = data.str_modes;
    str_adapt   = data.str_adapt;
    opal        = data.opal;
    strc        = data.strc;
    strm        = data.strm;
    mods        = data.mods;

    N_          = data.N_;
    
    Nc          = size(curveOpts.cml,2);            % Number of curves
    % Nc = N_;

    vcols       = curveOpts.vcols;
    vmars       = curveOpts.vmars;
    vlins       = curveOpts.vlins;
    
    opts = struct();
    
    
    % Curve options -------------------------------------------------------
    plotName = cell(Nc,1);
    dispNames = cell(Nc,1);
    for i=1:Nc
        plotName{i} = {};  % initialize as empty cell array
        
        % DisplayName option
        dispName = '';
        delim = '';
        if  contains(curveOpts.labsi{i},'0')
            dispName = [dispName, delim, str_cases{strc(opal(i))}];
            delim = ' - ';
        end
        if  contains(curveOpts.labsi{i},'1')
            dispName = [dispName, delim, str_modes{strm( opal(i) )}];
            delim = ' - ';
        end
        if  contains(curveOpts.labsi{i},'2')
            dispName = [dispName, delim, str_adapt{mods(opal(i)) + 1}];
            delim = ' - ';
        end
        if  contains(curveOpts.labsi{i},'o')
            dispName = [dispName, delim, 'Total Offloads'];
            delim = ' - ';
        end
        if  contains(curveOpts.labsi{i},'u')
            dispName = [dispName, delim, 'To UAV'];
            delim = ' - ';
        end
        if  contains(curveOpts.labsi{i},'h')
            dispName = [dispName, delim, 'To HAPS'];
            delim = ' - ';
        end
        if  contains(curveOpts.labsi{i},'s')
            dispName = [dispName, delim, 'To LEO'];
            delim = ' - ';
        end
        if ~isempty(curveOpts.labsi{i})
            plotName{i} = [plotName{i}, {'DisplayName'}, {dispName}];
        end
        dispNames{i} = dispName;

        % Line and marker options

        if  contains(curveOpts.cml{i}, 'c')
            plotName{i} = [plotName{i}, {'Color'},       vcols(i)];
        end
        if  contains(curveOpts.cml{i}, 'm')
            plotName{i} = [plotName{i}, {'Marker'},      vmars(i)];
        end
        if  contains(curveOpts.cml{i}, 'l')
            plotName{i} = [plotName{i}, {'LineStyle'},   vlins(i)];
        end

            plotName{i} = [plotName{i}, {'LineWidth'},      curveOpts.lineW];
            plotName{i} = [plotName{i}, {'MarkerSize'},     curveOpts.markS];
            % plotName{i} = [plotName{i}, {'Interpreter'},    curveOpts.inteT];
            % plotName{i} = [plotName{i}, {'FontSize'},       curveOpts.fontS];
    end

    if isfield(data,'yVar_dB')
        opts.dB = 1;
    else
        opts.dB = 0;
    end
    if isfield(curveOpts, 'title')
        opts.title = dispName;
    end
    
    % Plotting data
    xData = data.yVar;
    yCell = cell(1,Nc);
    textData = struct();
    for i=1:Nc
        switch varType.type
            case 0      % Offloading node
                I = data.def_pars{2};
                k = varType.var;
                yCell = cell(1,4);
                yCell{1}        = data.off_tot_v{k}(:,1)/(I);
                yCell{2}        = data.off_tot_v{k}(:,2)/(I);
                yCell{3}        = data.off_tot_v{k}(:,3)/(I);
                yCell{4}        = data.off_tot_v{k}(:,4)/(I);
                textData.ylabel = 'Proportion of Tasks Offloaded';
                textData.xlabel = [data.lege_disp, ' [', data.unit_disp,']'];
                if isfield(data,'yVar_dB')
                    opts.dB = 2;
                else
                    opts.dB = 0;
                end
                if isfield(curveOpts, 'title')
                    opts.title = dispNames{k};
                end
                break;
            case 1      % Delay
                yCell{i}        = data.del_tot_v{i};
                textData.ylabel = 'Total Delay [s]';
                textData.xlabel = [data.lege_disp, ' [', data.unit_disp,']'];
            case 2      % Energy
                yCell{i}        = data.ene_tot_v{i};
                textData.ylabel = 'Total Energy [J]';
                textData.xlabel = [data.lege_disp, ' [', data.unit_disp,']'];
            case 3      % Residual delay
                yvar1 = squeeze(data.del_all_v{i}(:,:,end,:));
                yvar2 = squeeze(data.tic_all_v{i}(:,3,:,:));
                
                dtrel = ( yvar2(:,:,:)  - yvar1(:,:,:) )./yvar2(:,:,:);
                
                x_cdf = 0:0.001:1;
                y_cdf = zeros(size(x_cdf,2),1);
                for ix = 1:size(x_cdf,2)
                    y_cdf(ix) = sum( dtrel(:) <= x_cdf(ix) );
                end
                y_cdf = y_cdf/size(dtrel(:),1);

                xData       = x_cdf;
                yCell{i}    = y_cdf;
                textData.ylabel = 'Probability';
                textData.xlabel = 'Relative Delay Residual ($ \frac{\tau^{\mathrm{max}} - \tau}{\tau^{\mathrm{max}}} $)';
            case 4      % Convergence
                k = varType.var;
                yCell{i} = sum(data.phi_all_v{k}(:,:,i),1);
                yCell{i} = squeeze(sum(data.phi_all_v{k},1));
                textData.ylabel = 'Convergence';
                textData.xlabel = 'Step';
            case 5      % Unfeasible tasks
                nVar = size(xData,2);
                I = data.def_pars{2};
                zVar = zeros(nVar,1);
                for iVar=1:nVar
                    if      data.strc(data.opal(i)) == 1
                        m = 1;
                    elseif  ismember( data.strc(data.opal(i)) , [4,5,6,9] )
                        m = 1;
                    elseif  ismember( data.strc(data.opal(i)) , [2,7] )
                        m = 2;
                    elseif  ismember( data.strc(data.opal(i)) , [3,8] )
                        m = 3;
                    end
                    
                    if      data.mods(data.opal(i)) == 1        % If it is non-adaptive it supersedes the node case (also assumed all nodes)
                        m = 4;
                    end
            
                    ji = data.strm(data.opal(i));        % Map the optimization type
            
                    ta = data.del_op_all{iVar}.t_op_v{m}(ji);
                    del_t = squeeze( data.del_all_v{i}(:,:,end,iVar) ) - ( squeeze( data.tic_all_v{i}(:,3,:,iVar)) + ta );
                    unf_t = (del_t <= squeeze( data.tic_all_v{i}(:,3,:,iVar))*(1e-3) );
                    zVar(iVar) = squeeze( sum(unf_t, [1,2]) )/(I);
                end
                
                % semilogx(yVar, zVar*100, plotOpts_1{:}, plotDNam{k}{:})
                yCell{i}    = zVar;
                textData.ylabel = 'Proportion of Feasible Tasks';
                textData.xlabel = [data.lege_disp, ' [', data.unit_disp,']'];
        end

    end

    
    

    ax = plotCurveAx(xData, yCell, plotName, textOpts, curveOpts, textData, wind_info, opts, ax);

    
end
% % % % %% Test
% % % % clc, clear, close all
% % % % 
% % % % lab = 'new_res_C-task';
% % % % lab = 'new_res_S-task';
% % % % 
% % % % fil = '_nodes_et_fair_vfx00' ;
% % % % fil = '_nodes_et_nonfair_vfx00'; 
% % % % fil = '_dists_et_vfx00'; 
% % % % 
% % % % 
% % % % 
% % % % 
% % % % [textOpts, curveOpts] = resSetOpts();
% % % % curveOpts.labsi = { '012', '012', '012',  '012', '012'   };
% % % % % curveOpts.labsi = { 'o', 'u', 'h',  's', '012'   };
% % % % curveOpts.cml   = { 'l', 'm', 'cm', 'cl', 'cml'};
% % % % 
% % % % wind_info       = struct();
% % % % wind_info.is    = 1;
% % % % wind_info.x_zoom_range = [1e2  1e4];
% % % % wind_info.y_zoom_range = [1e-2 1e1];  
% % % % wind_info.inset_pos    = [0.25, 0.65, 0.25, 0.18];
% % % % 
% % % % varType         = struct();
% % % % varType.type    = 1;
% % % % varType.var     = 1;
% % % % 
% % % % 
% % % % axM = tiledlayout('flow');
% % % % 
% % % % ax = nexttile;
% % % % 
% % % % [data, ax] = plotCase(lab, fil, curveOpts, textOpts, wind_info, varType,  ax);
% % % % 
% % % % % [data, ax] = plotCase(lab, fil, curveOpts, textOpts, ax)
% % % % 
% % % % % plotOpts = {'LineWidth', lineW, 'MarkerSize', 3};
% % % % 
% % % % 
% % % % 
% % % % %%
% % % % clc, clear, close all
% % % % 
% % % % lab = 'new_res_C-task';
% % % % % lab = 'new_res_S-task';
% % % % % lab = 'new_res_ti-task';
% % % % 
% % % % 
% % % % fil = '_nodes_et_fair_vfx00' ;
% % % % fil = '_nodes_et_nonfair_vfx00'; 
% % % % fil = '_dists_et_vfx00'; 
% % % % 
% % % % 
% % % % 
% % % % 
% % % % [textOpts, curveOpts] = resSetOpts();
% % % % 
% % % % filename = ['./results/', lab, '/', lab,fil '_res.mat'];
% % % % if exist(filename, 'file') ~= 2
% % % %     fprintf('File %s does not exist!\n', filename);
% % % %     data = -1;
% % % %     error('File %s does not exist!\n', filename);
% % % % end
% % % % data = load(filename);
% % % % [strTitle, curvTy] = res_getTitle(lab, fil, data);
% % % % 
% % % % 
% % % % 
% % % % t = tiledlayout('flow');
% % % % if      curvTy =='n'
% % % %     curveOpts.labsi = { '02', '0', '0',  '0', '02'   };
% % % %     curveOpts.cml   = { 'cml', 'cml', 'cml', 'cml', 'cml'};
% % % %     vartv = 1;
% % % % elseif  curvTy =='d'
% % % %     curveOpts.labsi = { '1', '1', '1',  '1', '1', '12' };
% % % %     curveOpts.cml   = { 'cml', 'cml', 'cml', 'cml', 'cml', 'cml'};
% % % %     vartv = 5;
% % % % end
% % % % 
% % % % 
% % % % ax = nexttile(t);
% % % % 
% % % % wind_info       = struct();
% % % % wind_info.is    = 0;
% % % % wind_info.x_zoom_range = [1.4e7  2.3e7];
% % % % wind_info.y_zoom_range = [3500 7500];  
% % % % wind_info.inset_pos    = [0.55, 0.25, 0.25, 0.18];
% % % % 
% % % % varType         = struct();
% % % % varType.type    = 1;
% % % % varType.var     = vartv;
% % % % [data, ax] = plotCase(lab, fil, curveOpts, textOpts, wind_info, varType,  ax);
% % % % % pause()
% % % % 
% % % % 
% % % % 
% % % % 
% % % % ax1 = nexttile(t);
% % % % wind_info       = struct();
% % % % wind_info.is    = 0;
% % % % wind_info.x_zoom_range = [1.4e7  2.3e7];
% % % % wind_info.y_zoom_range = [3500 7500];  
% % % % wind_info.inset_pos    = [0.55, 0.25, 0.25, 0.18];
% % % % 
% % % % varType         = struct();
% % % % varType.type    = 2;
% % % % varType.var     = vartv;
% % % % [data, ax1] = plotCase(lab, fil, curveOpts, textOpts, wind_info, varType,  ax1);
% % % % 
% % % % 
% % % % 
% % % % 
% % % % 
% % % % ax2 = nexttile(t);
% % % % curveOpts_o = curveOpts;
% % % % curveOpts_o.labsi = { 'o', 'h', 's',  'u' };
% % % % curveOpts_o.cml   = { 'c', 'c', 'c', 'c'};
% % % % wind_info       = struct();
% % % % wind_info.is    = 0;
% % % % wind_info.x_zoom_range = [1.4e7  2.3e7];
% % % % wind_info.y_zoom_range = [3500 7500];  
% % % % wind_info.inset_pos    = [0.55, 0.25, 0.25, 0.18];
% % % % 
% % % % varType         = struct();
% % % % varType.type    = 0;
% % % % varType.var     = vartv;
% % % % [data, ax1] = plotCase(lab, fil, curveOpts_o, textOpts, wind_info, varType,  ax2);
% % % % 
% % % % 
% % % % 
% % % % 
% % % % 
% % % % 
% % % % ax3 = nexttile(t);
% % % % wind_info       = struct();
% % % % wind_info.is    = 0;
% % % % wind_info.x_zoom_range = [1.4e7  2.3e7];
% % % % wind_info.y_zoom_range = [3500 7500];  
% % % % wind_info.inset_pos    = [0.55, 0.25, 0.25, 0.18];
% % % % 
% % % % varType         = struct();
% % % % varType.type    = 5;
% % % % varType.var     = vartv;
% % % % [data, ax1] = plotCase(lab, fil, curveOpts, textOpts, wind_info, varType,  ax3);
% % % % 
% % % % 
% % % % 
% % % % % Title
% % % % 
% % % % set(gcf, 'Position', [0 0 1280 720])
% % % % tl = gcf().Children; 
% % % % title(tl, strTitle);
% % % % 
% % % % 
% % % % 
% % % % dashName = 'new_dash';
% % % % saveas(gcf,        ['./results/new_dash/',dashName ,'_', lab,fil, '_all.png'])
% % % % exportgraphics(gcf,['./results/new_dash/',dashName ,'_', lab,fil, '_all.pdf'],'ContentType','vector')
% % % % 
% % % % 
% % % % 
% % % % % Offloading for all cases
% % % % figure
% % % % to = tiledlayout('flow');
% % % % for n_ = 1:data.N_
% % % %     ax = nexttile(to);
% % % %     curveOpts.cml   = { 'c', 'c', 'c', 'c', 'c', 'c'};
% % % % 
% % % %     % curveOpts_o.labsi = { 'o', 'u', 'h',  's' };
% % % %     % curveOpts_o.cml   = { 'c', 'c', 'c', 'c'};
% % % % 
% % % %     wind_info       = struct();
% % % %     wind_info.is    = 0;
% % % %     wind_info.x_zoom_range = [1.4e7  2.3e7];
% % % %     wind_info.y_zoom_range = [3500 7500];  
% % % %     wind_info.inset_pos    = [0.55, 0.25, 0.25, 0.18];
% % % % 
% % % %     varType         = struct();
% % % %     varType.type    = 0;
% % % %     varType.var     = n_;
% % % %     curveOpts_n = curveOpts;
% % % %     curveOpts_n.title = 1;
% % % %     [data, ax] = plotCase(lab, fil, curveOpts_n, textOpts, wind_info, varType,  ax);
% % % % end
% % % % 
% % % % set(gcf, 'Position', [0 0 1280 720])
% % % % tl = gcf().Children; 
% % % % title(tl, strTitle);
% % % % 
% % % % dashName = 'new_dash';
% % % % saveas(gcf,        ['./results/new_dash/',dashName ,'_', lab,fil, '_off.png'])
% % % % exportgraphics(gcf,['./results/new_dash/',dashName ,'_', lab,fil, '_off.pdf'],'ContentType','vector')


%% Dashboard get
clc, clear, close all
dbstop if error

% %%
lab_v  = {  'new_res_C-task', 'new_res_C-task', 'new_res_C-task',...
            'new_res_S-task', 'new_res_S-task', 'new_res_S-task',...
            'new_res_ti-task','new_res_ti-task','new_res_ti-task',...
            'new_res_F-iot','new_res_F-iot','new_res_F-iot',...
            'new_res_F-UAV','new_res_F-UAV','new_res_F-UAV',...
            'new_res_R-rat', ...
            'new_res_d-max','new_res_d-max','new_res_d-max'
           };

fil_1   = { '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00',...
            '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00',...
            '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00',...
            '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00',...
            '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00',...
            '_nodes_ea_fair_vfx00',...
            '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00'
            };

fil_2   = { '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00',...
            '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00',...
            '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00',...
            '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00',...
            '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00',...
            '_nodes_ea_nonfair_vfx00',...
            '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00'
            };

fil_3   = { '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00',...
            '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00',...
            '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00',...
            '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00',...
            '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00',...
            '_dists_ea_vfx00',...
            '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00'
            };

lab_v = [lab_v, lab_v, lab_v];
fil_v = [fil_1, fil_2, fil_3];







lab_v  = {  'new_res_F-iot','new_res_F-iot','new_res_F-iot'};
lab_v  = {  'new_res_S-task','new_res_S-task','new_res_S-task'};




fil_1   = { '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00'};

fil_2   = { '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00'};

fil_3   = { '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00'};


lab_4  = {  'new_res_S-task'};
fil_4   = { '_nodes_et_nonfair_vfx00_TEST'};
fil_5   = { '_nodes_et_nonfair_vfx00_TEST2'};

% lab_v = [lab_v, lab_v, lab_v];
% fil_v = [fil_1, fil_2, fil_3];

lab_v = [lab_4];
fil_v = [fil_5];

% fil_v = [fil_2];







% lab_v = { 'new_res_F-iot' };
% fil_v = { '_dists_ee_vfx00' };
% 
% lab_v = { 'new_res_F-iot' };
% fil_v = { '_dists_et_vfx00' };
% 
% lab_v = { 'new_res_F-iot' };
% fil_v = { '_nodes_ee_nonfair_vfx00' };
% 
% lab_v = { 'new_res_ti-task' };
% fil_v = { '_nodes_ex_nonfair_vfx00' };
% 
% lab_v = {'new_res_R-rat','new_res_R-rat','new_res_R-rat'};
% fil_v = {   '_nodes_ea_t30_vfx01',  '_nodes_ea_t60_vfx01','_nodes_ea_t120_vfx01'};

for i=1:size(lab_v,2)
    lab = lab_v{i};
    fil = fil_v{i};
    state = plotDash(lab, fil);
end

dbclear if error

%%
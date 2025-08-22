%%
% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';

% lab = 'cent_res_N-iot';
% lab = 'cent_res_N-uav';

% str_cases = {   'Baseline', ...
%                 'No LEO', ...
%                 'No HAPS', ...
%                 'Non-Adaptive'};
% 
% str_modes = {   'Independent Resources - Distributed (UAV-IoT)', ...
%                 'Independent Resources - Central (UAV)', ...
%                 'Central Resources - Distributed (HAPS-UAV-IoT)', ...
%                 'Central Resources - Distributed (HAPS-UAV)', ...
%                 'Central Resources (HAPS)'};
% 
% opts = [0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1 ];   % 0: independent ;          1: distributed/centralized
% mods = [0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  1  1  1  1  1 ];   % 0: adaptive algorithm;    1: non-adaptive (frequency) algorithm
% strm = [1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5 ];   % Refer to str_modes
% strc = [1  1  1  1  1  2  2  2  2  2  3  3  3  3  3  4  4  4  4  4 ];   % Refer to str_cases
% optc = [1  2  3  4  5  6  7  8  9  10 11 12 13 14 15 16 17 18 19 20];   % For the execution delays, in order of str_cases and str_modes
% opal = [2 4 5  7 9 10  12 14 15  17 19 20];   % Indicator of options considered



%% Per IoT Frequency - Tasks Offloading - 5 modes
clc, clear, close all
% fil = '_v7';
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-leo';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_S-task';

% fil = '_tot_s2';
% fil = '_tot_s_unfair1';
% fil = '_tot_s_unfair3c5';
% fil = '_tot_s_unfair3c5m1';
% fil = '_tot_s_unfair3c5m2';
% fil = 'ep_tot_s_unfair3c5m2';
% fil = 'et_lnf_v00';
% fil = 'et_lnf_s_v00';
% fil = 'ee_lnf_s_v00';
% fil = 'lom_ep_v00';
% fil = 'z_et_v00';
fil = 'z_ee_v00';

fin = '_TO_0';

load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

% fig = figure('Position',[-1500 0 1000 400]);

fig_v = cell(N_,1);

for i = 1:N_
    fig_v{i} = figure('Position',[0 0 1000 400]);

    tiledlayout(1,1)
    nexttile
    % semilogx(yVar, off_tot_v{i}(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})
    % hold on
    % semilogx(yVar, off_tot_v{i}(:,2)/(17*25), plotOpts_1{:}, plotDNam{2}{:})
    % semilogx(yVar, off_tot_v{i}(:,3)/(17*25), plotOpts_1{:}, plotDNam{3}{:})
    % semilogx(yVar, off_tot_v{i}(:,4)/(17*25), plotOpts_1{:}, plotDNam{4}{:})
    
    semilogx(yVar, off_tot_v{i}(:,1)/(14*25), plotOpts_1{:}, plotDNam{1}{:})
    hold on
    semilogx(yVar, off_tot_v{i}(:,2)/(14*25), plotOpts_1{:}, plotDNam{2}{:})
    semilogx(yVar, off_tot_v{i}(:,3)/(14*25), plotOpts_1{:}, plotDNam{3}{:})
    semilogx(yVar, off_tot_v{i}(:,4)/(14*25), plotOpts_1{:}, plotDNam{4}{:})

    legend('show')
    title(['Proportion of tasks Offloaded (', str_cases{strc( opal(i) )},' ', str_modes{strm( opal(i) )}, ')'])
    
    xlabel([lege_disp, ' [', unit_disp,']'])
    grid on

    saveas(fig_v{i}, ['./results/', lab, '/', lab,fil,fin, num2str(i), '.png'])
end





%% Per IoT Frequency - Total Delay - 5 modes
clc, clear, close all

% NOTE!: it seems the independent resource one is not initializing
% resources properly???

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-leo';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';


% fil = '_v7';
% fil = '_tot_v0';
% fil = '_tot_s2';
% fil = '_tot_s_unfair0';
% fil = '_tot_s_unfair3c';
% fil = '_tot_s_unfair3c2';
% fil = '_tot_s_unfair3c3';
% fil = '_tot_s_unfair3c5m2';
% fil = 'ep_tot_s_unfair3c5m2';                         % Something weird is going on. Delays should be different across modes...
% fil = 'et_lnf_v00';
% fil = 'et_lnf_s_v00';
% fil = 'ee_lnf_s_v00';
% fil = 'lom_ep_v00';
% fil = 'lom_ep_v00cnf';
% fil = 'lom_ep_v00d';
% fil = 'lom_ep_v00dh';
fil = 'z_et_v00';

fin = '_De_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])


case_mark = { '.', 'x' , 'o', '+', 's' };
case_lins = { '-', '--', ':', '-.', '--'};
mods_cols = { 'k', 'r' , 'b', 'm' , [0.3010 0.7450 0.9330] };
% case_mark(strc(opal(i)))
% case_lins(strc(opal(i)))
% mods_cols(strm(opal(i)))

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = cell(N_,1);
for i=1:N_
    % plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_modes{strm( opal(i) )}],...
    %                 'Color', mods_cols{strm(opal(i))}, 'Marker', case_mark{strc(opal(i))},...
    %                 'LineStyle', case_lins{strc(opal(i))} };

    % 
    % plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_modes{strm( opal(i) )}],...
    %                 'Color', mods_cols{strc(opal(i))}, 'Marker', case_mark{strc(opal(i))},...
    %                 'LineStyle', case_lins{strc(opal(i))} };

    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

fig = figure('Position',[0 0 700 400]);
for i=1:N_
    % if (i==N_)  || (i==N_-1)
    %     % zVar = squeeze( sum(ene_all_v{i}(:,:,end,:), [1,2]) );
    %     zVar = squeeze( sum(del_all_v{i}(:,:,end,:), [1,2]) );
    % else
    %     % zVar = squeeze( sum(ene_all_v{i}(:,:,end-2,:), [1,2]) );
    %     zVar = squeeze( sum(del_all_v{i}(:,:,end,:), [1,2]) );
    % end
    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);

    % zVar = squeeze( sum(del_all_v{i}(:,:,end-2,:), [1,2]) );
    % zVar = squeeze( sum(ene_all_v{i}(:,:,end,:), [1,2]) );
    loglog(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    % semilogx(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    hold on
    % title('Total Delay')
    xlabel([lege_disp, ' [', unit_disp,']'])
    ylabel('Total Delay [s]')
    grid on
    % ylim([42,55])
    % ylim([14,18])
    % pause()
end

legend('show')


% fig = figure('Position',[0 0 500 400]);
% for i=1:N_
%     zVar = squeeze( sum(del_all_v{i}(:,:,end,:), [1,2]) );
%     plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
%     hold on
%     title('Total Delay')
%     xlabel([lege_disp, ' [', unit_disp,']'])
%     grid on
% end

% fin = '_De_1';

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])


%% Per IoT Frequency - Total Energy - 5 modes
clc, clear, close all

% NOTE!: it seems the independent resource one is not initializing
% resources properly???

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
lab = 'cent_res_S-task';

% fil = '_v7';
fil = '_tot_v0';
fil = '_tot_s2';

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-leo';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
% fil = '_tot_s_unfair0';

fil = '_tot_s_unfair3c';
% fil = '_tot_s_unfair3c2';
% fil = '_tot_s_unfair3c3';
% fil = '_tot_s_unfair3c5m2';
fil = 'ep_tot_s_unfair3c5m2';                         % Something weird
                                                        % is going on.
                                                        % Delays should be
                                                        % different across
                                                        % modes...
fil = 'et_lnf_v00';
fil = 'et_lnf_s_v00';
fil = 'ee_lnf_s_v00';

fin = '_Ee_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])



case_mark = { '.', 'x' , 'o', '+' };
case_lins = { '-', '--', ':', '-.'};
mods_cols = { 'k', 'r' , 'b', 'm' , 'c' };

mods_cols = { 'k', 'r' , 'b', 'm' , 'c' };
% case_mark(strc(opal(i)))
% case_lins(strc(opal(i)))
% mods_cols(strm(opal(i)))

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = cell(N_,1);
for i=1:N_
    % plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_modes{strm( opal(i) )}],...
    %                 'Color', mods_cols{strm(opal(i))}, 'Marker', case_mark{strc(opal(i))},...
    %                 'LineStyle', case_lins{strc(opal(i))} };


    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_modes{strm( opal(i) )}],...
                    'Color', mods_cols{strc(opal(i))}, 'Marker', case_mark{strc(opal(i))},...
                    'LineStyle', case_lins{strc(opal(i))} };
end

fig = figure('Position',[0 0 700 400]);
for i=1:N_
    if i==N_
        % zVar = squeeze( sum(ene_all_v{i}(:,:,end,:), [1,2]) );
        zVar = squeeze( sum(ene_all_v{i}(:,:,end,:), [1,2]) );
    else
        % zVar = squeeze( sum(ene_all_v{i}(:,:,end-2,:), [1,2]) );
        zVar = squeeze( sum(ene_all_v{i}(:,:,end-2,:), [1,2]) );
    end
    % zVar = squeeze( sum(del_all_v{i}(:,:,end-2,:), [1,2]) );
    % zVar = squeeze( sum(ene_all_v{i}(:,:,end,:), [1,2]) );
    loglog(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    % semilogx(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    hold on
    % title('Total Delay')
    xlabel([lege_disp, ' [', unit_disp,']'])
    ylabel('Total Energy [J]')
    grid on
    % ylim([42,55])
    % ylim([14,18])
    % pause()
end

legend('show')


% fig = figure('Position',[0 0 500 400]);
% for i=1:N_
%     zVar = squeeze( sum(del_all_v{i}(:,:,end,:), [1,2]) );
%     plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
%     hold on
%     title('Total Delay')
%     xlabel([lege_disp, ' [', unit_disp,']'])
%     grid on
% end

% fin = '_De_1';

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])


%% Per IoT Frequency - Objective function convergence - 5 modes
clc, clear, close all

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';

fil = '_tot_s_unfair3c5m2';
fil = 'ep_tot_s_unfair3c5m2';

% fil = '_v0';
% fil = '_v7';
% fil = '_tot_v1';
% fil = '_tot_s2';

fin = '_En_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1;
plotOpts_1 = {'.-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};


for k=1:N_
    zVar = squeeze(sum(phi_all_v{k},1));

    fig = figure('Position',[0 0 500 400]);
    % semilogx(yVar, zVar, plotOpts_1{:})
    semilogy(zVar, plotOpts_1{:})
    % plot(zVar, plotOpts_1{:})
    % loglog(yVar, squeeze(sum(phi_all,1)), plotOpts_1{:})
    title('Total Phi')
    % xlabel([lege_disp, ' [', unit_disp,']'])
    grid on
end

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

%% Per IoT Frequency - Unfeasible tasks - 5 modes
clc, clear, close all

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';



% fil = '_v7';
fil = '_tot_v0';
fil = '_tot_s2';
fil = '_tot_s_unfair3c5m2';
fil = 'ep_tot_s_unfair3c5m2';
fil = 'et_lnf_v00';
fil = 'ee_lnf_s_v00';


fin = '_UT_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])

case_mark = { '.', 'x' , 'o', '+' };
case_lins = { '-', '--', ':', '-.'};
mods_cols = { 'k', 'r' , 'b', 'm' , 'c' };

mods_cols = { 'k', 'r' , 'b', 'm' , 'c' };
% case_mark(strc(opal(i)))
% case_lins(strc(opal(i)))
% mods_cols(strm(opal(i)))

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = cell(N_,1);
for i=1:N_
    % plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_modes{strm( opal(i) )}],...
    %                 'Color', mods_cols{strm(opal(i))}, 'Marker', case_mark{strc(opal(i))},...
    %                 'LineStyle', case_lins{strc(opal(i))} };


    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_modes{strm( opal(i) )}],...
                    'Color', mods_cols{strc(opal(i))}, 'Marker', case_mark{strc(opal(i))},...
                    'LineStyle', case_lins{strc(opal(i))} };
end
fig = figure('Position',[0 0 700 400]);


for k = 1:N_
    zVar = zeros(nVar,1);
    for iVar=1:nVar
        ta = del_op_all{iVar}.t_op_v{k}(strm(opal(k)));
        % del_t = squeeze( tic_all_v{k}(:,3,:,:)) - squeeze( del_all_v{k}(:,:,end,:) );
        del_t = squeeze( del_all_v{k}(:,:,end,iVar) ) - ( squeeze( tic_all_v{k}(:,3,:,iVar)) + ta );
        % del_t = squeeze( del_all_v{k}(:,:,end,iVar) ) - ( squeeze( tic_all_v{k}(:,3,:,iVar)) + del_op_all{iVar}.t_op_v{k}(1) );
    
        % unf_t = (del_t >= 0 );
        unf_t = (del_t <= squeeze( tic_all_v{k}(:,3,:,iVar))*(1e-3) );
        % zVar = squeeze( sum(unf_t, [1,2]) )/(17*U);
        zVar(iVar) = squeeze( sum(unf_t, [1,2]) )/(17*U);
    end
    semilogx(yVar, zVar*100, plotOpts_1{:}, plotDNam{k}{:})
    hold on
    % title('Proportion of feasible tasks')
    xlabel([lege_disp, ' [', unit_disp,']'])
    ylabel('Feasible tasks')
    grid on
    % pause()
end
ytickformat('percentage')
legend('show')
legend('Location','Best')
saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

%% Per IoT Frequency - Average Delay of Feasible Tasks - 5 modes
clc, clear, close all

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';

% fil = '_v7';
fil = '_tot_v3';
fil = '_tot_s_unfair3c5m2';

fin = '_DFT_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

fig = figure('Position',[0 0 500 400]);
for k=1:5
    del_1 = squeeze( tic_all_v{k}(:,3,:,:)) - squeeze( del_all_v{k}(:,:,end,:) );
    del_2 = squeeze( del_all_v{k}(:,:,end,:) );
    unf_1 = (del_1 <  0 );
    unf_2 = (del_1 >= 0 );
    del_2(unf_1) = 0;
    del_3 = squeeze( sum(unf_2, [1,2]) );
    
    zVar = squeeze( sum(del_2, [1,2]) )./del_3;
    
    
    semilogx(yVar, zVar, plotOpts_1{:})
    hold on
    title('Average Feasible Delay')
    xlabel([lege_disp, ' [', unit_disp,']'])
    grid on

end

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])




%% Per IoT Frequency - Average Energy of Feasible Tasks - 5 modes
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
lab = 'cent_res_S-task';

% fil = '_v7';
fil = '_tot_v3';

fin = '_EFT_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

del_1 = squeeze( tic_all(:,3,:,:)) - squeeze( ene_all(:,:,end,:) );
del_2 = squeeze( ene_all(:,:,end,:) );
unf_1 = (del_1 <  0 );
unf_2 = (del_1 >= 0 );
del_2(unf_1) = 0;
del_3 = squeeze( sum(unf_2, [1,2]) );


zVar = squeeze( sum(del_2, [1,2]) )./del_3;

fig = figure('Position',[0 0 500 400]);
semilogx(yVar, zVar, plotOpts_1{:})
title('Average Feasible Energy')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

%% Per IoT Frequency - Total Energy
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
lab = 'cent_res_S-task';

% fil = '_v0';
fil = '_v7';
fil = '_tot_v3';

fin = '_En_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};


zVar = squeeze( sum(ene_all(:,:,end,:), [1,2]) );

fig = figure('Position',[0 0 500 400]);
% semilogx(yVar, zVar, plotOpts_1{:})
loglog(yVar, zVar, plotOpts_1{:})
title('Total Energy')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])



%%

%%

%%
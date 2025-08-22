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

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
lab = 'cent_res_S-task';
% lab = 'cent_res_C-task';
% lab = 'cent_res_R-rat';

% fil = 'z_et_v00';
% fil = 'z_et_v02';
% fil = 'z_et_v06';
% fil = 'z_et_v07';
fil = 'z_et_v08';
fil = 'z_et_vf00';
fil = 'z_ee_vf00';

% lab = 'cent_res_F-iot';
% fil = 'z_et_vf00';
fil = 'z_ee_vf00';
fil = 'z_ee_vf01';
fil = 'z_ee_vf02';
fil = 'z_ee_vf03';
fil = 'z_ee_vf04';

fil = 'nu_ee_vf00';

% fil = 'z_ee_v00';
% fil = 'z_ea_v04';
% fil = 'z_ea_v05';
% fil = 'z_ea_v06';
% fil = 'z_ea_v08';


% lab = 'cent_res_F-UAV';
% fil = 'z_et_v00';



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
    % 
    % nexttile
    % hold on
    % plot(yVar, off_tot_v{i}(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})
    % plot(yVar, off_tot_v{i}(:,2)/(17*25), plotOpts_1{:}, plotDNam{2}{:})
    % plot(yVar, off_tot_v{i}(:,3)/(17*25), plotOpts_1{:}, plotDNam{3}{:})
    % plot(yVar, off_tot_v{i}(:,4)/(17*25), plotOpts_1{:}, plotDNam{4}{:})
    % legend('show')
    % title('Proportion of tasks Offloaded')
    % xlabel([lege_disp, ' [', unit_disp,']'])
    % grid on
    % 
    nexttile
    % semilogx(NaN,NaN)
    hold on
    plot(yVar, off_tot_v{i}(:,1)/(14*25), plotOpts_1{:}, plotDNam{1}{:})
    plot(yVar, off_tot_v{i}(:,2)/(14*25), plotOpts_1{:}, plotDNam{2}{:})
    plot(yVar, off_tot_v{i}(:,3)/(14*25), plotOpts_1{:}, plotDNam{3}{:})
    plot(yVar, off_tot_v{i}(:,4)/(14*25), plotOpts_1{:}, plotDNam{4}{:})

    if exist('yVar_dB', 'var')
        set(gca, 'XScale', 'log')
    end
    % set(gca, 'YScale', 'log')
    ylim([-0.1, 1.1])
    legend('show')
    title(['Proportion of tasks Offloaded (', str_cases{strc( opal(i) )},' ', str_modes{strm( opal(i) )}, ')'])
    
    xlabel([lege_disp, ' [', unit_disp,']'])
    grid on

    saveas(fig_v{i}, ['./results/', lab, '/', lab,fil,fin, num2str(i), '.png'])
end




%% Per IoT Frequency - Tasks Offloading - 1 mode - Zoom
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
% lab = 'cent_res_S-task';
lab = 'cent_res_C-task';
% lab = 'cent_res_R-rat';

fil = 'z_et_v01';
fil = 'z_et_v03';

fil = 'z_et_vf00';
fil = 'z_ee_vf00';

% fil = 'z_et_v08';
% fil = 'z_ee_v00';
% fil = 'z_ea_v04';
% fil = 'z_ea_v05';
% fil = 'z_ea_v06';



fin = '_TO_0';

load(['./results/', lab, '/', lab,fil '_res.mat'])
% lege_disp = '$c_i$'
% save(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 2;
% plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotOpts_1 = {'LineWidth', lineW};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
% plotDNam = {{'DisplayName','Total Offloads'},...
%             {'DisplayName',['To HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
%             {'DisplayName',['To LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
%             {'DisplayName',['To UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};


plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['To HAPS']},...
            {'DisplayName',['To LEO']},...
            {'DisplayName',['To UAV']}};

% fig = figure('Position',[-1500 0 1000 400]);

fig_v = cell(N_,1);
i = 1;

    % fig_v{i} = figure('Position',[0 0 1000 400]);
    fig_v{i} = figure('Position',[0 0 490 350]);
    % fig = figure('Position',[0 0 490 350]);

    tiledlayout(1,1)
    nexttile

    hold on
    % plot(yVar, off_tot_v{i}(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})
    % plot(yVar, off_tot_v{i}(:,2)/(17*25), plotOpts_1{:}, plotDNam{2}{:})
    % plot(yVar, off_tot_v{i}(:,3)/(17*25), plotOpts_1{:}, plotDNam{3}{:})
    % plot(yVar, off_tot_v{i}(:,4)/(17*25), plotOpts_1{:}, plotDNam{4}{:})

    plot(yVar, off_tot_v{i}(:,1)/(14*25), plotOpts_1{:}, plotDNam{1}{:})
    plot(yVar, off_tot_v{i}(:,2)/(14*25), plotOpts_1{:}, plotDNam{2}{:})
    plot(yVar, off_tot_v{i}(:,3)/(14*25), plotOpts_1{:}, plotDNam{3}{:})
    plot(yVar, off_tot_v{i}(:,4)/(14*25), plotOpts_1{:}, plotDNam{4}{:})

    if exist('yVar_dB', 'var')
        set(gca, 'XScale', 'log')
    end
    % set(gca, 'YScale', 'log')
    ylim([-0.05, 1.05])
    xlim([1, 8])
    legend('show')
    legend('Location','Best')
    % title(['Proportion of tasks Offloaded (', str_cases{strc( opal(i) )},' ', str_modes{strm( opal(i) )}, ')'])
    ylabel('Proportion of Tasks Offloaded', textOps_0{:})
    
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    grid on

    

% Define zoom-in region
x_zoom_range = [1  8];
y_zoom_range = [-0.01 0.07];  % Adjust as needed


% Create inset axes
inset_pos = [0.63, 0.28, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

    hold on
    plot(yVar, off_tot_v{i}(:,1)/(14*25), plotOpts_1{:}, plotDNam{1}{:})
    plot(yVar, off_tot_v{i}(:,2)/(14*25), plotOpts_1{:}, plotDNam{2}{:})
    plot(yVar, off_tot_v{i}(:,3)/(14*25), plotOpts_1{:}, plotDNam{3}{:})
    plot(yVar, off_tot_v{i}(:,4)/(14*25), plotOpts_1{:}, plotDNam{4}{:})
    xlim(x_zoom_range);
    ylim(y_zoom_range);
grid on
box on
title('Zoomed-in');

    saveas(fig_v{i}, ['./results/', lab, '/', lab,fil,fin, num2str(i), '.png'])
    exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')

%% Per IoT Frequency - Total Delay - 5 modes
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-UAV';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
% lab = 'cent_res_C-task';
% lab = 'cent_res_R-rat';


lab = 'cent_res_C-task';
% fil = 'z_et_v04';
% fil = 'z_et_v05';
% fil = 'z_et_v06';
fil = 'z_et_v07';
fil = 'z_et_v08';
fil = 'z_et_v09';
% fil = 'z_et_vf00';

% fil = 'z_et_v00';
% fil = 'z_et_v01';
% fil = 'z_et_v03';
% fil = 'z_ee_v00';
% fil = 'z_ea_v01';

lab = 'cent_res_C-task';
fil = 'nu_et_vf00';
% fil = 'nu_ee_vf00';

fin = '_De_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])
% lege_disp = '$d_{i}$';
% save(['./results/', lab, '/', lab,fil '_res.mat'])



case_mark = { '.', 'x' , 'o', '+', 's' };
case_lins = { '-', '--', ':', '-.', '--'};
mods_cols = {   [0.0000 0.4470 0.7410],...
                [0.8500 0.3250 0.0980],... 
                [0.9290 0.6940 0.1250],...
                [0.4940 0.1840 0.5560],...
                [0.4660 0.6740 0.1880] };

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
for i=1:N_
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

% fig = figure('Position',[0 0 700 400]);
fig = figure('Position',[0 0 490 350]);
hold on
zmax = 0;
zmin = inf;
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    % zVar_v = cat(2,ene_tot_v{:});
    zVar = zVar_v(:,i);

    zmax = max(zmax, max(zVar));
    zmin = min(zmin, min(zVar));
    
    % loglog(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    % semilogy(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    ylabel('Total Delay [s]', textOps_0{:})
    grid on
end
xlim([0.7*min(yVar), 1.3*max(yVar)])
ylim([zmin, zmax])


if exist('yVar_dB', 'var')
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end
legend('show')
legend('Location','Best')

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')






%% Per IoT Frequency - Total Delay - 5 modes - ZOOM
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-UAV';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
lab = 'cent_res_S-task';
% lab = 'cent_res_C-task';
% lab = 'cent_res_R-rat';


% fil = 'z_et_v00';
% fil = 'z_et_v01';
% fil = 'z_et_v03';
% fil = 'z_ee_v00';
% fil = 'z_ea_v01';

fil = 'z_et_vf00';

fin = '_De_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])
% lege_disp = '$d_{i}$';
% save(['./results/', lab, '/', lab,fil '_res.mat'])



case_mark = { '.', 'x' , 'o', '+', 's' };
case_lins = { '-', '--', ':', '-.', '--'};
mods_cols = {   [0.0000 0.4470 0.7410],...
                [0.8500 0.3250 0.0980],... 
                [0.9290 0.6940 0.1250],...
                [0.4940 0.1840 0.5560],...
                [0.4660 0.6740 0.1880] };

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
for i=1:N_
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

% fig = figure('Position',[0 0 700 400]);
fig = figure('Position',[0 0 490 350]);
hold on
zmax = 0;
zmin = inf;
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);

    zmax = max(zmax, max(zVar));
    zmin = min(zmin, min(zVar));
    
    % loglog(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    % semilogy(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    ylabel('Total Delay [s]', textOps_0{:})
    grid on
end
xlim([0.7*min(yVar), 1.3*max(yVar)])
ylim([zmin, zmax])


if exist('yVar_dB', 'var')
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end
legend('show')
legend('Location','Best')




% Define zoom-in region
x_zoom_range = [6.2e8  1e9];
y_zoom_range = [4.5 7.2];  % Adjust as needed

% Create inset axes
inset_pos = [0.63, 0.25, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    
    idx = yVar >= x_zoom_range(1) & yVar <= x_zoom_range(2); % Find indices in the range

    plot(yVar(idx), zVar(idx), plotOpts_1{:}, plotDNam{i}{:})
    grid on
    hold on
    xlim(x_zoom_range);
    % ylim(y_zoom_range);
    title('Zoomed-in');
    set(gca, 'XScale', 'log')
    % if exist('yVar_dB', 'var')
    %     set(gca, 'XScale', 'log')
    %     set(gca, 'YScale', 'log')
    % end
end




saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')




%% Per IoT Frequency - Total Energy - 5 modes - ZOOM
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-UAV';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
lab = 'cent_res_S-task';
% lab = 'cent_res_C-task';
% lab = 'cent_res_R-rat';


% fil = 'z_et_v00';
% fil = 'z_et_v01';
% fil = 'z_et_v03';
% fil = 'z_ee_v00';
% fil = 'z_ea_v01';

fil = 'z_ee_vf00';

fin = '_De_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])
% lege_disp = '$d_{i}$';
% save(['./results/', lab, '/', lab,fil '_res.mat'])



case_mark = { '.', 'x' , 'o', '+', 's' };
case_lins = { '-', '--', ':', '-.', '--'};
mods_cols = {   [0.0000 0.4470 0.7410],...
                [0.8500 0.3250 0.0980],... 
                [0.9290 0.6940 0.1250],...
                [0.4940 0.1840 0.5560],...
                [0.4660 0.6740 0.1880] };

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
for i=1:N_
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

% fig = figure('Position',[0 0 700 400]);
fig = figure('Position',[0 0 490 350]);
hold on
zmax = 0;
zmin = inf;
for i=1:N_    
    zVar_v = cat(2,ene_tot_v{:});
    zVar = zVar_v(:,i);

    zmax = max(zmax, max(zVar));
    zmin = min(zmin, min(zVar));
    
    % loglog(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    % semilogy(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    ylabel('Total Delay [s]', textOps_0{:})
    grid on
end
xlim([0.7*min(yVar), 1.3*max(yVar)])
ylim([zmin, zmax])


if exist('yVar_dB', 'var')
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end
legend('show')
legend('Location','Best')




% Define zoom-in region
x_zoom_range = [6.2e8  1e9];
y_zoom_range = [4.5 7.2];  % Adjust as needed

% Create inset axes
inset_pos = [0.63, 0.25, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,ene_tot_v{:});
    zVar = zVar_v(:,i);
    
    idx = yVar >= x_zoom_range(1) & yVar <= x_zoom_range(2); % Find indices in the range

    plot(yVar(idx), zVar(idx), plotOpts_1{:}, plotDNam{i}{:})
    grid on
    hold on
    xlim(x_zoom_range);
    % ylim(y_zoom_range);
    title('Zoomed-in');
    set(gca, 'XScale', 'log')
    % if exist('yVar_dB', 'var')
    %     set(gca, 'XScale', 'log')
    %     set(gca, 'YScale', 'log')
    % end
end




saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')



%% Per IoT Frequency - Total Delay - 5 modes - With Zoom
clc, clear, close all

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-UAV';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
% lab = 'cent_res_C-task';
% lab = 'cent_res_R-rat';


% fil = 'z_et_v00';
% fil = 'z_et_v01_t1';
% fil = 'z_et_v01_t2';
% fil = 'z_ee_v00';
% fil = 'z_ea_v01';
fil = 'z_et_vf00';


fin = '_De_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])
% lege_disp = '$F_{i}^{\mathrm{IoT}}$';
% save(['./results/', lab, '/', lab,fil '_res.mat'])



case_mark = { '.', 'x' , 'o', '+', 's' };
case_lins = { '-', '--', ':', '-.', '--'};
mods_cols = {   [0.0000 0.4470 0.7410],...
                [0.8500 0.3250 0.0980],... 
                [0.9290 0.6940 0.1250],...
                [0.4940 0.1840 0.5560],...
                [0.4660 0.6740 0.1880] };

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
for i=1:N_
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

% fig = figure('Position',[0 0 700 400]);
fig = figure('Position',[0 0 490 350]);
hold on
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    
    % loglog(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    % semilogy(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    ylabel('Total Delay [s]', textOps_0{:})
    grid on
end

if exist('yVar_dB', 'var')
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end
legend('show')
legend('Location','Best')
ylim([1e0 5*(1e8)])
xlim([1e3 1e12])
% legend('Location','southwest')


% Define zoom-in region
x_zoom_range = [1e3 1e6];
y_zoom_range = [3350 4600];  % Adjust as needed

% Create inset axes
inset_pos = [0.2, 0.2, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    idx = yVar >= x_zoom_range(1) & yVar <= x_zoom_range(2); % Find indices in the range

    plot(yVar(idx), zVar(idx), plotOpts_1{:}, plotDNam{i}{:})
    hold on
    xlim(x_zoom_range);
    ylim(y_zoom_range);
    grid on
end
title('Zoomed-in');
if exist('yVar_dB', 'var')
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')

% 

% 
% % Plot the zoomed-in section in the inset

% plot(x(idx), y(idx), 'r', 'LineWidth', 2);
% grid on;
% xlim(x_zoom_range);
% ylim(y_zoom_range);
% title('Zoomed-in');
% 
% % Switch back to main axes
% axes(gca);
% rectangle('Position', [x_zoom_range(1), min(y), diff(x_zoom_range), range(y)], ...
%           'EdgeColor', 'r', 'LineWidth', 1.5);
% hold off;

%% Per IoT Frequency - Total Delay - STRM
clc, clear, close all

% lab = 'cent_res_F-iot';
lab = 'cent_res_F-UAV';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
% lab = 'cent_res_C-task';
% lab = 'cent_res_R-rat';


fil = 'z_et_v01';
% fil = 'z_et_v01';
% fil = 'z_ee_v00';
% fil = 'z_ea_v01';

fin = '_De_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])


case_mark = { '.', 'x' , 'o', '+', 's' };
case_lins = { '-', '--', ':', '-.', '--'};
mods_cols = {   [0.0000 0.4470 0.7410],...
                [0.8500 0.3250 0.0980],... 
                [0.9290 0.6940 0.1250],...
                [0.4940 0.1840 0.5560],...
                [0.4660 0.6740 0.1880] };

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
for i=1:N_
    plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

% fig = figure('Position',[0 0 700 400]);
fig = figure('Position',[0 0 490 350]);
hold on
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    
    % loglog(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    % semilogy(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    ylabel('Total Delay [s]', textOps_0{:})
    grid on
end

if exist('yVar_dB', 'var')
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end
legend('show')
legend('Location','Best')

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')


%% Per IoT Frequency - Total Delay - STRM - ZOOM
clc, clear, close all

% lab = 'cent_res_F-iot';
lab = 'cent_res_F-UAV';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
% lab = 'cent_res_C-task';
% lab = 'cent_res_R-rat';


fil = 'z_et_v01';
% fil = 'z_et_v01';
% fil = 'z_ee_v00';
% fil = 'z_ea_v01';

fin = '_De_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])


case_mark = { '.', 'x' , 'o', '+', 's' };
case_lins = { '-', '--', ':', '-.', '--'};
mods_cols = {   [0.0000 0.4470 0.7410],...
                [0.8500 0.3250 0.0980],... 
                [0.9290 0.6940 0.1250],...
                [0.4940 0.1840 0.5560],...
                [0.4660 0.6740 0.1880] };

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
for i=1:N_
    plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

% fig = figure('Position',[0 0 700 400]);
fig = figure('Position',[0 0 490 350]);
hold on
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    
    % loglog(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    % semilogy(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    ylabel('Total Delay [s]', textOps_0{:})
    grid on
end

if exist('yVar_dB', 'var')
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end
legend('show')
legend('Location','Best')





% Define zoom-in region
x_zoom_range = [2e6 2e9];
y_zoom_range = [2700 3700];  % Adjust as needed

% Create inset axes
inset_pos = [0.4, 0.2, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    hold on
    grid on
end

xlim(x_zoom_range)
ylim(y_zoom_range)
title('Zoomed-in');

if exist('yVar_dB', 'var')
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end





saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')



%% Per IoT Frequency - Total Energy - 5 modes
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
lab = 'cent_res_R-rat';

% fil = 'z_et_v00';
% fil = 'z_ee_v00';
% fil = 'z_ea_v00';
fil = 'z_ea_v01';

fin = '_Ee_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])


case_mark = { '.', 'x' , 'o', '+', 's' };
case_lins = { '-', '--', ':', '-.', '--'};
mods_cols = {   [0.0000 0.4470 0.7410],...
                [0.8500 0.3250 0.0980],... 
                [0.9290 0.6940 0.1250],...
                [0.4940 0.1840 0.5560],...
                [0.4660 0.6740 0.1880] };

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = cell(N_,1);
for i=1:N_
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

fig = figure('Position',[0 0 700 400]);
for i=1:N_    
    zVar_v = cat(2,ene_tot_v{:});
    zVar = zVar_v(:,i);
    
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    hold on
    xlabel([lege_disp, ' [', unit_disp,']'])
    ylabel('Total Delay [s]')
    grid on
end

if exist('yVar_dB', 'var')
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end
legend('show')
legend('Location','Best')

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])


%% Per IoT Frequency - Total Delay-Energy
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
lab = 'cent_res_R-rat';

% fil = 'z_et_v00';
% fil = 'z_ee_v00';
% fil = 'z_ea_v00';
% fil = 'z_ea_v02';
% fil = 'z_ea_v04';
% fil = 'z_ea_v05';
% fil = 'z_ea_v06';
% fil = 'z_ea_v07';
fil = 'z_ea_v08';

fin = '_ETe_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])

% clear lab fil fin
% lege_disp = '$\varepsilon_{\tau}$'
% save(['./results/', lab, '/', lab,fil '_res.mat'])


case_mark = { '.', 'x' , 'o', '+', 's' };
case_lins = { '-', '--', ':', '-.', '--'};
mods_cols = {   [0.0000 0.4470 0.7410],...
                [0.8500 0.3250 0.0980],... 
                [0.9290 0.6940 0.1250],...
                [0.4940 0.1840 0.5560],...
                [0.4660 0.6740 0.1880] };

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
for i=1:N_
    % plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
    %                 'Color', mods_cols{i}, ...
    %                 'Marker', case_mark{i},...
    %                 'LineStyle', case_lins{i} };
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

% fig = figure('Position',[0 0 700 400]);
% fig = figure('Position',[0 0 700 500]);
fig = figure('Position',[0 0 490 350]);
zVar_ve = cat(2,ene_tot_v{:});
zVar_vt = cat(2,del_tot_v{:});
for i=1
    yyaxis left
    zVar = zVar_ve(:,i);
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    hold on
    % xlabel([lege_disp, ' [', unit_disp,']'])
    ylabel('Total Energy [J]', textOps_0{:})
    grid on

    yyaxis right
    zVar = zVar_vt(:,i);
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    hold on
    xlabel([lege_disp], textOps_0{:})
    ylabel('Total Delay [s]', textOps_0{:})
    grid on
end

if exist('yVar_dB', 'var')
    yyaxis left
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')

    yyaxis right
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end
% legend('show')
% legend('Location','Best')

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')
% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.pdf'])

%% Per IoT Frequency - Objective function convergence - 5 modes
clc, clear, close all

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';

fil = 'z_et_v00';
% fil = 'z_ee_v00';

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
    
    % plot(yVar, zVar, plotOpts_1{:})
    % semilogx(yVar, zVar, plotOpts_1{:})
    semilogy(zVar, plotOpts_1{:})
    % loglog(yVar, zVar', plotOpts_1{:})
    title('Total Phi')

    xlabel('Iterations')
    grid on
end

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

%% Per IoT Frequency - Unfeasible tasks - 5 modes
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
lab = 'cent_res_S-task';

fil = 'z_et_v00';
% fil = 'z_ee_v00';

fil = 'z_ee_vf00';
fil = 'z_ee_vf01';
fil = 'z_ee_vf02';
fil = 'z_ee_vf03';
fil = 'z_ee_vf04';

fil = 'nu_ee_vf00';





fin = '_UT_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])

case_mark = { '.', 'x' , 'o', '+', 's' };
case_lins = { '-', '--', ':', '-.', '--'};
mods_cols = {   [0.0000 0.4470 0.7410],...
                [0.8500 0.3250 0.0980],... 
                [0.9290 0.6940 0.1250],...
                [0.4940 0.1840 0.5560],...
                [0.4660 0.6740 0.1880] };

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = cell(N_,1);
for i=1:N_
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

fig = figure('Position',[0 0 700 400]);


for k = 1:N_
    zVar = zeros(nVar,1);
    for iVar=1:nVar
        


        if      strc(opal(k)) == 1
            m = 1;
        elseif  ismember( strc(opal(k)) , [4,5,6,9] )
            m = 1;
        elseif  ismember( strc(opal(k)) , [2,7] )
            m = 2;
        elseif  ismember( strc(opal(k)) , [3,8] )
            m = 3;
        end
        
        if      mods(opal(k)) == 1        % If it is non-adaptive it supersedes the node case (also assumed all nodes)
            m = 4;
        end

        ji = strm(opal(k));        % Map the optimization type




        % ta = del_op_all{iVar}.t_op_v{k}(strm(opal(k)));
        ta = del_op_all{iVar}.t_op_v{m}(ji);
        % del_t = squeeze( tic_all_v{k}(:,3,:,:)) - squeeze( del_all_v{k}(:,:,end,:) );
        del_t = squeeze( del_all_v{k}(:,:,end,iVar) ) - ( squeeze( tic_all_v{k}(:,3,:,iVar)) + ta );
        % del_t = squeeze( del_all_v{k}(:,:,end,iVar) ) - ( squeeze( tic_all_v{k}(:,3,:,iVar)) + del_op_all{iVar}.t_op_v{k}(1) );
    
        % unf_t = (del_t >= 0 );
        unf_t = (del_t <= squeeze( tic_all_v{k}(:,3,:,iVar))*(1e-3) );
        % zVar = squeeze( sum(unf_t, [1,2]) )/(17*U);
        zVar(iVar) = squeeze( sum(unf_t, [1,2]) )/(14*U);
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



%%

%%

%% Residual Delays
clc, clear, close all

lab = 'cent_res_T-res';

% fil = 'z_ea_v02';
fil = 'z_et_vf00';
% fil = 'z_ea_v00UF';

fin = '_DTC_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'LineWidth', lineW, 'MarkerSize', 3};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};

fig = figure('Position',[0 0 490 350]);
for n_ = 1:2
    yvar1 = squeeze(del_all_v{n_}(:,:,end,:));
    yvar2 = squeeze(tic_all_v{n_}(:,3,:,:));
    
    dtvar = yvar2(:,:,:)  - yvar1(:,:,:) ;
    dtrel = ( yvar2(:,:,:)  - yvar1(:,:,:) )./yvar2(:,:,:);
    
    x_cdf = 0:0.001:1;
    y_cdf = zeros(size(x_cdf,2),1);
    for ix = 1:size(x_cdf,2)
        y_cdf(ix) = sum( dtrel(:) <= x_cdf(ix) );
    end
    y_cdf = y_cdf/size(dtrel(:),1);
    
    plot(x_cdf, y_cdf, plotOpts_1{:})
    hold on
    grid on

end

% fig(1)

legend('Weighted', 'Non-weighted')
legend('show')
legend('Location', 'Best')

xlabel('Relative Delay Residual ($ \frac{\tau^{\mathrm{max}} - \tau}{\tau^{\mathrm{max}}} $)',textOps_0{:})
ylabel('Probability',textOps_0{:})
title('CDF',textOps_0{:})

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
% exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')
% 
% 




figure
for n_ = 1:2
    yvar1 = squeeze(del_all_v{n_}(:,:,end,:));
    yvar2 = squeeze(tic_all_v{n_}(:,3,:,:));
    
    dtvar = yvar2(:,:,:)  - yvar1(:,:,:) ;
    dtrel = ( yvar2(:,:,:)  - yvar1(:,:,:) )./yvar2(:,:,:);
    
    x_cdf = 0:0.001:1;
    y_cdf = zeros(size(x_cdf,2),1);
    for ix = 1:size(x_cdf,2)
        y_cdf(ix) = sum( dtrel(:) <= x_cdf(ix) );
    end
    y_cdf = y_cdf/size(dtrel(:),1);
    
    figure(2)
    plot(x_cdf, y_cdf, plotOpts_1{:})
    hold on
    grid on
    
    
    figure(3)
    plot(dtrel(:))
    hold on
    grid on
    
    figure(4)
    plot(sort( dtrel(:)) )
    hold on
    grid on
    
    figure(5)
    histogram(dtrel(:), 'BinWidth', 0.01)
    hold on
    xlim([0,1])
    title(num2str(var(dtrel(:))))

end






%% Files for graphs in paper

% Delay - Energy
lab = 'cent_res_R-rat';
fil = 'z_ea_v08';

% CDF
lab = 'cent_res_T-res';
fil = 'z_ea_v02';

% Delay
lab = 'cent_res_F-UAV';
fil = 'z_et_v00';

% Delay
lab = 'cent_res_F-iot';
fil = 'z_et_v00';

% Delay
lab = 'cent_res_S-task';
fil = 'z_et_v01';

% Offload
lab = 'cent_res_C-task';
fil = 'z_et_v01';
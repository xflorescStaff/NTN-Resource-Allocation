%%

%% Per IoT Frequency - Tasks Offloading - 1 mode - Zoom - Delay
clc, clear, close all

lab = 'cent_res_C-task';
fil = 'pres_et_deltf0_vfx01';


fin = '_TO_0';

load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 2;
plotOpts_1 = {'LineWidth', lineW};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};

plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['To HAPS']},...
            {'DisplayName',['To LEO']},...
            {'DisplayName',['To UAV']}};

fig_v = cell(N_,1);
i = 1;
I = def_pars{2};

    fig_v{i} = figure('Position',[0 0 490 350]);

    tiledlayout(1,1)
    nexttile

    hold on
    plot(yVar, off_tot_v{i}(:,1)/(I), plotOpts_1{:}, plotDNam{1}{:})
    plot(yVar, off_tot_v{i}(:,2)/(I), plotOpts_1{:}, plotDNam{2}{:})
    plot(yVar, off_tot_v{i}(:,3)/(I), plotOpts_1{:}, plotDNam{3}{:})
    plot(yVar, off_tot_v{i}(:,4)/(I), plotOpts_1{:}, plotDNam{4}{:})

    if exist('yVar_dB', 'var')
        set(gca, 'XScale', 'log')
    end
    ylim([-0.05, 1.05])
    % xlim([1, 8])
    legend('show')
    legend('Location','Best')
    ylabel('Proportion of Tasks Offloaded', textOps_0{:})
    
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    grid on

    

% Define zoom-in region
x_zoom_range = [1  10];
y_zoom_range = [-0.01 0.07];  % Adjust as needed


% Create inset axes
inset_pos = [0.30, 0.35, 0.25, 0.18]; % [x, y, width, height] in normalized units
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

    
%% Per IoT Frequency - Tasks Offloading - 1 mode - Zoom - Energy
clc, clear, close all

lab = 'cent_res_C-task';
fil = 'pres_ee_deltf0_vfx01';


fin = '_TO_0';

load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 2;
plotOpts_1 = {'LineWidth', lineW};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};

plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['To HAPS']},...
            {'DisplayName',['To LEO']},...
            {'DisplayName',['To UAV']}};

fig_v = cell(N_,1);
i = 1;
I = def_pars{2};

    fig_v{i} = figure('Position',[0 0 490 350]);

    tiledlayout(1,1)
    nexttile

    hold on
    plot(yVar, off_tot_v{i}(:,1)/(I), plotOpts_1{:}, plotDNam{1}{:})
    plot(yVar, off_tot_v{i}(:,2)/(I), plotOpts_1{:}, plotDNam{2}{:})
    plot(yVar, off_tot_v{i}(:,3)/(I), plotOpts_1{:}, plotDNam{3}{:})
    plot(yVar, off_tot_v{i}(:,4)/(I), plotOpts_1{:}, plotDNam{4}{:})

    if exist('yVar_dB', 'var')
        set(gca, 'XScale', 'log')
    end
    ylim([-0.05, 1.05])
    % xlim([1, 8])
    legend('show')
    legend('Location','Best')
    ylabel('Proportion of Tasks Offloaded', textOps_0{:})
    
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    grid on

    

% Define zoom-in region
x_zoom_range = [1  10];
y_zoom_range = [-0.01 0.07];  % Adjust as needed


% Create inset axes
inset_pos = [0.30, 0.35, 0.25, 0.18]; % [x, y, width, height] in normalized units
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

%% Per IoT Frequency - Tasks Offloading - 1 mode - Zoom - 0.001 ept
clc, clear, close all

lab = 'cent_res_C-task';
fil = 'pres_ex_deltf0_vfx01';


fin = '_TO_0';

load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 2;
plotOpts_1 = {'LineWidth', lineW};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};

plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['To HAPS']},...
            {'DisplayName',['To LEO']},...
            {'DisplayName',['To UAV']}};

fig_v = cell(N_,1);
i = 1;
I = def_pars{2};

    fig_v{i} = figure('Position',[0 0 490 350]);

    tiledlayout(1,1)
    nexttile

    hold on
    plot(yVar, off_tot_v{i}(:,1)/(I), plotOpts_1{:}, plotDNam{1}{:})
    plot(yVar, off_tot_v{i}(:,2)/(I), plotOpts_1{:}, plotDNam{2}{:})
    plot(yVar, off_tot_v{i}(:,3)/(I), plotOpts_1{:}, plotDNam{3}{:})
    plot(yVar, off_tot_v{i}(:,4)/(I), plotOpts_1{:}, plotDNam{4}{:})

    if exist('yVar_dB', 'var')
        set(gca, 'XScale', 'log')
    end
    ylim([-0.05, 1.05])
    % xlim([1, 8])
    legend('show')
    legend('Location','Best')
    ylabel('Proportion of Tasks Offloaded', textOps_0{:})
    
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    grid on

    

% Define zoom-in region
x_zoom_range = [1  10];
y_zoom_range = [-0.01 0.07];  % Adjust as needed


% Create inset axes
inset_pos = [0.25, 0.35, 0.25, 0.18]; % [x, y, width, height] in normalized units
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


%% Per IoT Frequency - Total Delay - 5 modes - ZOOM - Delay
clc, clear, close all

lab = 'cent_res_S-task';
fil = 'pres_et_deltf0_vfx01';



load(['./results/', lab, '/', lab,fil '_res.mat'])
fin = '_De_0';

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
    if def_pars{4} == 1
        ylabel('Total Delay [s]', textOps_0{:})
    elseif def_pars{4}== 0
        ylabel('Total Energy [J]', textOps_0{:})
    end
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
x_zoom_range = [3.1e7  3.8e7];
y_zoom_range = [7900 10500];  % Adjust as needed

% Create inset axes
inset_pos = [0.25, 0.65, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);

    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    grid on
    hold on
    xlim(x_zoom_range);
    ylim(y_zoom_range);
    title('Zoomed-in');
    set(gca, 'XScale', 'log')
end




saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')

%% Per IoT Frequency - Total Delay - 5 modes - ZOOM - Energy
clc, clear, close all

lab = 'cent_res_S-task';
fil = 'pres_ee_deltf0_vfx01';



load(['./results/', lab, '/', lab,fil '_res.mat'])
fin = '_De_0';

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
    if def_pars{4} == 1
        ylabel('Total Delay [s]', textOps_0{:})
    elseif def_pars{4}== 0
        ylabel('Total Energy [J]', textOps_0{:})
    end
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
x_zoom_range = [3.1e7  3.8e7];
y_zoom_range = [7900 10500];  % Adjust as needed

% Create inset axes
inset_pos = [0.25, 0.65, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);

    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    grid on
    hold on
    xlim(x_zoom_range);
    ylim(y_zoom_range);
    title('Zoomed-in');
    set(gca, 'XScale', 'log')
end




saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')

%% Per IoT Frequency - Total Delay - 5 modes - ZOOM - 0.001 ept
clc, clear, close all

lab = 'cent_res_S-task';
fil = 'pres_ex_deltf0_vfx01';



load(['./results/', lab, '/', lab,fil '_res.mat'])
fin = '_De_0';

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
    if def_pars{4} == 1
        ylabel('Total Delay [s]', textOps_0{:})
    elseif def_pars{4}== 0
        ylabel('Total Energy [J]', textOps_0{:})
    end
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
x_zoom_range = [3.1e7  3.8e7];
y_zoom_range = [1.15e4 1.65e4];  % Adjust as needed

% Create inset axes
inset_pos = [0.25, 0.65, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);

    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    grid on
    hold on
    xlim(x_zoom_range);
    ylim(y_zoom_range);
    title('Zoomed-in');
    set(gca, 'XScale', 'log')
end




saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')


%% Per IoT Frequency - Total Delay - 5 modes - With Zoom - Delay
clc, clear, close all

lab = 'cent_res_F-iot';
fil = 'pres_et_deltf0_vfx01';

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
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

fig = figure('Position',[0 0 490 350]);
hold on
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    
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
% ylim([1e0 5*(1e8)])
xlim([1e3 1e12])


% Define zoom-in region
x_zoom_range = [1e3 1e7];
y_zoom_range = [2540 2990];  % Adjust as needed

% Create inset axes
inset_pos = [0.2, 0.2, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);

    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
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

%% Per IoT Frequency - Total Delay - 5 modes - With Zoom - Energy
clc, clear, close all

lab = 'cent_res_F-iot';
fil = 'pres_ee_deltf0_vfx01';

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
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

fig = figure('Position',[0 0 490 350]);
hold on
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    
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
% ylim([1e0 5*(1e8)])
xlim([1e3 1e12])


% Define zoom-in region
x_zoom_range = [1e3 1e6];
y_zoom_range = [3350 4600];  % Adjust as needed

% Create inset axes
inset_pos = [0.2, 0.2, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);

    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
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



%% Per IoT Frequency - Total Delay - 5 modes - With Zoom - 0.001 ept
clc, clear, close all

lab = 'cent_res_F-iot';
fil = 'pres_ex_deltf0_vfx01';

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
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

fig = figure('Position',[0 0 490 350]);
hold on
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    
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
% ylim([1e0 5*(1e8)])
xlim([1e3 1e12])


% Define zoom-in region
x_zoom_range = [1e3 1e12];
y_zoom_range = [2800 3250];  % Adjust as needed

% Create inset axes
inset_pos = [0.6, 0.35, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);

    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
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



%% Per IoT Frequency - Total Delay - STRM - ZOOM - Delay
clc, clear, close all

lab = 'cent_res_F-UAV';
fil = 'pres_et_deltf0_vfx01';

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

fig = figure('Position',[0 0 490 350]);
hold on
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    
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
xlim([min(yVar), max(yVar)])





% Define zoom-in region
x_zoom_range = [1e5 1.5e9];
y_zoom_range = [2800 3700];  % Adjust as needed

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


%% Per IoT Frequency - Total Delay - STRM - ZOOM - Energy
clc, clear, close all

lab = 'cent_res_F-UAV';
fil = 'pres_ee_deltf0_vfx01';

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

fig = figure('Position',[0 0 490 350]);
hold on
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    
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
x_zoom_range = [1e6 2e9];
y_zoom_range = [5200 5600];  % Adjust as needed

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

%% Per IoT Frequency - Total Delay - STRM - ZOOM - 0.001 ept
clc, clear, close all

lab = 'cent_res_F-UAV';
fil = 'pres_ex_deltf0_vfx01';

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

fig = figure('Position',[0 0 490 350]);
hold on
for i=1:N_    
    zVar_v = cat(2,del_tot_v{:});
    zVar = zVar_v(:,i);
    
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
x_zoom_range = [1e5 1.5e9];
y_zoom_range = [2800 3700];  % Adjust as needed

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



%% Residual Delays
clc, clear, close all

lab = 'cent_res_T-res';
fil = 'pres_et_deltf0_vfx01';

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

legend('Weighted', 'Non-weighted')
legend('show')
legend('Location', 'Best')

xlabel('Relative Delay Residual ($ \frac{\tau^{\mathrm{max}} - \tau}{\tau^{\mathrm{max}}} $)',textOps_0{:})
ylabel('Probability',textOps_0{:})
title('CDF',textOps_0{:})

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')


%% Per e_t - Total Delay-Energy
clc, clear, close all

lab = 'cent_res_R-rat';
fil = 'pres_ea_deltf0_vfx01';

fin = '_ETe_0';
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
    plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
end

fig = figure('Position',[0 0 490 350]);
zVar_ve = cat(2,ene_tot_v{:});
zVar_vt = cat(2,del_tot_v{:});
i=1
    yyaxis left
    zVar = zVar_ve(:,i);
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    hold on
    ylabel('Total Energy [J]', textOps_0{:})
    grid on
    ylim([0.95*min(zVar), 1.05*max(zVar)])

    yyaxis right
    zVar = zVar_vt(:,i);
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    hold on
    xlabel([lege_disp], textOps_0{:})
    ylabel('Total Delay [s]', textOps_0{:})
    grid on
    ylim([0.95*min(zVar), 1.05*max(zVar)])


if exist('yVar_dB', 'var')
    yyaxis left
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')

    yyaxis right
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')


%%

%%

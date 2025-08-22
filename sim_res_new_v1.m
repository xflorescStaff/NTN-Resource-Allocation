%%

%% Per Task Density - Tasks Offloading
clc, clear, close all

lab = 'new_res_C-task';
fil = '_nodes_et_nonfair_vfx00';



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
    xlim([1, 40])
    legend('show')
    legend('Location','Best')
    ylabel('Proportion of Tasks Offloaded', textOps_0{:})
    
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    grid on

    

% Define zoom-in region
x_zoom_range = [1  10];
y_zoom_range = [-0.01 0.07];  % Adjust as needed


% Create inset axes
inset_pos = [0.60, 0.35, 0.25, 0.18]; % [x, y, width, height] in normalized units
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


%% Per Maximum ground distance - Tasks Offloading
clc, clear, close all

lab = 'new_res_d-max';
fil = '_nodes_et_nonfair_vfx00';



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
    % xlim([1, 40])
    legend('show')
    legend('Location','Best')
    ylabel('Proportion of Tasks Offloaded', textOps_0{:})
    
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    grid on

    

% % Define zoom-in region
% x_zoom_range = [1  10];
% y_zoom_range = [-0.01 0.07];  % Adjust as needed
% 
% 
% % Create inset axes
% inset_pos = [0.60, 0.35, 0.25, 0.18]; % [x, y, width, height] in normalized units
% ax_inset = axes('Position', inset_pos);
% 
%     hold on
%     plot(yVar, off_tot_v{i}(:,1)/(14*25), plotOpts_1{:}, plotDNam{1}{:})
%     plot(yVar, off_tot_v{i}(:,2)/(14*25), plotOpts_1{:}, plotDNam{2}{:})
%     plot(yVar, off_tot_v{i}(:,3)/(14*25), plotOpts_1{:}, plotDNam{3}{:})
%     plot(yVar, off_tot_v{i}(:,4)/(14*25), plotOpts_1{:}, plotDNam{4}{:})
%     xlim(x_zoom_range);
%     ylim(y_zoom_range);
% grid on
% box on
% title('Zoomed-in');

    saveas(fig_v{i}, ['./results/', lab, '/', lab,fil,fin, num2str(i), '.png'])
    exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')

    

%% Per Task Size - Total Delay - 5 modes - ZOOM - Delay
clc, clear, close all

lab = 'new_res_S-task';
fil = '_dists_et_vfx00';
fil = '_nodes_et_nonfair_vfx00';
fil = '_nodes_et_nonfair_vfx00';

% fil = '_nodes_et_nonfair_vfx00_TEST2';

load(['./results/', lab, '/', lab,fil '_res.mat'])
fin = '_De_0';

str_cases = fixNamesStr(str_cases);

case_mark = { '+', 'x' , 'o', '.',  's', 'd',  '^' };
case_lins = { '-', '--', ':', '-.', '-', '--', ':' };
mods_cols = {     [0.0000 0.4470 0.7410],...
                            [0.8500 0.3250 0.0980],... 
                            [0.9290 0.6940 0.1250],...
                            [0.4940 0.1840 0.5560],...
                            [0.4660 0.6740 0.1880],...
                            [0.3010 0.7450 0.9330],...
                            [0.6350 0.0780 0.1840]};

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 6};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
% for i=1:N_
%     if i ==N_
%         plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
%                     'Color', mods_cols{i}, 'Marker', case_mark{i},...
%                     'LineStyle', case_lins{i} };
%     else
%         plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )}],...
%                     'Color', mods_cols{i}, 'Marker', case_mark{i},...
%                     'LineStyle', case_lins{i} };
%     end
% 
% end

for i=1:N_
    if i ==N_
        plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    else
        plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    end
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
x_zoom_range = [1.3e7  1.6e7];
y_zoom_range = [3400 4800];  % Adjust as needed

% Create inset axes
inset_pos = [0.65, 0.25, 0.25, 0.18]; % [x, y, width, height] in normalized units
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
    set(gca, 'YScale', 'log')
end




% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
% exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')


%% Per Task Size - Total Delay - 5 modes - ZOOM - Energy
clc, clear, close all

lab = 'new_res_S-task';
fil = '_dists_et_vfx00';
fil = '_nodes_et_nonfair_vfx00';
fil = '_nodes_et_nonfair_vfx00';

fil = '_nodes_et_nonfair_vfx00_TEST2';

load(['./results/', lab, '/', lab,fil '_res.mat'])
fin = '_S_Ee_0';

str_cases = fixNamesStr(str_cases);

case_mark = { '.', 'x' , 'o', '+',  's', 'd',  '^' };
case_lins = { '-', '--', ':', '-.', '-', '--', ':' };
mods_cols = {     [0.0000 0.4470 0.7410],...
                            [0.8500 0.3250 0.0980],... 
                            [0.9290 0.6940 0.1250],...
                            [0.4940 0.1840 0.5560],...
                            [0.4660 0.6740 0.1880],...
                            [0.3010 0.7450 0.9330],...
                            [0.6350 0.0780 0.1840]};

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 6};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
% for i=1:N_
%     if i ==N_
%         plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
%                     'Color', mods_cols{i}, 'Marker', case_mark{i},...
%                     'LineStyle', case_lins{i} };
%     else
%         plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )}],...
%                     'Color', mods_cols{i}, 'Marker', case_mark{i},...
%                     'LineStyle', case_lins{i} };
%     end
% 
% end

for i=1:N_
    if i ==N_
        plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    else
        plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    end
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
x_zoom_range = [2.4244611e8  2.4244629e8];
y_zoom_range = [0.015978538 0.015978544];  % Adjust as needed

x_zoom_range = [2.4244614e8  2.4244625e8];
y_zoom_range = [0.015978536 0.015978544];  % Adjust as needed

% Create inset axes
inset_pos = [0.65, 0.25, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,ene_tot_v{:});
    zVar = zVar_v(:,i);

    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    grid on
    hold on
    xlim(x_zoom_range);
    ylim(y_zoom_range);
    title('Zoomed-in');
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end




% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
% exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')


%% Per IoT Frequency - Total Delay - 5 modes - With Zoom - Delay
clc, clear, close all

lab = 'new_res_F-iot';
fil = '_dists_et_vfx00';

fin = '_De_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])

str_cases = fixNamesStr(str_cases);
N_ = N_-1;
case_mark = { '.', 'x' , 'o', '+',  's', 'd',  '^' };
case_lins = { '-', '--', ':', '-.', '-', '--', ':' };
mods_cols = {     [0.0000 0.4470 0.7410],...
                            [0.8500 0.3250 0.0980],... 
                            [0.9290 0.6940 0.1250],...
                            [0.4940 0.1840 0.5560],...
                            [0.4660 0.6740 0.1880],...
                            [0.3010 0.7450 0.9330],...
                            [0.6350 0.0780 0.1840]};

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
for i=1:N_
    if i ==N_
        plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    else
        plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    end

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
x_zoom_range = [1e3 6e7];
y_zoom_range = [2400 4500];  % Adjust as needed

% Create inset axes
inset_pos = [0.2, 0.55, 0.25, 0.18]; % [x, y, width, height] in normalized units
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


%% Per UAV Frequency - Total Delay - STRM - ZOOM - Energy
clc, clear, close all

lab = 'new_res_F-UAV';
fil = '_dists_ee_vfx00';

fin = '_De_0';
load(['./results/', lab, '/', lab,fil '_res.mat'])

str_cases = fixNamesStr(str_cases);
N_ = N_-1;

case_mark = { '.', 'x' , 'o', '+',  's', 'd',  '^' };
case_lins = { '-', '--', ':', '-.', '-', '--', ':' };
mods_cols = {     [0.0000 0.4470 0.7410],...
                            [0.8500 0.3250 0.0980],... 
                            [0.9290 0.6940 0.1250],...
                            [0.4940 0.1840 0.5560],...
                            [0.4660 0.6740 0.1880],...
                            [0.3010 0.7450 0.9330],...
                            [0.6350 0.0780 0.1840]};

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
for i=1:N_
    if i ==N_
        plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    else
        plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    end

end

fig = figure('Position',[0 0 490 350]);
hold on
for i=1:N_    
    zVar_v = cat(2,ene_tot_v{:});
    zVar = zVar_v(:,i);
    
    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    xlabel([lege_disp, ' [', unit_disp,']'], textOps_0{:})
    ylabel('Total Energy [J]', textOps_0{:})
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
x_zoom_range = [0.99999e9 1.00001e9];
y_zoom_range = [7.5827e-4 7.5835e-4];  % Adjust as needed

% Create inset axes
inset_pos = [0.7, 0.6, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,ene_tot_v{:});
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
fil = 'pres_et_deltf0_vfx04';
fil = 'pres_et_deltf0_vfx04_c200';
fil = 'pres_et_deltf0_vfx04_c100';
% fil = 'pres_et_deltf0_vfx04_c50';
% fil = 'pres_et_deltf0_vfx04_c10';
% fil = 'pres_et_deltf0_vfx04_c1';

% fil_v = {   'pres_et_deltf0_vfx04_c500','pres_et_deltf0_vfx04_c200','pres_et_deltf0_vfx04_c100',...
%             'pres_et_deltf0_vfx04_c50', 'pres_et_deltf0_vfx04_c25', 'pres_et_deltf0_vfx04_c10',...
%             'pres_et_deltf0_vfx04_c1'};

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
ylim([0,1])

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')


%% Per e_t - Total Delay-Energy
clc, clear, close all

lab = 'new_res_R-rat';
% fil = 'pres_ea_deltf0_vfx01';
fil = '_nodes_ea_nonfair_vfx00';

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
i=1;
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

%% Residual Delays (multiple)
clc, clear, close all

lineW = 1.5;
markS = 3;
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
fin = '_DTC_0';

linew_style = {'-', '--', '-.'};
color_style = {[     0    0.4470    0.7410], [0.8500    0.3250    0.0980]};
markr_style = {'none', 'none'};

plotOpts = cell(1,2);

plotOpts{1} = {  'LineWidth', lineW, 'MarkerSize', markS, 'Marker', markr_style{1}, 'Color', color_style{1}};
plotOpts{2} = {  'LineWidth', lineW, 'MarkerSize', markS, 'Marker', markr_style{2}, 'Color', color_style{2}};

lab = 'cent_res_T-res';
fil_v = {   'pres_et_deltf0_vfx04_c200',...
            'pres_et_deltf0_vfx04_c100',...
            'pres_et_deltf0_vfx04_c50'}; 

fig = figure('Position',[0 0 490 350]);
hold on
lines_v = [];
for k_ = 1:size(fil_v,2)
    load(['./results/', lab, '/', lab,fil_v{k_} '_res.mat']);
    plotOpts_k = cell(1,2);
    plotOpts_k{1} = [plotOpts{1}, 'LineStyle', linew_style{k_}];
    plotOpts_k{2} = [plotOpts{2}, 'LineStyle', linew_style{k_}];

    lines_v = [lines_v, plot(NaN, NaN, 'LineWidth', lineW, 'MarkerSize', markS,'Color', 'k',...
                'LineStyle', linew_style{k_}, 'DisplayName',['$c_i$ = ', num2str(def_pars{7}{1})])];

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
        
        plot(x_cdf, y_cdf, plotOpts_k{n_}{:})
        hold on
        grid on
    
    end

end

lines_v = [lines_v, plot(NaN, NaN, 'LineWidth', lineW, 'MarkerSize', markS,...
                    'Color', color_style{1}, 'DisplayName','Weighted')];
lines_v = [lines_v, plot(NaN, NaN, 'LineWidth', lineW, 'MarkerSize', markS,...
                    'Color', color_style{2}, 'DisplayName','Non-Weighted')];


legend(lines_v)
legend(textOps_0{:})
legend('Location', 'Best')

% legend('Weighted', 'Non-weighted')
% legend('show')
% legend('Location', 'Best')

xlabel('Relative Delay Residual ($ \frac{\tau^{\mathrm{max}} - \tau}{\tau^{\mathrm{max}}} $)',textOps_0{:})
ylabel('Probability',textOps_0{:})
title('CDF',textOps_0{:})
ylim([0,1])

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '_SEVERAL.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '_SEVERAL.pdf'],'ContentType','vector')

%%
%% Per e_t - Total Delay-Energy Multiple
clc, clear, close all

lab = 'new_res_R-rat';
% fil = 'pres_ea_deltf0_vfx01';
fil = '_nodes_ea_t30_vfx01';
fil_v = {   '_nodes_ea_t1_vfx01',  '_nodes_ea_t15_vfx01','_nodes_ea_t10_vfx01',...
            '_nodes_ea_t30_vfx01', '_nodes_ea_t60_vfx01'};

fil_v = {   '_nodes_ea_t5_vfx02',  '_nodes_ea_t10_vfx02','_nodes_ea_t120_vfx02',...
            '_nodes_ea_t30_vfx02', '_nodes_ea_t60_vfx02'};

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
i=1;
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

%% Per e_t - Total Delay-Energy Multiple
clc, clear, close all


lineW = 1.5;
markS = 3;
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
fin = '_DTC_0';

linew_style = {'-', '--', '-.'};
color_style = {[     0    0.4470    0.7410], [0.8500    0.3250    0.0980]};
markr_style = {'none', 'none'};

plotOpts = cell(1,2);

plotOpts{1} = {  'LineWidth', lineW, 'MarkerSize', markS, 'Marker', markr_style{1}, 'Color', color_style{1}};
plotOpts{2} = {  'LineWidth', lineW, 'MarkerSize', markS, 'Marker', markr_style{2}, 'Color', color_style{2}};

lab = 'new_res_R-rat';
fil_v = {   '_nodes_ea_t30_vfx01',  '_nodes_ea_t60_vfx01','_nodes_ea_t120_vfx01'};

fig = figure('Position',[0 0 490 350]);
hold on
lines_v = [];
i = 1;
for k_ = 1:size(fil_v,2)
    % pause()
    load(['./results/', lab, '/', lab,fil_v{k_} '_res.mat']);
    plotOpts_k = cell(1,2);
    plotOpts_k{1} = [plotOpts{1}, 'LineStyle', linew_style{k_}];
    plotOpts_k{2} = [plotOpts{2}, 'LineStyle', linew_style{k_}];

    lines_v = [lines_v, plot(NaN, NaN, 'LineWidth', lineW, 'MarkerSize', markS,'Color', 'k',...
                'LineStyle', linew_style{k_}, 'DisplayName',['$\tau_i^{\mathrm{max}}$ = ', num2str(def_pars{8}{1}), ' s'])];
    zVar_ve = cat(2,ene_tot_v{:});
    zVar_vt = cat(2,del_tot_v{:});
    % for n_ = 1:2
        yyaxis left
        zVar = zVar_ve(:,i);
        plot(yVar, zVar, plotOpts_k{1}{:})
        hold on
        ylabel('Total Energy [J]', textOps_0{:})
        grid on
        ylim([0.95*min(zVar), 1.05*max(zVar)])
    
        yyaxis right
        zVar = zVar_vt(:,i);
        plot(yVar, zVar, plotOpts_k{2}{:})
        hold on
        xlabel([lege_disp], textOps_0{:})
        ylabel('Total Delay [s]', textOps_0{:})
        grid on
        ylim([0.95*min(zVar), 1.05*max(zVar)])
        
        % plot(x_cdf, y_cdf, plotOpts_k{n_}{:})
        hold on
        grid on
    
    % end

end

if exist('yVar_dB', 'var')
    yyaxis left
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')

    yyaxis right
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end

yyaxis left
ax = gca;  % get current axes
ax.YColor = color_style{1}; 

legend(lines_v)
legend(textOps_0{:})
legend('Location', 'Best')
% ylim([1e-4 1e2])
yticks([1e-3 1e-2 1e-1 1e0 1e1])

yyaxis right
% ylim([1e3 0.3e5])
yticks([3e3 5e3 1e4 2e4])
% Set corresponding labels in scientific notation
yticklabels({'3×10^3','5×10^3', '10^4', '2x10^4'})







saveas(fig, ['./results/', lab, '/', lab,fil,fin, '_SEVERAL.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '_SEVERAL.pdf'],'ContentType','vector')

%%

%%

%% Per Task Size - Total Delay - 6 modes - ZOOM - Delay
clc, clear, close all

lab = 'new_res_S-task';
fil = '_nodes_et_nonfair_vfx01';



load(['./results/', lab, '/', lab,fil '_res.mat'])
fin = '_De_0';

str_cases = fixNamesStr(str_cases);

case_mark = { '+', 'x' , 'o', '.',  'x', 's',  '^' };
case_lins = { '-', '--', ':', '-.', '-.', '--', ':' };
mods_cols = {     [0.0000 0.4470 0.7410],...
                            [0.8500 0.3250 0.0980],... 
                            [0.9290 0.6940 0.1250],...
                            [0.4940 0.1840 0.5560],...
                            [0.3010 0.7450 0.9330],...
                            [0.4660 0.6740 0.1880],...
                            [0.6350 0.0780 0.1840]};

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 6};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
% for i=1:N_
%     if i ==N_
%         plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
%                     'Color', mods_cols{i}, 'Marker', case_mark{i},...
%                     'LineStyle', case_lins{i} };
%     else
%         plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )}],...
%                     'Color', mods_cols{i}, 'Marker', case_mark{i},...
%                     'LineStyle', case_lins{i} };
%     end
% 
% end

for i=1:N_
    if i ==N_
        plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    else
        plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    end
end

% fig = figure('Position',[0 0 700 400]);
fig = figure('Position',[0 0 490 350]);
hold on
zmax = 0;
zmin = inf;
for i=1:N_    
    % zVar_v = cat(2,ene_tot_v{:});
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
xlim([0.9*min(yVar), 1.3*max(yVar)])
ylim([zmin, zmax])


if exist('yVar_dB', 'var')
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end
legend('show')
legend('Location','Best')




% Define zoom-in region
x_zoom_range = [1.3e7  1.6e7];
y_zoom_range = [3400 5000];  % Adjust as needed

% Create inset axes
inset_pos = [0.65, 0.25, 0.25, 0.18]; % [x, y, width, height] in normalized units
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
    set(gca, 'YScale', 'log')
end




saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')


%% Per Task Size - Total Delay - 6 modes - ZOOM - Energy
clc, clear, close all

lab = 'new_res_S-task';
fil = '_nodes_ee_nonfair_vfx01';


load(['./results/', lab, '/', lab,fil '_res.mat'])
fin = '_S_Ee_0';

str_cases = fixNamesStr(str_cases);

case_mark = { '.', 'x' , 'o', '+',  'x', 's',  '^' };
case_lins = { '-', '--', ':', '-.', '-.', '--', ':' };
mods_cols = {     [0.0000 0.4470 0.7410],...
                            [0.8500 0.3250 0.0980],... 
                            [0.9290 0.6940 0.1250],...
                            [0.4940 0.1840 0.5560],...
                            [0.3010 0.7450 0.9330],...
                            [0.4660 0.6740 0.1880],...
                            [0.6350 0.0780 0.1840]};

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 6};
textOps_0 = {'Interpreter','latex', 'FontSize', 15};
plotDNam = cell(N_,1);
% for i=1:N_
%     if i ==N_
%         plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
%                     'Color', mods_cols{i}, 'Marker', case_mark{i},...
%                     'LineStyle', case_lins{i} };
%     else
%         plotDNam{i} = { 'DisplayName',[str_modes{strm( opal(i) )}],...
%                     'Color', mods_cols{i}, 'Marker', case_mark{i},...
%                     'LineStyle', case_lins{i} };
%     end
% 
% end

for i=1:N_
    if i ==N_
        plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )},' ', str_adapt{mods(opal(i))+1}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    else
        plotDNam{i} = { 'DisplayName',[str_cases{strc( opal(i) )}],...
                    'Color', mods_cols{i}, 'Marker', case_mark{i},...
                    'LineStyle', case_lins{i} };
    end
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
legend('Location','northwest')




% Define zoom-in region
x_zoom_range = [2.4244611e8  2.4244629e8];
y_zoom_range = [0.015978538 0.015978544];  % Adjust as needed

x_zoom_range = [2.4244614e8  2.4244625e8];
y_zoom_range = [0.015978536 0.015978544];  % Adjust as needed

% Create inset axes
inset_pos = [0.65, 0.25, 0.25, 0.18]; % [x, y, width, height] in normalized units
ax_inset = axes('Position', inset_pos);

for i=1:N_    
    zVar_v = cat(2,ene_tot_v{:});
    zVar = zVar_v(:,i);

    plot(yVar, zVar, plotOpts_1{:}, plotDNam{i}{:})
    grid on
    hold on
    xlim(x_zoom_range);
    ylim(y_zoom_range);
    title('Zoomed-in');
    set(gca, 'XScale', 'log')
    set(gca, 'YScale', 'log')
end




saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])
exportgraphics(gcf,['./results/', lab, '/', lab,fil,fin, '.pdf'],'ContentType','vector')

%%
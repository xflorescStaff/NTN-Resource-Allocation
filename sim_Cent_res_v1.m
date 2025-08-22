%%


%% Per IoT Frequency - Tasks Offloading 5 modes
clc, clear, close all
lab = 'cent_res_F-iot';
% fil = '_v7';
fil = '_tot_v2';
fin = '_TO_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

% fig = figure('Position',[-1500 0 1000 400]);

fig_v = cell(5,1);

for i = 1:5
    fig_v{i} = figure('Position',[0 0 1000 400]);

    tiledlayout(1,2)
    
    nexttile
    hold on
    plot(yVar, off_tot_v{i}(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})
    plot(yVar, off_tot_v{i}(:,2)/(17*25), plotOpts_1{:}, plotDNam{2}{:})
    plot(yVar, off_tot_v{i}(:,3)/(17*25), plotOpts_1{:}, plotDNam{3}{:})
    plot(yVar, off_tot_v{i}(:,4)/(17*25), plotOpts_1{:}, plotDNam{4}{:})
    legend('show')
    title('Proportion of tasks Offloaded')
    xlabel([lege_disp, ' [', unit_disp,']'])
    grid on
    
    nexttile
    semilogx(yVar, off_tot_v{i}(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})
    hold on
    semilogx(yVar, off_tot_v{i}(:,2)/(17*25), plotOpts_1{:}, plotDNam{2}{:})
    semilogx(yVar, off_tot_v{i}(:,3)/(17*25), plotOpts_1{:}, plotDNam{3}{:})
    semilogx(yVar, off_tot_v{i}(:,4)/(17*25), plotOpts_1{:}, plotDNam{4}{:})
    legend('show')
    title('Proportion of tasks Offloaded')
    xlabel([lege_disp, ' [', unit_disp,']'])
    grid on

    % saveas(fig_v{i}, ['./results/', lab, '/', lab,fil,fin, '.png'])
end





%% Per IoT Frequency - Total Delay - 5 modes
clc, clear, close all
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
% fil = '_v7';
fil = '_tot_v2';
fin = '_De_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

fig = figure('Position',[0 0 500 400]);
for i=1:5
    zVar = squeeze( sum(del_all_v{i}(:,:,end,:), [1,2]) );
    
    % semilogx(yVar, zVar, plotOpts_1{:})
    loglog(yVar, zVar, plotOpts_1{:})
    hold on
    title('Total Delay')
    xlabel([lege_disp, ' [', unit_disp,']'])
    grid on
end


fig = figure('Position',[0 0 500 400]);
for i=1:5
    zVar = squeeze( sum(del_all_v{i}(:,:,end,:), [1,2]) );
    
    % semilogx(yVar, zVar, plotOpts_1{:})
    semilogx(yVar, zVar, plotOpts_1{:})
    hold on
    title('Total Delay')
    xlabel([lege_disp, ' [', unit_disp,']'])
    grid on
end




% zVar = squeeze( sum(del_all_inda(:,:,end,:), [1,2]) );
% 
% % fig2 = figure('Position',[0 0 500 400]);
% hold on
% % semilogx(yVar, zVar, plotOpts_1{:})
% loglog(yVar, zVar, plotOpts_1{:})
% title('Total Delay')
% xlabel([lege_disp, ' [', unit_disp,']'])
% grid on

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

%% Per IoT Frequency - Objective function convergence - 5 modes
clc, clear, close all
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
% fil = '_v0';
% fil = '_v7';
fil = '_tot_v2';
fin = '_En_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1;
plotOpts_1 = {'.-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};


for k=1:5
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
% lab = 'cent_res_F-LEO';
% fil = '_v7';
fil = '_tot_v2';
fin = '_UT_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

fig = figure('Position',[0 0 500 400]);

for k = 1:5
    del_t = squeeze( tic_all_v{k}(:,3,:,:)) - squeeze( del_all_v{k}(:,:,end,:) );
    unf_t = (del_t >= 0 );
    zVar = squeeze( sum(unf_t, [1,2]) )/(17*U);
    
    semilogx(yVar, zVar, plotOpts_1{:})
    hold on
    title('Proportion of feasible tasks')
    xlabel([lege_disp, ' [', unit_disp,']'])
    grid on

end

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

%% Per IoT Frequency - Average Delay of Feasible Tasks - 5 modes
clc, clear, close all
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
% fil = '_v7';
fil = '_tot_v2';
fin = '_DFT_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

for k=1:5
    del_1 = squeeze( tic_all_v{k}(:,3,:,:)) - squeeze( del_all_v{k}(:,:,end,:) );
    del_2 = squeeze( del_all_v{k}(:,:,end,:) );
    unf_1 = (del_1 <  0 );
    unf_2 = (del_1 >= 0 );
    del_2(unf_1) = 0;
    del_3 = squeeze( sum(unf_2, [1,2]) );
    
    zVar = squeeze( sum(del_2, [1,2]) )./del_3;
    
    fig = figure('Position',[0 0 500 400]);
    semilogx(yVar, zVar, plotOpts_1{:})
    title('Average Feasible Delay')
    xlabel([lege_disp, ' [', unit_disp,']'])
    grid on

end

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

%% Per IoT Frequency - Total Delay - 5 modes
clc, clear, close all
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
% fil = '_v7';
fil = '_tot_v2';
fin = '_De_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};


fig = figure('Position',[0 0 500 400]);
for k=1:5
    zVar = squeeze( sum(del_all_v{k}(:,:,end,:), [1,2]) );
    
    % semilogx(yVar, zVar, plotOpts_1{:})
    loglog(yVar, zVar, plotOpts_1{:})
    hold on
    title('Total Delay')
    xlabel([lege_disp, ' [', unit_disp,']'])
    grid on
end

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

%% Per IoT Frequency - Tasks Offloading
clc, clear, close all
lab = 'cent_res_F-iot';
fil = '_v7';
% fil = '_tot_v0';
fin = '_TO_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

% fig = figure('Position',[-1500 0 1000 400]);
fig = figure('Position',[0 0 1000 400]);

tiledlayout(1,2)

nexttile
hold on
plot(yVar, off_tot(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})
plot(yVar, off_tot(:,2)/(17*25), plotOpts_1{:}, plotDNam{2}{:})
plot(yVar, off_tot(:,3)/(17*25), plotOpts_1{:}, plotDNam{3}{:})
plot(yVar, off_tot(:,4)/(17*25), plotOpts_1{:}, plotDNam{4}{:})
legend('show')
title('Proportion of tasks Offloaded')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on

nexttile
semilogx(yVar, off_tot(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})
hold on
semilogx(yVar, off_tot(:,2)/(17*25), plotOpts_1{:}, plotDNam{2}{:})
semilogx(yVar, off_tot(:,3)/(17*25), plotOpts_1{:}, plotDNam{3}{:})
semilogx(yVar, off_tot(:,4)/(17*25), plotOpts_1{:}, plotDNam{4}{:})
legend('show')
title('Proportion of tasks Offloaded')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on




fig2 = figure('Position',[0 0 1000 400]);

tiledlayout(1,2)

nexttile
hold on
plot(yVar, off_tot_inda(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})
plot(yVar, off_tot_inda(:,2)/(17*25), plotOpts_1{:}, plotDNam{2}{:})
plot(yVar, off_tot_inda(:,3)/(17*25), plotOpts_1{:}, plotDNam{3}{:})
plot(yVar, off_tot_inda(:,4)/(17*25), plotOpts_1{:}, plotDNam{4}{:})
legend('show')
title('Proportion of tasks Offloaded')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on

nexttile
semilogx(yVar, off_tot_inda(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})
hold on
semilogx(yVar, off_tot_inda(:,2)/(17*25), plotOpts_1{:}, plotDNam{2}{:})
semilogx(yVar, off_tot_inda(:,3)/(17*25), plotOpts_1{:}, plotDNam{3}{:})
semilogx(yVar, off_tot_inda(:,4)/(17*25), plotOpts_1{:}, plotDNam{4}{:})
legend('show')
title('Proportion of tasks Offloaded')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on

% figure
% semilogx(yVar, off_tot(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})
% hold on
% semilogx(yVar, off_tot_inda(:,1)/(17*25), plotOpts_1{:}, plotDNam{1}{:})


% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])



%% Per IoT Frequency - Unfeasible tasks
clc, clear, close all
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
fil = '_v7';
% fil = '_v1';
fin = '_UT_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

del_t = squeeze( tic_all(:,3,:,:)) - squeeze( del_all(:,:,end,:) );
unf_t = (del_t >= 0 );
zVar = squeeze( sum(unf_t, [1,2]) )/(17*U);

fig = figure('Position',[0 0 500 400]);
semilogx(yVar, zVar, plotOpts_1{:})
title('Proportion of feasible tasks')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on



del_t_inda = squeeze( tic_all_inda(:,3,:,:)) - squeeze( del_all_inda(:,:,end,:) );
unf_t_inda = (del_t_inda >= 0 );
zVar_inda = squeeze( sum(unf_t_inda, [1,2]) )/(17*U);

fig = figure('Position',[0 0 500 400]);
semilogx(yVar, zVar_inda, plotOpts_1{:})
title('Proportion of feasible tasks')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])


%% Per IoT Frequency - Average Delay of Feasible Tasks
clc, clear, close all
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
fil = '_v7';
% fil = '_v1';
fin = '_DFT_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

del_1 = squeeze( tic_all(:,3,:,:)) - squeeze( del_all(:,:,end,:) );
del_2 = squeeze( del_all(:,:,end,:) );
unf_1 = (del_1 <  0 );
unf_2 = (del_1 >= 0 );
del_2(unf_1) = 0;
del_3 = squeeze( sum(unf_2, [1,2]) );

zVar = squeeze( sum(del_2, [1,2]) )./del_3;

fig = figure('Position',[0 0 500 400]);
semilogx(yVar, zVar, plotOpts_1{:})
title('Average Feasible Delay')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on


del_1 = squeeze( tic_all_inda(:,3,:,:)) - squeeze( del_all_inda(:,:,end,:) );
del_2 = squeeze( del_all_inda(:,:,end,:) );
unf_1 = (del_1 <  0 );
unf_2 = (del_1 >= 0 );
del_2(unf_1) = 0;
del_3 = squeeze( sum(unf_2, [1,2]) );

zVar = squeeze( sum(del_2, [1,2]) )./del_3;

% fig = figure('Position',[0 0 500 400]);
hold on
semilogx(yVar, zVar, plotOpts_1{:})
title('Average Feasible Delay')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

%% Per IoT Frequency - Total Delay
clc, clear, close all
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
fil = '_v7';
% fil = '_v1';
fin = '_De_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1.5;
plotOpts_1 = {'o-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};

zVar = squeeze( sum(del_all(:,:,end,:), [1,2]) );

fig = figure('Position',[0 0 500 400]);
% semilogx(yVar, zVar, plotOpts_1{:})
loglog(yVar, zVar, plotOpts_1{:})
title('Total Delay')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on




zVar = squeeze( sum(del_all_inda(:,:,end,:), [1,2]) );

% fig2 = figure('Position',[0 0 500 400]);
hold on
% semilogx(yVar, zVar, plotOpts_1{:})
loglog(yVar, zVar, plotOpts_1{:})
title('Total Delay')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

%% Per IoT Frequency - Average Energy of Feasible Tasks
clc, clear, close all
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
fil = '_v7';
% fil = '_v1';
fin = '_EFT_0';
% fil = '_v1';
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
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
% fil = '_v0';
fil = '_v7';
fin = '_En_0';
% fil = '_v1';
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


%% Per IoT Frequency - Objective function convergence
clc, clear, close all
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
% fil = '_v0';
fil = '_v7';
fin = '_En_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

lineW = 1;
plotOpts_1 = {'.-', 'LineWidth', lineW, 'MarkerSize', 3};
plotDNam = {{'DisplayName','Total Offloads'},...
            {'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)']},...
            {'DisplayName',['LEO  (', num2str(def_pars{3}{4}/1e9) ,' GHz)']},...
            {'DisplayName',['UAV  (', num2str(def_pars{3}{2}/1e9) ,' GHz)']}};




zVar = squeeze(sum(phi_all,1));

fig = figure('Position',[0 0 500 400]);
% semilogx(yVar, zVar, plotOpts_1{:})
semilogy(zVar, plotOpts_1{:})
% plot(zVar, plotOpts_1{:})
% loglog(yVar, squeeze(sum(phi_all,1)), plotOpts_1{:})
title('Total Phi')
% xlabel([lege_disp, ' [', unit_disp,']'])
grid on



zVar = squeeze(sum(phi_all_inda,1));

fig = figure('Position',[0 0 500 400]);
% semilogx(yVar, zVar, plotOpts_1{:})
semilogy(zVar, plotOpts_1{:})
% plot(zVar, plotOpts_1{:})
% loglog(yVar, squeeze(sum(phi_all,1)), plotOpts_1{:})
title('Total Phi')
% xlabel([lege_disp, ' [', unit_disp,']'])
grid on

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])







%%

%%

%%
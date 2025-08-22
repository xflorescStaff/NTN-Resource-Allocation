%%

%% Per IoT Frequency - Tasks Offloading
clc, clear, close all
lab = 'cent_res_F-iot';
fil = '_v3';
fin = '_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '_res.mat'])

name_disp = 'IoT Computing Resources';
lege_disp = 'f_{IoT}';
unit_disp = 'Hz';

% fig = figure('Position',[-1500 0 1000 400]);
fig = figure('Position',[0 0 1000 400]);
% figure()

tiledlayout(1,2)

nexttile
hold on
plot(yVar, off_tot(:,1)/(17*25), '.-', 'DisplayName','Total Offloads')
plot(yVar, off_tot(:,2)/(17*25), '.-', 'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)'])
plot(yVar, off_tot(:,3)/(17*25), '.-', 'DisplayName',['LEO(', num2str(def_pars{3}{4}/1e9) ,' GHz)'])
plot(yVar, off_tot(:,4)/(17*25), '.-', 'DisplayName',['UAV(', num2str(def_pars{3}{2}/1e9) ,' GHz)'])
legend('show')
title('Proportion of tasks Offloaded')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on

nexttile
semilogx(yVar, off_tot(:,1)/(17*25), '.-', 'DisplayName','Total Offloads')
hold on
semilogx(yVar, off_tot(:,2)/(17*25), '.-', 'DisplayName',['HAPS (', num2str(def_pars{3}{3}/1e9) ,' GHz)'])
semilogx(yVar, off_tot(:,3)/(17*25), '.-', 'DisplayName',['LEO(', num2str(def_pars{3}{4}/1e9) ,' GHz)'])
semilogx(yVar, off_tot(:,4)/(17*25), '.-', 'DisplayName',['UAV(', num2str(def_pars{3}{2}/1e9) ,' GHz)'])
legend('show')
title('Proportion of tasks Offloaded')
xlabel([lege_disp, ' [', unit_disp,']'])
grid on

% saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])


% del_tot = zeros(nVar,1);
% for iVar = 1:nVar
%     tempMat1    = del_all_V{iVar};
%     tempMat2    = tempMat1{length(del_all_V{iVar})};
%     del_tot(iVar) = sum(cell2mat(tempMat2));
% 
%     % figure
% end

% % loglog(yVar , del_tot)
% figure
% loglog(yVar , del_tot/(17*25))
% 
% del_all_V
% ene_all_V
% phi_all_V
% buu_all_V
% 
% % 
% % figure
% % semilogx(yVar, del_V, '.-')
% % grid on



%%
%% Per LEO Frequency - Tasks Offloading
clc, clear, close all
lab = 'cent_res_F-LEO';
fil = '_v0';
fin = '_0';
% fil = '_v1';
load(['./results/', lab, '/', lab,fil '.mat'])

off_tot = zeros(nVar,4);
for iVar = 1:nVar
    c2mat = cell2mat(buu_all_V{iVar});
    off_tot(iVar,1:3) = sum(c2mat);
    off_tot(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
end

% fig = figure('Position',[-1500 0 1000 400]);
fig = figure('Position',[0 0 1000 400]);
% fig = figure();

tiledlayout(1,2)

nexttile
hold on
plot(yVar, off_tot(:,1)/(17*25), '.-', 'DisplayName','Total Offloads')
plot(yVar, off_tot(:,2)/(17*25), '.-', 'DisplayName',['HAPS'])
plot(yVar, off_tot(:,3)/(17*25), '.-', 'DisplayName',['LEO '])
plot(yVar, off_tot(:,4)/(17*25), '.-', 'DisplayName',['UAV '])
legend('show')
legend('Location','best')
title('Proportion of tasks Offloaded')
xlabel('f_{IoT} [GHz]')
grid on

nexttile
semilogx(yVar, off_tot(:,1)/(17*25), '.-', 'DisplayName','Total Offloads')
hold on
semilogx(yVar, off_tot(:,2)/(17*25), '.-', 'DisplayName',['HAPS'])
semilogx(yVar, off_tot(:,3)/(17*25), '.-', 'DisplayName',['LEO'])
semilogx(yVar, off_tot(:,4)/(17*25), '.-', 'DisplayName',['UAV'])
legend('show')
legend('Location','best')
title('Proportion of tasks Offloaded')
xlabel('f_{IoT} [GHz]')
grid on

saveas(fig, ['./results/', lab, '/', lab,fil,fin, '.png'])

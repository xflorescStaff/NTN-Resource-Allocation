    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {10e3, 100e3}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {10e3, 100e3}, {5, 25}, {1, 1},  80e3, 200 };

    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };

    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {1e6, 100e6}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {1e6, 100e6}, {5, 25}, {1, 1},  80e3, 200 };

    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {100e3, 10e6}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {100e3, 10e6}, {5, 25}, {1, 1},  80e3, 200 };

    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {100e3, 100e3}, {15, 15}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {100e3, 100e3}, {15, 15}, {1, 1},  80e3, 200 };

%% By number of UAVs
clc, clear, close all
rng('default')
lab = 'n3_res_U';
% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

yVar = [9, 16, 25, 36];
nVar = size(yVar,2);

del_V_all = zeros(1,nVar);
ene_V_all = zeros(1,nVar);
phi_V_cent = zeros(1,nVar);

del_all_V_cent = cell(nVar,1);
ene_all_V_cent = cell(nVar,1);
phi_all_V_cent = cell(nVar,1);
buu_all_V_cent = cell(nVar,1);

for iVar = 1:nVar
    def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 5e-2, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [eval_vars, opti_vars] = solve_all_cent(all_params);

    structUnrol(eval_vars)
    structUnrol(opti_vars)

    ti_rol = [];
    ei_rol = [];
    for k=1:size(delay_c,2)
        ti_rol(:,:,k) = cell2mat(delay_c{k}');
        ei_rol(:,:,k) = cell2mat(energ_c{k}');
    end

    del_V_all(iVar) = sum(ti_rol(:,:,end), [1,2]);
    ene_V_all(iVar) = sum(ei_rol(:,:,end), [1,2]);
    phi_V_cent(iVar) = Phi_vec(end);

    del_all_V_cent{iVar} = delay_c;
    ene_all_V_cent{iVar} = energ_c;
    phi_all_V_cent{iVar} = Phi_all;
    buu_all_V_cent{iVar} = bu_min;


end



%% Task Size
clc, clear, close all
rng('default')
lab = 'n3_res_U';
% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

yVar = [1e3, 10e3, 100e3, 1e6, 10e6];
nVar = size(yVar,2);

del_V_all = zeros(1,nVar);
ene_V_all = zeros(1,nVar);
phi_V_cent = zeros(1,nVar);

del_all_V_cent = cell(nVar,1);
ene_all_V_cent = cell(nVar,1);
phi_all_V_cent = cell(nVar,1);
buu_all_V_cent = cell(nVar,1);

for iVar = 1:nVar
    def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {5, 25}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [eval_vars, opti_vars] = solve_all_cent(all_params);

    structUnrol(eval_vars)
    structUnrol(opti_vars)

    ti_rol = [];
    ei_rol = [];
    for k=1:size(delay_c,2)
        ti_rol(:,:,k) = cell2mat(delay_c{k}');
        ei_rol(:,:,k) = cell2mat(energ_c{k}');
    end

    del_V_all(iVar) = sum(ti_rol(:,:,end), [1,2]);
    ene_V_all(iVar) = sum(ei_rol(:,:,end), [1,2]);
    phi_V_cent(iVar) = Phi_vec(end);

    del_all_V_cent{iVar} = delay_c;
    ene_all_V_cent{iVar} = energ_c;
    phi_all_V_cent{iVar} = Phi_all;
    buu_all_V_cent{iVar} = bu;

    
end




% %%
off_tot = zeros(nVar,3);
for iVar = 1:nVar
    off_tot(iVar,:) = sum(cell2mat(buu_all_V_cent{iVar}));
end

plot(yVar, off_tot)


%% LEO Resources
clc, clear, close all
rng('default')
lab = 'cent_res_F-LEO';
fil = '_v0';
name_disp = 'LEO Computing Resources';
lege_disp = 'f_{LEO}';
unit_disp = 'Hz';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

yVar = [64e5, 32e6, 64e6, 32e7, 64e7, 34e8, 64e8, 32e9];
yVar = [1e3, 5e3, 1e4, 5e3, 1e5, 5e5, 1e6, 5e6, 1e7, 5e7, 1e8, 5e8, 1e9, 5e9, 1e10, 5e10];
nVar = size(yVar,2);

del_V_all = zeros(1,nVar);
ene_V_all = zeros(1,nVar);
phi_V_cent = zeros(1,nVar);

del_all_V_cent = cell(nVar,1);
ene_all_V_cent = cell(nVar,1);
phi_all_V_cent = cell(nVar,1);
buu_all_V_cent = cell(nVar,1);
tic_all_V_cent = cell(nVar,1);
fprintf('***%s***\n\n', name_disp);
for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %d %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, yVar(iVar)}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [eval_vars, opti_vars] = solve_all_cent(all_params);

    structUnrol(eval_vars)
    structUnrol(opti_vars)

    ti_rol = [];
    ei_rol = [];
    for k=1:size(delay_c,2)
        ti_rol(:,:,k) = cell2mat(delay_c{k}');
        ei_rol(:,:,k) = cell2mat(energ_c{k}');
    end

    del_V_all(iVar) = sum(ti_rol(:,:,end), [1,2]);
    ene_V_all(iVar) = sum(ei_rol(:,:,end), [1,2]);
    phi_V_cent(iVar) = Phi_vec(end);

    del_all_V_cent{iVar} = delay_c;
    ene_all_V_cent{iVar} = energ_c;
    phi_all_V_cent{iVar} = Phi_all;
    buu_all_V_cent{iVar} = bu;
    tic_all_V_cent{iVar} = all_params.Ti_c;

    
end

allVars = who;
excludeVars = { 'all_params'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})

% % %%
% off_tot = zeros(nVar,3);
% for iVar = 1:nVar
%     off_tot(iVar,:) = sum(cell2mat(buu_all_V{iVar}));
% end
% 
% semilogx(yVar,off_tot, '*-')
% legend('Total offloads', 'To HAPS', 'To LEO')
% xlabel('f_{LEO} (Hz)')
% % plot(off_tot, '*-')

%% IoT Resources
clc, clear, close all
rng('default')
lab = 'cent_res_F-iot';
fil = '_tot_v2';
name_disp = 'IoT Computing Resources';
lege_disp = 'f_{IoT}';
unit_disp = 'Hz';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;


% yVar_dB = linspace(10,90,28);
yVar_dB = linspace(30,120,40);
yVar = 10.^(yVar_dB/10);
% yVar = [64e3, 32e4, 64e4, 32e5, 64e5, 32e6, 64e6, 32e7, 64e7];
nVar = size(yVar,2);


del_V_all = cell(5,1);
ene_V_all = cell(5,1);
phi_V_all = cell(5,1);

del_all_V_all = cell(5,1);
ene_all_V_all = cell(5,1);
phi_all_V_all = cell(5,1);
buu_all_V_all = cell(5,1);
tic_all_V_all = cell(5,1);

del_V_all(1:2) = {cell(nVar,1)};
ene_V_all(1:2) = {cell(nVar,1)};
phi_V_all(1:2) = {cell(nVar,1)};

del_V_all(3:5) = {zeros(1,nVar)};
ene_V_all(3:5) = {zeros(1,nVar)};
phi_V_all(3:5) = {zeros(1,nVar)};

del_all_V_all(:) = {cell(nVar,1)};
ene_all_V_all(:) = {cell(nVar,1)};
phi_all_V_all(:) = {cell(nVar,1)};
buu_all_V_all(:) = {cell(nVar,1)};
tic_all_V_all(:) = {cell(nVar,1)};


del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);
for iVar = 1:nVar

    fprintf('#%02d\t =>\t %s = %d %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {yVar(iVar), 2e9, 20e9, 4e9}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all] = get_t_op(all_params);
    all_params_v    = adjust_delay(all_params, del_op_all{iVar});

    % tdf = cat( 2, all_params_v{2}.Ti_c{:} );
    % plot(tdf(3,:))

    % Independent Resources - Fully Distributed (IoT-UAV)
    fprintf('\t Independent Resources - Distributed (UAV-IoT)...')
    [eval_vars_v, opti_vars_v, all_params_all]  = solve_all_ind(all_params_v{1});
    fprintf(' \t\tdone!\n')
    [del_V_all{1}, ene_V_all{1}, phi_V_all{1}, del_all_V_all{1}, ene_all_V_all{1}, phi_all_V_all{1}, buu_all_V_all{1}, tic_all_V_all{1}] = save_vars_dist(  ...
                                del_V_all{1}, ene_V_all{1}, phi_V_all{1}, ...
                                del_all_V_all{1}, ene_all_V_all{1}, phi_all_V_all{1}, buu_all_V_all{1}, tic_all_V_all{1}, ...
                                eval_vars_v, opti_vars_v, all_params_v{1}, iVar);

    % Independent Resources - Fully UAV (UAV)
    fprintf('\t Independent Resources - Central (UAV)...')
    [eval_vars_v, opti_vars_v, all_params_all]  = solve_all_ind(all_params_v{2});
    fprintf(' \t\t\t\tdone!\n')
    [del_V_all{2}, ene_V_all{2}, phi_V_all{2}, del_all_V_all{2}, ene_all_V_all{2}, phi_all_V_all{2}, buu_all_V_all{2}, tic_all_V_all{2}] = save_vars_dist(  ...
                                del_V_all{2}, ene_V_all{2}, phi_V_all{2}, ...
                                del_all_V_all{2}, ene_all_V_all{2}, phi_all_V_all{2}, buu_all_V_all{2}, tic_all_V_all{2}, ...
                                eval_vars_v, opti_vars_v, all_params_v{2}, iVar);

    % Central Resources - Extensively Distributed (IoT-UAV, messaging through HAPS)
    fprintf('\t Central Resources - Distributed (HAPS-UAV-IoT)...')
    [eval_vars, opti_vars]      = solve_all_cent(all_params_v{3});
    fprintf(' \t\tdone!\n')
    [del_V_all{3}, ene_V_all{3}, phi_V_all{3}, del_all_V_all{3}, ene_all_V_all{3}, phi_all_V_all{3}, buu_all_V_all{3}, tic_all_V_all{3}] = save_vars_cent(  ...
                                del_V_all{3}, ene_V_all{3}, phi_V_all{3}, ...
                                del_all_V_all{3}, ene_all_V_all{3}, phi_all_V_all{3}, buu_all_V_all{3}, tic_all_V_all{3}, ...
                                eval_vars, opti_vars, all_params_v{3}, iVar);

    % Central Resources - Distributed (UAV, no IOTs)
    fprintf('\t Central Resources - Distributed (HAPS-UAV)...')
    [eval_vars, opti_vars]      = solve_all_cent(all_params_v{4});
    fprintf(' \t\t\tdone!\n')
    [del_V_all{4}, ene_V_all{4}, phi_V_all{4}, del_all_V_all{4}, ene_all_V_all{4}, phi_all_V_all{4}, buu_all_V_all{4}, tic_all_V_all{4}] = save_vars_cent(  ...
                                del_V_all{4}, ene_V_all{4}, phi_V_all{4}, ...
                                del_all_V_all{4}, ene_all_V_all{4}, phi_all_V_all{4}, buu_all_V_all{4}, tic_all_V_all{4}, ...
                                eval_vars, opti_vars, all_params_v{4}, iVar);

    % Completely Centralized (HAPS)
    fprintf('\t Central Resources (HAPS)...')
    [eval_vars, opti_vars]      = solve_all_cent(all_params_v{5});
    fprintf(' \t\t\t\t\t\t\tdone!\n')
    [del_V_all{5}, ene_V_all{5}, phi_V_all{5}, del_all_V_all{5}, ene_all_V_all{5}, phi_all_V_all{5}, buu_all_V_all{5}, tic_all_V_all{5}] = save_vars_cent(  ...
                                del_V_all{5}, ene_V_all{5}, phi_V_all{5}, ...
                                del_all_V_all{5}, ene_all_V_all{5}, phi_all_V_all{5}, buu_all_V_all{5}, tic_all_V_all{5}, ...
                                eval_vars, opti_vars, all_params_v{5}, iVar);
    
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})


%%

%%
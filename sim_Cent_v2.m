    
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

% def_pars        = {U,      It, {  Fi,  Fu,  Fhu, Fsu}, ept, {omi, omu, omh, oms},          mTask,    cTask,  tTask, d_max, d_iu };
% def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9},   1, {1,   1,   1,   1}, {100e3, 100e3}, {15, 15}, {1, 1},  80e3, 200  };



%%

%% IoT Resources
clc, clear, close all
rng('default')
lab = 'cent_res_F-iot';
fil = '_tot_v0';
name_disp = 'IoT Computing Resources';
lege_disp = 'f_{IoT}';
unit_disp = 'Hz';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(30,120,40);
yVar = 10.^(yVar_dB/10);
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

    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all] = get_t_op(all_params);
    all_params_v    = adjust_delay(all_params, del_op_all{iVar});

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

%% UAV Resources
clc, clear, close all
rng('default')
lab = 'cent_res_F-uav';
fil = '_tot_v2';
name_disp = 'UAV Computing Resources';
lege_disp = 'f_{UAV}';
unit_disp = 'Hz';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(30,120,40);
yVar = 10.^(yVar_dB/10);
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

    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    % def_pars        = { 25, 17*25, {64e6, yVar(iVar), 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    def_pars        = { 25, 17*25, {64e6, yVar(iVar), 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {20, 20}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all] = get_t_op(all_params);
    all_params_v    = adjust_delay(all_params, del_op_all{iVar});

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

%% HAPS Resources
clc, clear, close all
rng('default')
lab = 'cent_res_F-haps';
fil = '_tot_v0';
name_disp = 'HAPS Computing Resources';
lege_disp = 'f_{HAPS}';
unit_disp = 'Hz';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(30,120,40);
yVar = 10.^(yVar_dB/10);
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

    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    def_pars        = { 25, 17*25, {64e6, 1e9, yVar(iVar), 1e9}, 1, {1,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all] = get_t_op(all_params);
    all_params_v    = adjust_delay(all_params, del_op_all{iVar});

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


%% IoT Maximum Distance
clc, clear, close all
rng('default')
lab = 'cent_res_F-dmax';
fil = '_tot_v0';
name_disp = 'Maximum IoT Distance';
lege_disp = 'd_{max}';
unit_disp = 'm';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

% yVar_dB     = linspace(20,50,40);
% yVar        = 10.^(yVar_dB/10);
yVar        = linspace(1e2, 1e5,40);
nVar        = size(yVar,2);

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

    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  yVar(iVar), 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all] = get_t_op(all_params);
    all_params_v    = adjust_delay(all_params, del_op_all{iVar});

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

%% Maximum Delay
clc, clear, close all
rng('default')
lab = 'cent_res_F-tmax';
fil = '_tot_v1';
name_disp = 'Maximum delay';
lege_disp = 't_{max}';
unit_disp = 's';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB     = linspace(-30,10,40);
yVar        = 10.^(yVar_dB/10);
% yVar        = linspace(1e-3, 1e1,40);
nVar        = size(yVar,2);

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

    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    % def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {yVar(iVar), yVar(iVar)},  80e3, 200 };
    def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {20, 20}, {yVar(iVar), yVar(iVar)},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, yVar(iVar), 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {20, 20}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all] = get_t_op(all_params);
    all_params_v    = adjust_delay(all_params, del_op_all{iVar});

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


%% Task Size
clc, clear, close all
rng('default')
lab = 'cent_res_S-task';
fil = '_tot_v3';
name_disp = 'Task Size';
lege_disp = 'd_{i}';
unit_disp = 'bits';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB     = linspace(10,70,40);
yVar        = 10.^(yVar_dB/10);
% yVar        = linspace(1e-3, 1e1,40);
nVar        = size(yVar,2);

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

    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    % def_pars      = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e3, 1000e3},           {5, 25}, {1, 1},  80e3, 200 };
    def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)},  {20, 20}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all] = get_t_op(all_params);
    all_params_v    = adjust_delay(all_params, del_op_all{iVar});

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


%% IoT Devices per UAV
clc, clear, close all
rng('default')
lab = 'cent_res_N-iot';
fil = '_tot_v0';
name_disp = 'Number of IoT Devices';
lege_disp = 'N_{IoT}';
unit_disp = ' ';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

% yVar_dB     = linspace(-30,10,40);
% yVar        = 10.^(yVar_dB/10);
yVar        = 2:17;
nVar        = size(yVar,2);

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

    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    def_pars        = { 25, yVar(iVar)*25, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all] = get_t_op(all_params);
    all_params_v    = adjust_delay(all_params, del_op_all{iVar});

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



%% Number of UAVs
clc, clear, close all
rng('default')
lab = 'cent_res_N-uav';
fil = '_tot_v0';
name_disp = 'Number of UAVs';
lege_disp = 'N_{UAV}';
unit_disp = ' ';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

% yVar_dB     = linspace(-30,10,40);
% yVar        = 10.^(yVar_dB/10);
yVar        = [2:8].^2;
nVar        = size(yVar,2);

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

    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all] = get_t_op(all_params);
    all_params_v    = adjust_delay(all_params, del_op_all{iVar});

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
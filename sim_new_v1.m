
%% Task Density - ci - Delay
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1;

lab = 'cent_res_C-task';
fil_pre = 'pres_';
fil_mid = 'et';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];


name_disp = 'Task Density';
lege_disp = '$c_{i}$';
unit_disp = 'cycles/bit';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

% yVar = 1:20;
% yVar = 0.1:0.2:20;
yVar = 1:1:100;
% yVar = 15:0.1:20;
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

% opal = [5 10 15 25];   % Indicator of options considered
opal = [5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120, 1 };
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1e-8, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120, 1 };
    

    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% Task Density - ci - Energy
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 0;

lab = 'cent_res_C-task';
fil_pre = 'pres_';
fil_mid = 'ee';
fil_pos = '_deltf0_';
fil_ver = 'vfx05';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Task Density';
lege_disp = '$c_{i}$';
unit_disp = 'cycles/bit';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

% yVar = 1:20;
yVar = 1:0.1:20;
yVar = 1:1:100;
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

% opal = [5 10 15 25];   % Indicator of options considered
% opal = [1,2,3,4,5];   % Indicator of options considered
opal = [5];   % Indicator of options considered
% opal = [5 30 35 40 25];

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120, 1 };
    

    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");


%% Task Density - ci - Weighted
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1e-3;
% et_var = 1e-6;

lab = 'cent_res_C-task';
fil_pre = 'pres_';
fil_mid = 'ex';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Task Density';
lege_disp = '$c_{i}$';
unit_disp = 'cycles/bit';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

% yVar = 1:20;
yVar = 1:0.1:20;
yVar = 1:1:100;
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

% opal = [5 10 15 25];   % Indicator of options considered
opal = [5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120, 1 };
    

    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");


%% Task Size - di - Delay
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1;

lab = 'cent_res_S-task';
fil_pre = 'pres_';
fil_mid = 'et';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Task Size';
lege_disp = '$d_{i}$';
unit_disp = 'bits';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(10,90,40);
% yVar_dB = linspace(10,90,20);
% yVar_dB = linspace(60,90,20);

yVar = 10.^(yVar_dB/10);

% yVar = [2e7, 3e8];

nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5 10 15 25];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
% for iVar = nVar-5:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {30, 30},  80e3, 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {10, 10},  80e3, 120, 1 };    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {1, 1},  80e3, 120, 1 };

    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {3600, 3600},  80e3, 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {3600, 3600},  80e3, 120, 1 };


    
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% Task Size - di - Energy
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 0;

lab = 'cent_res_S-task';
fil = 'nu_uav0_ee_vfx00';
fil_pre = 'pres_';
fil_mid = 'ee';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Task Size';
lege_disp = '$d_{i}$';
unit_disp = 'bits';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(10,90,40);
% yVar_dB = linspace(10,90,20);
% yVar_dB = linspace(60,90,20);

yVar = 10.^(yVar_dB/10);

% yVar = [2e7, 3e8];

nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5 10 15 25];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

% for iVar = 1:nVar
for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {30, 30},  80e3, 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {10, 10},  80e3, 120, 1 };    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {1, 1},  80e3, 120, 1 };

    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {3600, 3600},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {3600, 3600},  80e3, 120, 1 };
    

    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% Task Size - di - Weighted
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1e-3;
% et_var = 1e-4;

lab = 'cent_res_S-task';
fil_pre = 'pres_';
fil_mid = 'ex';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Task Size';
lege_disp = '$d_{i}$';
unit_disp = 'bits';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(10,90,40);
% yVar_dB = linspace(10,90,20);
% yVar_dB = linspace(60,90,20);

yVar = 10.^(yVar_dB/10);

% yVar = [2e7, 3e8];

nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5 10 15 25];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

% for iVar = 1:nVar
for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {30, 30},  80e3, 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {10, 10},  80e3, 120, 1 };    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {1, 1},  80e3, 120, 1 };

    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {3600, 3600},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {3600, 3600},  80e3, 120, 1 };
    

    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% IoT Resources - F-IoT - Delay
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1;

lab = 'cent_res_F-iot';
fil_pre = 'pres_';
fil_mid = 'et';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'IoT Computing Resources';
lege_disp = '$f_{\mathrm{IoT}}$';
unit_disp = 'Hz';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(30,120,40);
% yVar_dB = linspace(30,120,10);
yVar = 10.^(yVar_dB/10);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5 10 15 20 25];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    def_pars        = { 16, 14*16, {yVar(iVar), 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    % def_pars        = { 16, 14*16, {yVar(iVar), 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    

    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");


%% IoT Resources - F-IoT - Energy
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 0;

lab = 'cent_res_F-iot';
fil_pre = 'pres_';
fil_mid = 'ee';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'IoT Computing Resources';
lege_disp = '$f_{\mathrm{IoT}}$';
unit_disp = 'Hz';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(30,120,40);
% yVar_dB = linspace(30,120,10);
yVar = 10.^(yVar_dB/10);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5 10 15 20 25];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {yVar(iVar), 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% IoT Resources - F-IoT - Weighted
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1e-3;
% et_var = 1e-4;

lab = 'cent_res_F-iot';
fil_pre = 'pres_';
fil_mid = 'ex';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'IoT Computing Resources';
lege_disp = '$f_{\mathrm{IoT}}$';
unit_disp = 'Hz';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(30,120,40);
% yVar_dB = linspace(30,120,10);
yVar = 10.^(yVar_dB/10);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5 10 15 20 25];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {yVar(iVar), 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% UAV Resources - F-UAV - Delay
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1;

lab = 'cent_res_F-UAV';
fil_pre = 'pres_';
fil_mid = 'et';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'UAV Computing Resources';
lege_disp = '$F_{u}^{\mathrm{max}}$';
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

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [1 2 3 4 5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

% for iVar = 4:nVar
for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    def_pars        = { 16, 14*16, {64e6, yVar(iVar), 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, yVar(iVar), 10e9, 1e9}, 0, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    % for n_ = 2:N_
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% UAV Resources - F-UAV - Energy
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 0;

lab = 'cent_res_F-UAV';
fil_pre = 'pres_';
fil_mid = 'ee';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'UAV Computing Resources';
lege_disp = '$F_{u}^{\mathrm{max}}$';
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

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [1 2 3 4 5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

% for iVar = 37:nVar
for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {64e6, yVar(iVar), 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {64e6, yVar(iVar), 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    % for n_ = 5:N_
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% UAV Resources - F-UAV - Weighted
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1e-3;
% et_var = 1e-4;

lab = 'cent_res_F-UAV';
fil_pre = 'pres_';
fil_mid = 'ex';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'UAV Computing Resources';
lege_disp = '$F_{u}^{\mathrm{max}}$';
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

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [1 2 3 4 5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {64e6, yVar(iVar), 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {64e6, yVar(iVar), 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% For delay residuals (no iter, variable time)
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1;

c_var = 500;

lab = 'cent_res_T-res';
fil_pre = 'pres_';
fil_mid = 'et';
fil_pos = '_deltf0_';
fil_ver = ['vfx04_c', num2str(c_var)];
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Delay Residual';
lege_disp = '$\Delta \tau$';
unit_disp = ' ';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar = 1:100;
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5 5];   % Indicator of options considered

N_ = size(opal,2);



del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

rng(20250317)

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {1, 100},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {c_var, c_var}, {1, 100},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
        n_ = 1;
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );



        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));
        fprintf(' %s\n', str_done{strm(opal(n_))})
        
        
        n_ = 2;
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes_UF(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");



%% Priority - e_{t}
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;

lab = 'cent_res_R-rat';
fil_pre = 'pres_';
fil_mid = 'ea';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Priority';
lege_disp = '$\varepsilon_{\tau}$';
unit_disp = ' ';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(-80,00,80);
yVar_dB = linspace(-80,00,40);
yVar = 10.^(yVar_dB/10);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 2e9, 10e9, 1e9}, yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );
        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% IoT Maximum Distances - Delay
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1;

lab = 'cent_res_d-max';
fil_pre = 'pres_';
fil_mid = 'et';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Maximum Ground Span';
lege_disp = '$d_{\mathrm{max}}$';
unit_disp = 'm';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar = linspace(1e2, 500e3, 40);
% yVar = linspace(1e2, 500e3, 10);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [1 2 3 4 5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {0.1e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {1e6, 50e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };

    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");



%% IoT Maximum Distances - Energy
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 0;

lab = 'cent_res_d-max';
fil_pre = 'pres_';
fil_mid = 'ee';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Maximum Ground Span';
lege_disp = '$d_{\mathrm{max}}$';
unit_disp = 'm';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar = linspace(1e3, 100e3, 40);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [1 2 3 4 5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };

    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%% IoT Maximum Distances - Weighted
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1e-3;
% et_var = 1e-4;

lab = 'cent_res_d-max';
fil_pre = 'pres_';
fil_mid = 'ex';
fil_pos = '_deltf0_';
fil_ver = 'vfx04';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Maximum Ground Span';
lege_disp = '$d_{\mathrm{max}}$';
unit_disp = 'm';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar = linspace(1e3, 100e3, 40);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [1 2 3 4 5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };

    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%%

%%

%% Priority - e_{t} various tmax
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;

var_t = 120;

lab = 'new_res_R-rat';
fil_pre = '_nodes_';
fil_mid = 'ea';
fil_pos = ['_t', num2str(var_t),'_'];
fil_ver = 'vfx01';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];



name_disp = 'Priority';
lege_disp = '$\varepsilon_{\tau}$';
unit_disp = ' ';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(-80,00,40);
yVar = 10.^(yVar_dB/10);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {var_t, var_t},  80e3, 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, yVar(iVar), {1,   1,   1,   1}, {1e6, 1e6}, {100, 100}, {var_t, var_t},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );
        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");
%%
% def_pars        = {  U,    It, {  Fi,  Fu,  Fhu, Fsu}, ept, {omi, omu, omh, oms},          mTask,    cTask,  tTask, d_max, d_iu };
% def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9},   1, {  1,   1,   1,   1}, {100e3, 100e3}, {15, 15}, {1, 1},  80e3, 200  };

%%

%% IoT Resources - Draft
clc, clear, close all
rng('default')
lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-leo';
% lab = 'cent_res_F-dmax';
% fil = '_tot_s_unfair3c5m2';
fil = 'ee_lnf_s_v00';
name_disp = 'IoT Computing Resources';
lege_disp = 'f_{IoT}';
unit_disp = 'Hz';

% name_disp = 'UAV Computing Resources';
% lege_disp = 'f_{UAV}';
% unit_disp = 'Hz';

% name_disp = 'HAPS Computing Resources';
% lege_disp = 'f_{HAPS}';
% unit_disp = 'Hz';

% name_disp = 'LEO Computing Resources';
% lege_disp = 'f_{LEO}';
% unit_disp = 'Hz';

% name_disp = 'Maximum IoT Distance';
% lege_disp = 'd_{max}';
% unit_disp = 'm';

% lab = 'cent_res_F-tmax';
% name_disp = 'Maximum delay';
% lege_disp = 't_{max}';
% unit_disp = 's';

% lab = 'cent_res_S-task';
% name_disp = 'Task Size';
% lege_disp = 'd_{i}';
% unit_disp = 'bits';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(30,120,40);
yVar_dB = linspace(30,120,10);
yVar = 10.^(yVar_dB/10);
nVar = size(yVar,2);

% yVar        = linspace(1e2, 1e5,40);
% nVar        = size(yVar,2);

% yVar_dB     = linspace(-30,10,40);
% yVar        = 10.^(yVar_dB/10);
% % yVar        = linspace(1e-3, 1e1,40);
% nVar        = size(yVar,2);

% yVar_dB     = linspace(10,90,36);
% yVar        = 10.^(yVar_dB/10);
% % yVar        = linspace(1e-3, 1e1,40);
% nVar        = size(yVar,2);


str_cases = {   'Baseline', ...
                'No LEO', ...
                'No HAPS', ...
                'Non-Adaptive'};


str_modes = {   'Independent Resources - Distributed (UAV-IoT)', ...
                'Independent Resources - Central (UAV)', ...
                'Central Resources - Distributed (HAPS-UAV-IoT)', ...
                'Central Resources - Distributed (HAPS-UAV)', ...
                'Central Resources (HAPS)'};

str_done = {    ' done!',...
                ' done!',...
                ' done!',...
                ' done!',...
                ' done!'};

opts = [0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1 ];   % 0: independent ;          1: distributed/centralized
mods = [0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  1  1  1  1  1 ];   % 0: adaptive algorithm;    1: non-adaptive (frequency) algorithm
strm = [1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5 ];   % Refer to str_modes
strc = [1  1  1  1  1  2  2  2  2  2  3  3  3  3  3  4  4  4  4  4 ];   % Refer to str_cases
optc = [1  2  3  4  5  6  7  8  9  10 11 12 13 14 15 16 17 18 19 20];   % For the execution delays, in order of str_cases and str_modes

% opal = [2 4 5  7 9 10  12 14 15  17 19 20];   % Indicator of options considered

opal = [5 10 15 20];   % Indicator of options considered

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
% %%
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    % def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {20, 20}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, yVar(iVar), 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {20, 20}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 1e9, yVar(iVar), 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {20, 20}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, yVar(iVar)}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {20, 20}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {20, 20}, {1, 1},  yVar(iVar), 200 };
    % def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {20, 20}, {yVar(iVar), yVar(iVar)},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {20, 20}, {1, 1},  80e3, 200 };
    
    % def_pars        = { 25, 17*25, {yVar(iVar), 2e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {yVar(iVar), 2e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {50, 50}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {30, 30},  80e3, 200 };
    % def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {30, 30},  80e3, 200 };
    % def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {50, 50}, {2, 2},  80e3, 200 };
    % def_pars        = { 25, 17*25, {yVar(iVar), 100, 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {50, 50}, {10, 10},  80e3, 200 };
    % def_pars        = { 25, 17*25, {yVar(iVar), 100, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e3, 200e3}, {50, 50}, {10, 10},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {50, 50}, {1000, 1000},  80e3, 200 };


    % Energy
    def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {50, 50}, {1000, 1000},  80e3, 200 };
    def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {30, 30},  80e3, 200 };
        % def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {30, 30},  80e3, 200 };
    
    % def_pars        = { 25, 17*25, {64e6, yVar(iVar), 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {50, 50}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 2e9, yVar(iVar), 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {50, 50}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 2e9, 10e9, yVar(iVar)}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {50, 50}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, yVar(iVar)}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {50, 50}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, yVar(iVar)}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {10, 10},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 2e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {50, 50}, {1, 1},  yVar(iVar), 200 };
    % def_pars        = { 25, 17*25, {64e6, 2e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {100e3, 100e3}, {50, 50}, {yVar(iVar), yVar(iVar)},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, 2e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {50, 50}, {1, 1},  80e3, 200 };
    
    
    
    
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay(all_params, del_op_all{iVar});
    
    for n_ = 1:N_
        % %%
        fprintf('\t %s - %s...', str_cases{strc(opal(n_))}, str_modes{strm(opal(n_))});
        all_params_case                 = all_params_v{opal(n_)};
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal(n_) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
        % %%
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");

%%

%% IoT Resources - F-IoT
clc, clear, close all
rng('default')

lab = 'cent_res_F-iot';
% fil = 'z_et_v00';
% fil = 'z_et_v01_t2';
% fil = 'z_ee_v00';

fil = 'z_et_vf00';
% fil = 'z_ee_vf00';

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
    
    % def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {30, 30},  80e3, 200 };
    def_pars        = { 25, 14*25, {yVar(iVar), 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120 };
    % def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {30, 30},  80e3, 200 };
    
    all_params      = init_problem_NUAV_v2(def_pars{:});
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


%% UAV Resources - F-UAV
clc, clear, close all
rng('default')

lab = 'cent_res_F-UAV';
fil = 'z_et_v01';
% fil = 'z_ee_v00';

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
% yVar_dB = linspace(100,120,4);
yVar = 10.^(yVar_dB/10);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

% opal = [5 10 15 20 25];   % Indicator of options considered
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
    
    def_pars        = { 25, 17*25, {64e6, yVar(iVar), 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {10, 10},  80e3, 200 };
    % def_pars        = { 25, 17*25, {64e6, yVar(iVar), 10e9, 1e9}, 0, {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {10, 10},  80e3, 200 };
    
    all_params      = init_problem_NUAV_v2(def_pars{:});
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

%% Task Size - di
clc, clear, close all
rng('default')

lab = 'cent_res_S-task';
% fil = 'z_et_v03';
% fil = 'z_ee_v00';

% fil = 'z_et_vf00';
fil = 'z_ee_vf00';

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
yVar = 10.^(yVar_dB/10);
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
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {50, 50}, {3600, 3600},  80e3, 120 };
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {50, 50}, {3600, 3600},  80e3, 120 };

    % def_pars        = { 25, 14*25, {64e6, 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {50, 50}, {3600, 3600},  80e3, 120 };
    def_pars        = { 25, 14*25, {64e6, 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {30, 30},  80e3, 120 };
    % def_pars        = { 25, 14*25, {64e6, 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {3600, 3600},  80e3, 120 };
    def_pars        = { 25, 14*25, {64e6, 3e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {30, 30},  80e3, 120 };

    all_params      = init_problem_NUAV_v2(def_pars{:});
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

%% Task Density - ci
clc, clear, close all
rng('default')

lab = 'cent_res_C-task';
% fil = 'z_et_v01';
fil = 'z_et_v02';
fil = 'z_et_v03';
fil = 'z_et_v04';
fil = 'z_et_v05';
fil = 'z_et_v06';
fil = 'z_et_v07';
fil = 'z_et_v08';
fil = 'z_et_v09';

fil = 'z_et_vf00';
fil = 'z_ee_vf00';
% fil = 'z_ee_v00';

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
    
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {3600, 3600},  80e3, 120 };
    % def_pars        = { 25, 14*25, {64e6, 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {10, 10},  80e3, 120 };
    def_pars        = { 25, 14*25, {64e6, 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120 };
    def_pars        = { 25, 14*25, {64e6, 3e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120 };
    % def_pars        = { 25, 17*25, {64e6, 2e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {5e3, 500e3}, {yVar(iVar), yVar(iVar)}, {3600, 3600},  80e3, 120 };
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {50, 50}, {3600, 3600},  80e3, 120 };
    
% def_pars        = { 25, 14*25, {64e6, 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120 };
    

    all_params      = init_problem_NUAV_v2(def_pars{:});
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

%% Priority - e_{t}
clc, clear, close all
rng('default')

lab = 'cent_res_R-rat';
fil = 'z_ea_v08';

name_disp = 'Priority';
lege_disp = 'e_{t}';
unit_disp = ' ';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

% yVar_dB = linspace(-50,00,80);
yVar_dB = linspace(-30,00,80);
yVar = 10.^(yVar_dB/10);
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
    
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, 1 - yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {3600, 3600},  80e3, 120 };
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {5, 5},  80e3, 120 };
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {100, 100},  80e3, 120 };
    def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {10, 10},  80e3, 120 };
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {50, 50}, {3600, 3600},  80e3, 120 };
    
    all_params      = init_problem_NUAV_v2(def_pars{:});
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

lab = 'cent_res_T-res';
% fil = 'z_ea_v00UF';
fil = 'z_ea_v02';

name_disp = 'Delay Residual';
lege_disp = '$\Delta \tau$';
unit_disp = ' ';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar = 1:2;
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

% opal = [5 10 15 25];   % Indicator of options considered
opal = [5 5];   % Indicator of options considered

% N_ = size(opal,2);

N_ = 2;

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
    
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, 1 - yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {3600, 3600},  80e3, 120 };
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {5, 5},  80e3, 120 };
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {100, 100},  80e3, 120 };
    def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {50, 50}, {1, 100},  80e3, 120 };
    % def_pars        = { 25, 17*25, {64e6, 3e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {50, 50}, {3600, 3600},  80e3, 120 };
    
    all_params      = init_problem_NUAV_v2(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    % for n_ = 1:N_
        n_ = 1;
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );



        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        % [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes_UF(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));
        fprintf(' %s\n', str_done{strm(opal(n_))})
        
        
        n_ = 2;
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes_UF(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    % end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");



%%
def_pars        = { 25, 14*25, {64e6, 3e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120 };
%%

lab = 'cent_res_C-task';
fil = 'z_et_v03';

lab = 'cent_res_S-task';
fil = 'z_et_v03';

lab = 'cent_res_F-iot';
fil = 'z_et_v01';
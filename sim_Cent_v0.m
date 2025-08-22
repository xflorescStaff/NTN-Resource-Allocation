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

del_V_cent = zeros(1,nVar);
ene_V_cent = zeros(1,nVar);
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

    del_V_cent(iVar) = sum(ti_rol(:,:,end), [1,2]);
    ene_V_cent(iVar) = sum(ei_rol(:,:,end), [1,2]);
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

del_V_cent = zeros(1,nVar);
ene_V_cent = zeros(1,nVar);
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

    del_V_cent(iVar) = sum(ti_rol(:,:,end), [1,2]);
    ene_V_cent(iVar) = sum(ei_rol(:,:,end), [1,2]);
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

del_V_cent = zeros(1,nVar);
ene_V_cent = zeros(1,nVar);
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

    del_V_cent(iVar) = sum(ti_rol(:,:,end), [1,2]);
    ene_V_cent(iVar) = sum(ei_rol(:,:,end), [1,2]);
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
fil = '_v7';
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

del_V_cent = zeros(1,nVar);
ene_V_cent = zeros(1,nVar);
phi_V_cent = zeros(1,nVar);

del_all_V_cent = cell(nVar,1);
ene_all_V_cent = cell(nVar,1);
phi_all_V_cent = cell(nVar,1);
buu_all_V_cent = cell(nVar,1);
tic_all_V_cent = cell(nVar,1);

% del_V_inda      = zeros(1,nVar);
% ene_V_inda      = zeros(1,nVar);
% phi_V_inda      = zeros(1,nVar);

del_V_inda      = cell(nVar,1);
ene_V_inda      = cell(nVar,1);
phi_V_inda      = cell(nVar,1);

del_all_V_inda = cell(nVar,1);
ene_all_V_inda = cell(nVar,1);
phi_all_V_inda = cell(nVar,1);
buu_all_V_inda = cell(nVar,1);
tic_all_V_inda = cell(nVar,1);



fprintf('***%s***\n\n', name_disp);
for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %d %s', iVar, lege_disp, yVar(iVar),unit_disp);
    def_pars        = { 25, 17*25, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { 25, 17*25, {yVar(iVar), 2e9, 20e9, 4e9}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    all_params      = init_problem_NUAV_v2(def_pars{:});
    
    fprintf('\t Centralized...')
    [eval_vars, opti_vars]      = solve_all_cent(all_params);
    fprintf(' done!\t')
    [del_V_cent, ene_V_cent, phi_V_cent, del_all_V_cent, ene_all_V_cent, phi_all_V_cent, buu_all_V_cent, tic_all_V_cent] = save_vars_cent(  ...
                                del_V_cent, ene_V_cent, phi_V_cent, ...
                                del_all_V_cent, ene_all_V_cent, phi_all_V_cent, buu_all_V_cent, tic_all_V_cent, ...
                                eval_vars, opti_vars, all_params, iVar);
    fprintf('\t Independent...')
    [eval_vars_v, opti_vars_v, all_params_all]  = solve_all_ind(all_params);
    fprintf(' done!\n')
    [del_V_inda, ene_V_inda, phi_V_inda, del_all_V_inda, ene_all_V_inda, phi_all_V_inda, buu_all_V_inda, tic_all_V_inda] = save_vars_dist(  ...
                                del_V_inda, ene_V_inda, phi_V_inda, ...
                                del_all_V_inda, ene_all_V_inda, phi_all_V_inda, buu_all_V_inda, tic_all_V_inda, ...
                                eval_vars_v, opti_vars_v, all_params, iVar);
    
        % del_V_inda{iVar}      = zeros(1,all_params_all{u}.U,1);
    % ene_V_inda{iVar}      = zeros(1,all_params_all{u}.U,1);
    % phi_V_inda{iVar}      = zeros(1,all_params_all{u}.U,1);
    % 
    % del_all_V_inda{iVar} = cell(all_params_all{u}.U,1);
    % ene_all_V_inda{iVar} = cell(all_params_all{u}.U,1);
    % phi_all_V_inda{iVar} = cell(all_params_all{u}.U,1);
    % buu_all_V_inda{iVar} = cell(all_params_all{u}.U,1);
    % tic_all_V_inda{iVar} = cell(all_params_all{u}.U,1);
    % 
    % % del_all_V_inda{iVar} = cell(all_params.U, 1);
    % 
    % for u=1:all_params.U
    %     structUnrol(eval_vars_v{u})
    %     structUnrol(opti_vars_v{u})
    % 
    %     ti_rol = [];
    %     ei_rol = [];
    %     for k=1:size(delay_c,2)
    %         ti_rol(:,:,k) = cell2mat(delay_c{k}');
    %         ei_rol(:,:,k) = cell2mat(energ_c{k}');
    %     end
    % 
    %     del_V_inda{iVar}(u) = sum(ti_rol(:,:,end), [1,2]);
    %     ene_V_inda{iVar}(u) = sum(ei_rol(:,:,end), [1,2]);
    %     phi_V_inda{iVar}(u) = Phi_vec(end);
    % 
    %     del_all_V_inda{iVar}{u} = delay_c;
    %     ene_all_V_inda{iVar}{u} = energ_c;
    %     phi_all_V_inda{iVar}{u} = Phi_all;
    %     buu_all_V_inda{iVar}{u} = bu;
    %     tic_all_V_inda{iVar}{u} = all_params_all{u}.Ti_c;
    % end

end

allVars = who;
excludeVars = { 'all_params', 'all_params_all'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})


%%

%%
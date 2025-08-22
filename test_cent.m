%%
clc, clear, close all
rng('default')
% def_pars = {U,  It,     {  Fi,  Fu,  Fhu, Fsu}, ept, {omi, omu, omh, oms},         mTask,   cTask,  tTask, d_max, d_iu};
def_pars   = { 16, 17*16, {64e6, 1e9, 10e9, 1e9}, 0.5, {1e3,   1,   1,   1}, {10e3, 100e3}, {5, 25}, {1, 1},  80e3, 200 };
all_params = init_problem_NUAV_v2(def_pars{:});
structUnrol(all_params);


%% Independent optimization Tests
clc, clear, close all
rng('default')
yVar = [9, 16, 25, 36];

%%

for iVar = 1:length(yVar)
    clearvars -except iVar yVar lab    

    %%
    % close all
    iVar = 3;
    global debug_
    debug_ = 1;


    % Initialization
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {10e3, 100e3}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {10e3, 100e3}, {5, 25}, {1, 1},  80e3, 200 };

    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };

    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {1e6, 100e6}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {1e6, 100e6}, {5, 25}, {1, 1},  80e3, 200 };

    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {100e3, 10e6}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {100e3, 10e6}, {5, 25}, {1, 1},  80e3, 200 };

    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {100e3, 100e3}, {15, 15}, {1, 1},  80e3, 200 };
    def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {100e3, 100e3}, {15, 15}, {1, 1},  80e3, 200 };


    all_params      = init_problem_NUAV_v2(def_pars{:});
    % all_params                  = init_problem_NUAV(iVar, 64, 2e9);

    structUnrol(all_params);
    
    % UAV Computation Resource Partitioning
    [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 4); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform, 4: no partition)
    % [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 1); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform, 4: no partition)
    
    % UAV-side optimization
    Phi_all = cell(U,1);
    Phi_vec = zeros(U,1);

    bu_all = cell(U,1);
    rho_all = cell(U,1);
    F_all = cell(U,1);
    Pi_all = cell(U,1);
    Pu_all = cell(U,1);
    
    delay_c = cell(U,1);
    energ_c = cell(U,1);

    for u=1:U
        [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_ind(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
        
        % To save delays and energy ---------------------------------------
        % UAV - HAPS
        Gh = (max(svd(Huh_c{u}))^2);
        Ruh  = Bh*log2( 1 + ( puks(1).*Gh/Pnh ) );
        % UAV-LEO    
        Gs   = (max(svd(Hus_c{u}))^2);
        Rus  = Bs*log2( 1 + ( puks(2).*Gs/Pns ) );

        delay_c{u} = uhs_ti(F, rho, bu, Riub, Ruh, Rus, Ti_c{u}, tus_v(u));
        energ_c{u} = uhs_ei(F, rho, bu, piuloc, puks, Riub, Ruh, Rus, kapi, etau, Ti_c{u});
        % -----------------------------------------------------------------
        
        Phi_vi;
        Phi_all{u} = Phi_vi;
        Phi_vec(u) = Phi_vi(end);
        bu_all{u} = bu;
        rho_all{u} = rho;
        F_all{u} = F;
        Pi_all{u} = piuloc;
        Pu_all{u} = puks';
    end
    allVars = who;
    excludeVars = { 'all_params', 'Hiu_c', 'Aus_c', 'Hus_c', 'Auh_c', 'Huh_c', 'A_c'};
    varsToSave = setdiff(allVars, excludeVars);


    %%

    % loat = Ti_c{1}(1,:).*Ti_c{1}(2,:);
    % figure
    % hold on
    % plot(energ_c{1})
    % plot(loat*max(energ_c{1})/max(loat))
    % title('Energy')
    % 
    % figure
    % hold on
    % plot(delay_c{1})
    % plot(loat*max(delay_c{1})/max(loat))
    % title('Delay')
    
    energ_unr   = cell2mat(energ_c);
    delay_unr   = cell2mat(delay_c);
    bu_unr      = cell2mat(bu_all);
    pu_unr      = cell2mat(Pu_all);
    Ti_unr      = cell2mat(Ti_c')';

    
    % figure
    % hold on
    % stairs(energ_unr, 'LineWidth',1.5)
    % stairs(bu_unr(:,1) * max(energ_unr) )
    % title(['Sum Energy = ', num2str(sum(energ_unr))])
    
    figure
    tiledlayout(1,3)
    nexttile
    hold on
    stairs(delay_unr, 'LineWidth',1.5, 'DisplayName','Delay')
    stairs(bu_unr(:,1).*(1 - bu_unr(:,2)).*(1 - bu_unr(:,3)) * max(delay_unr), 'DisplayName','IoT-UAV')
    legend('show')
    title(['Sum Delay = ', num2str(sum(delay_unr))])

    nexttile
    hold on
    stairs(delay_unr, 'LineWidth',1.5, 'DisplayName','Delay')
    stairs(bu_unr(:,2) * max(delay_unr), 'DisplayName','UAV-HAPS')
    legend('show')
    title(['Sum Delay = ', num2str(sum(delay_unr))])

    nexttile
    hold on
    stairs(delay_unr, 'LineWidth',1.5, 'DisplayName','Delay')
    stairs(bu_unr(:,3) * max(delay_unr), 'DisplayName','UAV-LEO')
    legend('show')
    title(['Sum Delay = ', num2str(sum(delay_unr))])
    
    % ---------------------------------------------------------------------

    % figure
    % hold on
    % stairs(energ_unr(1:(It/U)), 'LineWidth',1.5,'DisplayName','Energy Spent')
    % stairs(bu_unr(1:(It/U),1) * max(energ_unr(1:(It/U))) ,'DisplayName','IoT-UAV')
    % stairs(bu_unr(1:(It/U),2) * max(energ_unr(1:(It/U))), '-*' ,'DisplayName','UAV-HAPS')
    % stairs(bu_unr(1:(It/U),3) * max(energ_unr(1:(It/U))), '-o' ,'DisplayName','UAV-LEO')
    % legend('show')
    % title(['Sum Energy (UAV 1) = ', num2str(sum(energ_unr(1:(It/U))))])
    
    n_o = 140;
    n_o = 1;
    figure
    hold on
    stairs(delay_unr(n_o:n_o-1+(It/U)), 'LineWidth',1.5,'DisplayName','Delay')
    stairs(bu_unr(n_o:n_o-1+(It/U),1) * max(delay_unr(n_o:n_o-1+(It/U))) ,'DisplayName','IoT-UAV')
    stairs(bu_unr(n_o:n_o-1+(It/U),2) * max(delay_unr(n_o:n_o-1+(It/U))) , '-*','DisplayName','UAV-HAPS')
    stairs(bu_unr(n_o:n_o-1+(It/U),3) * max(delay_unr(n_o:n_o-1+(It/U))) , '-o','DisplayName','UAV-LEO')
    legend('show')
    title(['Sum Delay (UAV 1) = ', num2str(sum(delay_unr(n_o:n_o-1+(It/U))))])

    
    %%

    Phi_all_0     = Phi_all;
    Phi_vec_0     = Phi_vec;
    bu_all_0      = bu_all;
    rho_all_0     = rho_all;
    F_all_0       = F_all;
    Pi_all_0      = Pi_all;
    Pu_all_0      = Pu_all;
    Ti_unr_0      = Ti_unr;

    energ_unr_0   = energ_unr;
    delay_unr_0   = delay_unr;
    bu_unr_0      = bu_unr;
    pu_unr_0      = pu_unr;

    %%

    Phi_all_1     = Phi_all;
    Phi_vec_1     = Phi_vec;
    bu_all_1      = bu_all;
    rho_all_1     = rho_all;
    F_all_1       = F_all;
    Pi_all_1      = Pi_all;
    Pu_all_1      = Pu_all;
    Ti_unr_1      = Ti_unr;

    energ_unr_1   = energ_unr;
    delay_unr_1   = delay_unr;
    bu_unr_1      = bu_unr;
    pu_unr_1      = pu_unr;

    %%



    n_o = 140;
    % n_o = 1;
    figure
    hold on
    stairs(delay_unr_0(n_o:n_o-1+(It/U)), 'LineWidth',1.5,'DisplayName','No Offloading')
    stairs(delay_unr_1(n_o:n_o-1+(It/U)), 'LineWidth',1.5,'DisplayName','Full Partition')
    stairs(delay_unr(n_o:n_o-1+(It/U)), 'LineWidth',1.5,'DisplayName','Per-UAV Partition')
    legend('show')
    title(['Sum Delay (UAV 1) = ', num2str(sum(delay_unr(n_o:n_o-1+(It/U))))])

    %%
    % close all
    
    
    [ys1, ys2] = sort(delay_unr_0);
    
    y1 = delay_unr_0(ys2);
    y2 = delay_unr_1(ys2);
    y3 = delay_unr(ys2);
    
    % y1 = delay_unr_0;
    % y2 = delay_unr_1;
    % y3 = delay_unr;

    figure
    hold on
    plot(y1, 'k', 'LineWidth',2, 'DisplayName',['No Offloading (', num2str(sum(delay_unr_0)), ')' ])
    plot(y2, 'b--*', 'LineWidth',1.5, 'MarkerSize',1.5, 'DisplayName',['Independent Res. (', num2str(sum(delay_unr_1)), ')' ])
    plot(y3, 'r--', 'DisplayName',['Full Res. (', num2str(sum(delay_unr)), ')' ])
    
    legend('show')
    legend('Location','best')

    
    z1 = bu_unr_0(ys2,:);
    z2 = bu_unr_1(ys2,:);
    z3 = bu_unr(ys2,:);

    % figure
    % hold on
    % stairs(y3>y1)

    figure
    tiledlayout(2,1)
    
    nexttile
    hold on
    stairs(y3>y2, 'LineWidth',1.3, 'DisplayName','Higher Delay')
    stairs(z3(:,2),'--' , 'LineWidth',1.3, 'DisplayName', 'Offloaded to HAPS')
    legend('show')
    legend('Location','best')

    nexttile
    hold on
    stairs(y3>y2, 'LineWidth',1.3, 'DisplayName','Higher Delay')
    stairs(z3(:,3),'--' , 'LineWidth',1.3, 'DisplayName', 'Offloaded to LEO')
    legend('show')
    legend('Location','best')

    
    delay_rol_0 = reshape(delay_unr_0, It/U, U);
    delay_rol_1 = reshape(delay_unr_1, It/U, U);
    delay_rol   = reshape(delay_unr, It/U, U);



    figure
    hold on
    plot(sum(delay_rol_0), 'DisplayName','No Offloading', 'LineWidth',1.5)
    plot(sum(delay_rol_1), 'DisplayName','Ind. Res.', 'LineWidth',1.5)
    plot(sum(delay_rol), 'DisplayName','All Res.', 'LineWidth',1.5)
    legend('show')
    xlabel('UAVs')
    ylabel('Delay [s]')
    title('Sum Delay')
    grid on

    %% Feasible task count
    
    dtol_rol_0  = reshape(Ti_unr_0(:,3), It/U, U);
    dtol_rol_1  = reshape(Ti_unr_1(:,3), It/U, U);
    dtol_rol    = reshape(Ti_unr(:,3), It/U, U);

    figure
    hold on
    plot( delay_unr_0 < Ti_unr_0(:,3), '-*', 'DisplayName','No Offloading', 'LineWidth',1.5 )
    plot( delay_unr_1 < Ti_unr_1(:,3), '-*', 'DisplayName','Ind. Res.', 'LineWidth',1.5 )
    plot( delay_unr < Ti_unr(:,3), '-*', 'DisplayName','All Res.', 'LineWidth',1.5 )
    title('Feasible nodes')
    legend('show')

    figure
    hold on
    plot( 100*sum(delay_rol_0 <= dtol_rol_0)/(It/U), '-*', 'DisplayName','No Offloading', 'LineWidth',1.5 )
    plot( 100*sum(delay_rol_1 <= dtol_rol_1)/(It/U), '-*', 'DisplayName','Ind. Res.', 'LineWidth',1.5 )
    plot( 100*sum(delay_rol <= dtol_rol)/(It/U), '-*', 'DisplayName','All Res.', 'LineWidth',1.5 )
    title('Percentage of feasible nodes per UAV')
    legend('show')




%%



    % save(['./results/res_I/res_U_' ,num2str(U), '_v0.mat'])
    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'], varsToSave{:})

end


%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Centralized Optimization Tests

%% Independent optimization Tests
clc, clear, close all
rng('default')
yVar = [9, 16, 25, 36];

%%

for iVar = 1:length(yVar)
    clearvars -except iVar yVar lab    

    %%
    % close all
    iVar = 3;
    global debug_
    debug_ = 1;


    % Initialization
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {10e3, 100e3}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {10e3, 100e3}, {5, 25}, {1, 1},  80e3, 200 };

    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e2, 10e2, 1e2}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    % def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };
    def_pars        = { yVar(iVar), 17*yVar(iVar), {64e6, 1e9, 10e9, 1e9}, 5e-2, {1e3,   1,   1,   1}, {10e3, 1000e3}, {5, 25}, {1, 1},  80e3, 200 };


    all_params      = init_problem_NUAV_v2(def_pars{:});
    % all_params                  = init_problem_NUAV(iVar, 64, 2e9);

    [eval_vars, opti_vars] = solve_all_cent(all_params);

    structUnrol(eval_vars)
    structUnrol(opti_vars)

    ti_rol = [];
                ei_rol = [];
                for k=1:size(delay_c,2)
                    ti_rol(:,:,k) = cell2mat(delay_c{k}');
                    ei_rol(:,:,k) = cell2mat(energ_c{k}');
                end
                figure
                plot(squeeze(sum(ti_rol, [1,2])), '*-')
                figure
                plot(squeeze(sum(ei_rol, [1,2])), '*-')
                figure
                plot(Phi_vec, '*-')
    
    %%


    structUnrol(all_params);
    
    % % UAV Computation Resource Partitioning
    [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 4); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform, 4: no partition)
    % % [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 1); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform, 4: no partition)
    
    % UAV-side optimization
    

    F_all       = cell(U,1);
    Pi_all      = cell(U,1);
    Pu_all      = cell(U,1);
    
    


    delay_c     = {};
    energ_c     = {};
    Phi_all     = {};
    Phi_vec     = [];

    bu_all      = cell(U,1);
    rho_all     = cell(U,1);
    
    F_v         = cell(U,1);
    piuloc_v    = cell(U,1);
    puks_v      = cell(U,1);
    Riub_v      = cell(U,1);
    Ruh_v       = cell(U,1);
    Rus_v       = cell(U,1);

    
    % Get local powers and resources of all UAVs
        % profile on
    for u=1:U
        % [F, piuloc, puks, Riub, Ruh, Rus]  = initVars_cent_u(sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, Hiu_c{u}, Huh_c{u}, Hus_c{u}, tus_v(u));
        [F_v{u}, piuloc_v{u}, puks_v{u}, Riub_v{u}, Ruh_v{u}, Rus_v{u}]  = initVars_cent_u(sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, Hiu_c{u}, Huh_c{u}, Hus_c{u}, tus_v(u));
        bu_all{u} = zeros(I_v(u),3);
        rho_all{u} = zeros(I_v(u),B);
    end
        % profile viewer
        % profsave

        % Save performance metrics
        ti_ui =  uhs_ti_v(F_v, rho_all, bu_all,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v);
        ei_ui =  uhs_ei_v(F_v, rho_all, bu_all, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
        [Phi_v, Phi_a] =  uhsf_v(piuloc_v, puks_v, rho_all, bu_all, F_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v);
        delay_c{end+1} = ti_ui;
        energ_c{end+1} = ei_ui;
        Phi_all{end+1} = Phi_v;
        Phi_vec(end+1) = Phi_a;
    
    % Start centralized greedy algorithm
    [bu_min, rho_min, F_min, Phi_eac_vec, ti_eac_vec, ei_eac_vec] = greedy_solve_cent(piuloc_v, puks_v, Riub_v, Ruh_v, ...
                                                     Rus_v, B, F_v, Fu, Fhu, Fsu, I_v, ept, epe, etau, kapi, tus_v, Ti_c);
        % Save performance metrics
        delay_c = [delay_c, ti_eac_vec];
        energ_c = [energ_c, ei_eac_vec];
        Phi_all = [Phi_all, Phi_eac_vec];
        Phi_vec = [Phi_vec, sum(Phi_eac_vec)];

        % Save performance metrics
        ti_ui =  uhs_ti_v(F_min, rho_min, bu_min,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v);
        ei_ui =  uhs_ei_v(F_min, rho_min, bu_min, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
        [Phi_v, Phi_a] =  uhsf_v(piuloc_v, puks_v, rho_min, bu_min, F_min, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v);
        delay_c{end+1} = ti_ui;
        energ_c{end+1} = ei_ui;
        Phi_all{end+1} = Phi_v;
        Phi_vec(end+1) = Phi_a;

                
    % Computation Frequency optimization
    % F_rem =        opt_solve_F(bu, rho, Riub, Ruh, Rus, Fu, Fhu, Fsu, tus, Ti);
    F_rem_v = opt_solve_F_cent(bu_min, rho_min, Riub_v, Ruh_v, Rus_v, Fu, Fhu, Fsu, tus_v, Ti_c);
    
    % Check which got 0 resources, which are the ones that should be computed locally
    for u =1:U
        ji = find(sum(F_rem_v{u},2)==0);      % Find unfeasible nodes by frequency
        bu_min{u}(ji,:) = 0;                    % Remove the allocation
        rho_min{u}(ji,:) = 0;
        F_v{u}(:,2:4) = F_rem_v{u}(:,2:4);
    end

        % Save performance metrics
        ti_ui =  uhs_ti_v(F_v, rho_min, bu_min,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v);
        ei_ui =  uhs_ei_v(F_v, rho_min, bu_min, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
        [Phi_v, Phi_a] =  uhsf_v(piuloc_v, puks_v, rho_min, bu_min, F_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v);
        delay_c{end+1} = ti_ui;
        energ_c{end+1} = ei_ui;
        Phi_all{end+1} = Phi_v;
        Phi_vec(end+1) = Phi_a;
    
    
    % UAV power optimization
    for u = 1:U
        [pho, pso]  = uhs_solve_p(bu_min{u}(:,2), bu_min{u}(:,3), rho_min{u}, F_v{u}, Huh_c{u}, Hus_c{u}, Riub_v{u}, Ti_c{u}, ept, epe, Pnh, Pns, Pu, Bh, Bs, tus_v(u));
        % [pho, pso]  = uhs_solve_p(bu(:,2),        bu(:,3),        rho,        F,          Huh,      Hus_c,    Riub,      Ti,      ept, epe, Pnh, Pns, Pu, Bh, Bs, tus     );
        
        puks_v{u}(1)     = pho;
        puks_v{u}(2)     = pso;
    
        Gh   = (max(svd(Huh_c{u}))^2);
        Gs   = (max(svd(Hus_c{u}))^2);
        
        Ruh_v{u}  = Bh*log2( 1 + ( pho.*Gh/Pnh ) );
        Rus_v{u}  = Bs*log2( 1 + ( pso.*Gs/Pns ) );
    end
    

    % Save performance metrics
    ti_ui =  uhs_ti_v(F_v, rho_min, bu_min,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v);
    ei_ui =  uhs_ei_v(F_v, rho_min, bu_min, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
    [Phi_v, Phi_a] =  uhsf_v(piuloc_v, puks_v, rho_min, bu_min, F_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v);
    delay_c{end+1} = ti_ui;
    energ_c{end+1} = ei_ui;
    Phi_all{end+1} = Phi_v;
    Phi_vec(end+1) = Phi_a;





                ti_rol = [];
                ei_rol = [];
                for k=1:size(delay_c,2)
                    ti_rol(:,:,k) = cell2mat(delay_c{k}');
                    ei_rol(:,:,k) = cell2mat(energ_c{k}');
                end
                figure
                plot(squeeze(sum(ti_rol, [1,2])), '*-')
                figure
                plot(squeeze(sum(ei_rol, [1,2])), '*-')
                figure
                plot(Phi_vec, '*-')
                % figure
                % for u=1:U
                %     plot(Phi_eac_vec(u,:), '*-')
                %     pause
                % end

    %%


    % To save delays and energy ---------------------------------------
    % UAV - HAPS
    Gh = (max(svd(Huh_c{u}))^2);
    Ruh  = Bh*log2( 1 + ( puks(1).*Gh/Pnh ) );
    % UAV-LEO    
    Gs   = (max(svd(Hus_c{u}))^2);
    Rus  = Bs*log2( 1 + ( puks(2).*Gs/Pns ) );

    delay_c{u} = uhs_ti(F, rho, bu, Riub, Ruh, Rus, Ti_c{u}, tus_v(u));
    energ_c{u} = uhs_ei(F, rho, bu, piuloc, puks, Riub, Ruh, Rus, kapi, etau, Ti_c{u});
    % -----------------------------------------------------------------
    
    Phi_vi;
    Phi_all{u} = Phi_vi;
    Phi_vec(u) = Phi_vi(end);
    bu_all{u} = bu;
    rho_all{u} = rho;
    F_all{u} = F;
    Pi_all{u} = piuloc;
    Pu_all{u} = puks';
    
    allVars = who;
    excludeVars = { 'all_params', 'Hiu_c', 'Aus_c', 'Hus_c', 'Auh_c', 'Huh_c', 'A_c'};
    varsToSave = setdiff(allVars, excludeVars);


%     %%
% 
%     % loat = Ti_c{1}(1,:).*Ti_c{1}(2,:);
%     % figure
%     % hold on
%     % plot(energ_c{1})
%     % plot(loat*max(energ_c{1})/max(loat))
%     % title('Energy')
%     % 
%     % figure
%     % hold on
%     % plot(delay_c{1})
%     % plot(loat*max(delay_c{1})/max(loat))
%     % title('Delay')
% 
%     energ_unr   = cell2mat(energ_c);
%     delay_unr   = cell2mat(delay_c);
%     bu_unr      = cell2mat(bu_all);
%     pu_unr      = cell2mat(Pu_all);
%     Ti_unr      = cell2mat(Ti_c')';
% 
% 
%     % figure
%     % hold on
%     % stairs(energ_unr, 'LineWidth',1.5)
%     % stairs(bu_unr(:,1) * max(energ_unr) )
%     % title(['Sum Energy = ', num2str(sum(energ_unr))])
% 
%     figure
%     tiledlayout(1,3)
%     nexttile
%     hold on
%     stairs(delay_unr, 'LineWidth',1.5, 'DisplayName','Delay')
%     stairs(bu_unr(:,1).*(1 - bu_unr(:,2)).*(1 - bu_unr(:,3)) * max(delay_unr), 'DisplayName','IoT-UAV')
%     legend('show')
%     title(['Sum Delay = ', num2str(sum(delay_unr))])
% 
%     nexttile
%     hold on
%     stairs(delay_unr, 'LineWidth',1.5, 'DisplayName','Delay')
%     stairs(bu_unr(:,2) * max(delay_unr), 'DisplayName','UAV-HAPS')
%     legend('show')
%     title(['Sum Delay = ', num2str(sum(delay_unr))])
% 
%     nexttile
%     hold on
%     stairs(delay_unr, 'LineWidth',1.5, 'DisplayName','Delay')
%     stairs(bu_unr(:,3) * max(delay_unr), 'DisplayName','UAV-LEO')
%     legend('show')
%     title(['Sum Delay = ', num2str(sum(delay_unr))])
% 
%     % ---------------------------------------------------------------------
% 
%     % figure
%     % hold on
%     % stairs(energ_unr(1:(It/U)), 'LineWidth',1.5,'DisplayName','Energy Spent')
%     % stairs(bu_unr(1:(It/U),1) * max(energ_unr(1:(It/U))) ,'DisplayName','IoT-UAV')
%     % stairs(bu_unr(1:(It/U),2) * max(energ_unr(1:(It/U))), '-*' ,'DisplayName','UAV-HAPS')
%     % stairs(bu_unr(1:(It/U),3) * max(energ_unr(1:(It/U))), '-o' ,'DisplayName','UAV-LEO')
%     % legend('show')
%     % title(['Sum Energy (UAV 1) = ', num2str(sum(energ_unr(1:(It/U))))])
% 
%     n_o = 140;
%     n_o = 1;
%     figure
%     hold on
%     stairs(delay_unr(n_o:n_o-1+(It/U)), 'LineWidth',1.5,'DisplayName','Delay')
%     stairs(bu_unr(n_o:n_o-1+(It/U),1) * max(delay_unr(n_o:n_o-1+(It/U))) ,'DisplayName','IoT-UAV')
%     stairs(bu_unr(n_o:n_o-1+(It/U),2) * max(delay_unr(n_o:n_o-1+(It/U))) , '-*','DisplayName','UAV-HAPS')
%     stairs(bu_unr(n_o:n_o-1+(It/U),3) * max(delay_unr(n_o:n_o-1+(It/U))) , '-o','DisplayName','UAV-LEO')
%     legend('show')
%     title(['Sum Delay (UAV 1) = ', num2str(sum(delay_unr(n_o:n_o-1+(It/U))))])
% 
% 
%     %%
% 
%     Phi_all_0     = Phi_all;
%     Phi_vec_0     = Phi_vec;
%     bu_all_0      = bu_all;
%     rho_all_0     = rho_all;
%     F_all_0       = F_all;
%     Pi_all_0      = Pi_all;
%     Pu_all_0      = Pu_all;
%     Ti_unr_0      = Ti_unr;
% 
%     energ_unr_0   = energ_unr;
%     delay_unr_0   = delay_unr;
%     bu_unr_0      = bu_unr;
%     pu_unr_0      = pu_unr;
% 
%     %%
% 
%     Phi_all_1     = Phi_all;
%     Phi_vec_1     = Phi_vec;
%     bu_all_1      = bu_all;
%     rho_all_1     = rho_all;
%     F_all_1       = F_all;
%     Pi_all_1      = Pi_all;
%     Pu_all_1      = Pu_all;
%     Ti_unr_1      = Ti_unr;
% 
%     energ_unr_1   = energ_unr;
%     delay_unr_1   = delay_unr;
%     bu_unr_1      = bu_unr;
%     pu_unr_1      = pu_unr;
% 
%     %%
% 
% 
% 
%     n_o = 140;
%     % n_o = 1;
%     figure
%     hold on
%     stairs(delay_unr_0(n_o:n_o-1+(It/U)), 'LineWidth',1.5,'DisplayName','No Offloading')
%     stairs(delay_unr_1(n_o:n_o-1+(It/U)), 'LineWidth',1.5,'DisplayName','Full Partition')
%     stairs(delay_unr(n_o:n_o-1+(It/U)), 'LineWidth',1.5,'DisplayName','Per-UAV Partition')
%     legend('show')
%     title(['Sum Delay (UAV 1) = ', num2str(sum(delay_unr(n_o:n_o-1+(It/U))))])
% 
%     %%
%     % close all
% 
% 
%     [ys1, ys2] = sort(delay_unr_0);
% 
%     y1 = delay_unr_0(ys2);
%     y2 = delay_unr_1(ys2);
%     y3 = delay_unr(ys2);
% 
%     % y1 = delay_unr_0;
%     % y2 = delay_unr_1;
%     % y3 = delay_unr;
% 
%     figure
%     hold on
%     plot(y1, 'k', 'LineWidth',2, 'DisplayName',['No Offloading (', num2str(sum(delay_unr_0)), ')' ])
%     plot(y2, 'b--*', 'LineWidth',1.5, 'MarkerSize',1.5, 'DisplayName',['Independent Res. (', num2str(sum(delay_unr_1)), ')' ])
%     plot(y3, 'r--', 'DisplayName',['Full Res. (', num2str(sum(delay_unr)), ')' ])
% 
%     legend('show')
%     legend('Location','best')
% 
% 
%     z1 = bu_unr_0(ys2,:);
%     z2 = bu_unr_1(ys2,:);
%     z3 = bu_unr(ys2,:);
% 
%     % figure
%     % hold on
%     % stairs(y3>y1)
% 
%     figure
%     tiledlayout(2,1)
% 
%     nexttile
%     hold on
%     stairs(y3>y2, 'LineWidth',1.3, 'DisplayName','Higher Delay')
%     stairs(z3(:,2),'--' , 'LineWidth',1.3, 'DisplayName', 'Offloaded to HAPS')
%     legend('show')
%     legend('Location','best')
% 
%     nexttile
%     hold on
%     stairs(y3>y2, 'LineWidth',1.3, 'DisplayName','Higher Delay')
%     stairs(z3(:,3),'--' , 'LineWidth',1.3, 'DisplayName', 'Offloaded to LEO')
%     legend('show')
%     legend('Location','best')
% 
% 
%     delay_rol_0 = reshape(delay_unr_0, It/U, U);
%     delay_rol_1 = reshape(delay_unr_1, It/U, U);
%     delay_rol   = reshape(delay_unr, It/U, U);
% 
% 
% 
%     figure
%     hold on
%     plot(sum(delay_rol_0), 'DisplayName','No Offloading', 'LineWidth',1.5)
%     plot(sum(delay_rol_1), 'DisplayName','Ind. Res.', 'LineWidth',1.5)
%     plot(sum(delay_rol), 'DisplayName','All Res.', 'LineWidth',1.5)
%     legend('show')
%     xlabel('UAVs')
%     ylabel('Delay [s]')
%     title('Sum Delay')
%     grid on
% 
%     %% Feasible task count
% 
%     dtol_rol_0  = reshape(Ti_unr_0(:,3), It/U, U);
%     dtol_rol_1  = reshape(Ti_unr_1(:,3), It/U, U);
%     dtol_rol    = reshape(Ti_unr(:,3), It/U, U);
% 
%     figure
%     hold on
%     plot( delay_unr_0 < Ti_unr_0(:,3), '-*', 'DisplayName','No Offloading', 'LineWidth',1.5 )
%     plot( delay_unr_1 < Ti_unr_1(:,3), '-*', 'DisplayName','Ind. Res.', 'LineWidth',1.5 )
%     plot( delay_unr < Ti_unr(:,3), '-*', 'DisplayName','All Res.', 'LineWidth',1.5 )
%     title('Feasible nodes')
%     legend('show')
% 
%     figure
%     hold on
%     plot( 100*sum(delay_rol_0 <= dtol_rol_0)/(It/U), '-*', 'DisplayName','No Offloading', 'LineWidth',1.5 )
%     plot( 100*sum(delay_rol_1 <= dtol_rol_1)/(It/U), '-*', 'DisplayName','Ind. Res.', 'LineWidth',1.5 )
%     plot( 100*sum(delay_rol <= dtol_rol)/(It/U), '-*', 'DisplayName','All Res.', 'LineWidth',1.5 )
%     title('Percentage of feasible nodes per UAV')
%     legend('show')
% 
% 
% 
% 
% %%
% 


    % save(['./results/res_I/res_U_' ,num2str(U), '_v0.mat'])
    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'], varsToSave{:})

end



%% Minimum power for offloading per ci
% clc, clear, close all
ci = 1:30;
te1 = all_params.Pnu / (norm(all_params.Hiu_c{1}(:,1,1)).^2);
te2 = all_params.Fi./(ci*all_params.Bu);

pi = te1*( 2.^te2 -1 );

semilogy(ci,pi, '-*')
ylabel('p_{min}')
xlabel('c_i')



%%
ci_v = 1:100;
kapi = 1e-27;     
etau = 1e-9;  

f_v = sqrt( etau./( kapi*ci_v ) );

semilogy(ci_v, f_v/(1e6))
ylabel('f_i [MHz]')
xlabel('c_i')
grid on

%%
ci = 20;
kapi = 1e-27;     
etau_v_dB  = linspace(-120, -10, 100);
etau_v = 10.^(etau_v_dB/10);

f_v = sqrt( etau_v./( kapi*ci ) );

loglog(etau_v, f_v/(1e6))
ylabel('f_i [MHz]')
xlabel('etau')
grid on

%%
Fi = 64e6;
y = (Fi^2)*kapi*ci_v(10)


%%

p_dB = linspace(-180, 10, 500);
p = 10.^(p_dB/10);

Bk = 200e6;
gamk = 1e5;

R = Bk*log2( 1 + gamk*p );

semilogx(p, p./R)

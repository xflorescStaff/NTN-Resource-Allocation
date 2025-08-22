%%
clc, clear, close all
rng('default')
% def_pars = {U,  It,     {  Fi,  Fu,  Fhu, Fsu}, ept, {omi, omu, omh, oms},         mTask,   cTask,  tTask, d_max, d_iu};
def_pars   = { 16, 17*16, {64e6, 1e9, 10e9, 1e9}, 0.5, {1e3,   1,   1,   1}, {10e3, 100e3}, {5, 25}, {1, 1},  80e3, 200 };
all_params = init_problem_NUAV_v2(def_pars{:});
structUnrol(all_params);


%% By number of UAVs
clc, clear, close all
rng('default')
lab = 'n3_res_U';
% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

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

%% By number of nodes (4 UAVs)
clc, clear, close all

lab = 'new2_res_I';
% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

% for iVar = 32*4:32*6
for iVar = 32:32*6
    clearvars -except iVar lab
    close all
    % Initialization
    % all_params                  = init_problem_NUAV(4, iVar, 2e9);
    all_params                  = init_problem_NUAV(4, iVar);
    structUnrol(all_params);
    
    % UAV Computation Resource Partitioning
    [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 1); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform)
    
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
        fprintf("\n iVar: %.5f \t u: %i ",iVar, u);
        [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
        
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
        Pu_all{u} = puks;
    end
    
    allVars = who;
    excludeVars = { 'all_params', 'Hiu_c', 'Aus_c', 'Hus_c', 'Auh_c', 'Huh_c', 'A_c'};
    varsToSave = setdiff(allVars, excludeVars);

    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'], varsToSave{:})

end

%% By computation resources available at HAPS
clc, clear, close all

lab = 'new_res_Fh';
lab = 'new2_res_Fh_v2';
lab = 'new2_res_Fh_v3';
% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

for iVar = 1e9:1e8:15e9
    clearvars -except iVar lab
    close all
    % Initialization
    all_params                  = init_problem_NUAV(4, 64, iVar);
    structUnrol(all_params);
    
    % UAV Computation Resource Partitioning
    [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 1); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform)
    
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
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
        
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
        Pu_all{u} = puks;
    end
    allVars = who;
    excludeVars = { 'all_params', 'Hiu_c', 'Aus_c', 'Hus_c', 'Auh_c', 'Huh_c', 'A_c'};
    varsToSave = setdiff(allVars, excludeVars);
    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'], varsToSave{:})

end

%% By computation resources available at LEO
clc, clear, close all

lab = 'new_res_Fs';
lab = 'new2_res_Fs';
lab = 'new2_res_Fs_v2';
% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

% for iVar = 5e8:0.5e8:5e9
for iVar = 1e9:0.5e8:10e9
    clearvars -except iVar lab
    close all
    % Initialization
    all_params                  = init_problem_NUAV(4, 64, 1e9, iVar);
    structUnrol(all_params);
    
    % UAV Computation Resource Partitioning
    [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 1); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform)
    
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
        fprintf("\n iVar: %.5f \t u: %i ",iVar, u);
        [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
        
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
        Pu_all{u} = puks;
    end
    allVars = who;
    excludeVars = { 'all_params', 'Hiu_c', 'Aus_c', 'Hus_c', 'Auh_c', 'Huh_c', 'A_c'};
    varsToSave = setdiff(allVars, excludeVars);
    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'], varsToSave{:})

end


%% By computation resources available at HAPS
clc, clear, close all

lab = 'res_Fh_v1';
% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

for iVar = 1e9:1e8:10e9
    clearvars -except iVar lab
    close all
    % Initialization
    all_params                  = init_problem_NUAV(4, 64, iVar);
    structUnrol(all_params);
    
    % UAV Computation Resource Partitioning
    [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 1); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform)
    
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
        fprintf("\n iVar: %.5f \t u: %i ",iVar, u);
        [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));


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


        Phi_vi
        Phi_all{u} = Phi_vi;
        Phi_vec(u) = Phi_vi(end);
        bu_all{u} = bu;
        rho_all{u} = rho;
        F_all{u} = F;
        Pi_all{u} = piuloc;
        Pu_all{u} = puks;
    end

    % Check if the folder exists, and if not, create it
    if ~exist(['./results/',lab], 'dir')
        mkdir(['./results/',lab]);
    end

    allVars = who;
    excludeVars = { 'all_params', 'Hiu_c', 'Aus_c', 'Hus_c', 'Auh_c', 'Huh_c', 'A_c'};
    varsToSave = setdiff(allVars, excludeVars);
    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'], varsToSave{:})

end



%% By computing resources at LEO and HAPS
clc, clear, close all

lab = 'new_res_Fh_Fs';
lab = 'new_res_Fh_Fs_lowtasks';
lab = 'new_res_Fh_Fs_lowtasks_v2';
lab = 'new_res_Fh_Fs_lowtasks_v3';
lab = 'new_res_Fh_Fs_lowtasks_v4';
lab = 'new2_res_Fh_Fs';
lab = 'new2_res_Fh_Fs_v3';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

% x1Var_v = 10e8:2e8:100e8;
x1Var_v = 5e7:5e7:300e7;
x2Var_v = 5e7:5e7:300e7;

x1Var_v = 5e6:5e6:300e7;
x2Var_v = 5e6:5e6:300e7;

% xin = 1e7;
% xo  = 4e9;


xin = 5e9;
xo  = 15e9;

xin_l = log10(xin);
xo_l  = log10(xo);
t_v_l = linspace(xin_l,xo_l,50);
t_v   = 10.^t_v_l;

x1Var_v = t_v;
x2Var_v = t_v;



for iVar1 = x1Var_v
    for iVar2 = x2Var_v
    
        clearvars -except iVar1 iVar2 x1Var_v x2Var_v lab
        close all
        % Initialization
        % all_params                  = init_problem_NUAV(4, 32*4, iVar1, iVar2);
        all_params                  = init_problem_NUAV(4, 64, iVar1, iVar2);
        structUnrol(all_params);
        
        % UAV Computation Resource Partitioning
        [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 1); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform)
        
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
            fprintf("\n");
            fprintf("\n iVar1: %.5f \t iVar2: %.5f \t u: %i ",iVar1,iVar2, u);
            [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
            [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
            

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
            Pu_all{u} = puks;
        end
        fprintf("\nxval: %i \t xval2: %i \t Phi: %4f\n", iVar1, iVar2,sum(Phi_vec) );

        allVars     = who;
        excludeVars = { 'all_params', 'Hiu_c', 'Aus_c', 'Hus_c', 'Auh_c', 'Huh_c', 'A_c'};
        varsToSave  = setdiff(allVars, excludeVars);
        
        save(['./results/', lab, '/', lab, '_' ,num2str(iVar1) ,'-', num2str(iVar2), '_v0.mat'], varsToSave{:})
    
    end
end



%% By ept
clc, clear, close all

lab = 'new2_res_ept';
% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

xin = 1e-5;
xo  = 0.5;
xin_l = log10(xin);
xo_l  = log10(xo);
t_v_l = linspace(xin_l,xo_l,1000);
t_v_1   = 10.^t_v_l;
t_v_2   = 1-t_v_1(end-1:-1:1);

xVar_v = [t_v_1, t_v_2];

% xVar_v = 1e-5:5e-5:(1-1e-5);

for iVar = xVar_v
    clearvars -except iVar lab
    close all
    % Initialization
    all_params                  = init_problem_NUAV(4, 64, 6e9, 10e9, iVar);
    structUnrol(all_params);
    
    % UAV Computation Resource Partitioning
    [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 1); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform)
    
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
        fprintf("\n iVar: %.6f \t u: %i ",iVar, u);
        [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
        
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
        Pu_all{u} = puks;
    end

    allVars = who;
    excludeVars = { 'all_params', 'Hiu_c', 'Aus_c', 'Hus_c', 'Auh_c', 'Huh_c', 'A_c'};
    varsToSave = setdiff(allVars, excludeVars);
    
    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'], varsToSave{:})

end




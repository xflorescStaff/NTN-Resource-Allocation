%%

%% By number of UAVs
clc, clear, close all

lab = 'new2_res_U';
% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

for iVar = 1:32
    clearvars -except iVar lab    
    close all
    % Initialization
    all_params                  = init_problem_NUAV(iVar, 64, 2e9);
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




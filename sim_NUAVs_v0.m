%% By number of UAVs
clc, clear, close all

for iVar = 1:64
    clearvars -except iVar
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
    
    for u=1:U
        [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
        Phi_vi
        Phi_all{u} = Phi_vi;
        Phi_vec(u) = Phi_vi(end);
        bu_all{u} = bu;
        rho_all{u} = rho;
        F_all{u} = F;
        Pi_all{u} = piuloc;
        Pu_all{u} = puks;
    end
    
    save(['./results/res_I/res_U_' ,num2str(U), '_v0.mat'])

end

%% By number of nodes (4 UAVs)
clc, clear, close all

lab = 'res_I';

for iVar = 8:32*6
    clearvars -except iVar lab
    close all
    % Initialization
    all_params                  = init_problem_NUAV(4, iVar, 2e9);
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
    
    for u=1:U
        [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
        Phi_vi
        Phi_all{u} = Phi_vi;
        Phi_vec(u) = Phi_vi(end);
        bu_all{u} = bu;
        rho_all{u} = rho;
        F_all{u} = F;
        Pi_all{u} = piuloc;
        Pu_all{u} = puks;
    end
    
    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'])

end

%% By computation resources available at HAPS
clc, clear, close all

lab = 'res_Fh';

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
    
    for u=1:U
        [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
        Phi_vi
        Phi_all{u} = Phi_vi;
        Phi_vec(u) = Phi_vi(end);
        bu_all{u} = bu;
        rho_all{u} = rho;
        F_all{u} = F;
        Pi_all{u} = piuloc;
        Pu_all{u} = puks;
    end
    
    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'])

end

%% By computation resources available at HAPS
clc, clear, close all

lab = 'res_Fh';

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
    
    for u=1:U
        [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
        Phi_vi
        Phi_all{u} = Phi_vi;
        Phi_vec(u) = Phi_vi(end);
        bu_all{u} = bu;
        rho_all{u} = rho;
        F_all{u} = F;
        Pi_all{u} = piuloc;
        Pu_all{u} = puks;
    end
    
    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'])

end



%% By computing resources at LEO and HAPS
clc, clear, close all

lab = 'res_Fh_Fs';

x1Var_v = 1e9:1e8:10e9;
x2Var_v = 5e8:1e7:3e9;


for iVar1 = x1Var_v
    for iVar2 = x2Var_v
    
        clearvars -except iVar1 iVar2 x1Var_v x2Var_v lab
        close all
        % Initialization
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
        
        for u=1:U
            [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
            [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
            Phi_vi
            Phi_all{u} = Phi_vi;
            Phi_vec(u) = Phi_vi(end);
            bu_all{u} = bu;
            rho_all{u} = rho;
            F_all{u} = F;
            Pi_all{u} = piuloc;
            Pu_all{u} = puks;
        end
        fprintf("xval: %i \t xval2: %i \t Phi: %4f\n", iVar1, iVar2,sum(Phi_vec) );
        
        save(['./results/', lab, '/', lab, '_' ,num2str(iVar1) ,'-', num2str(iVar2), '_v0.mat'])
    
    end
end



%% By ept
clc, clear, close all

lab = 'res_ept';



for iVar = 0.05:0.05:0.95
    clearvars -except iVar lab
    close all
    % Initialization
    all_params                  = init_problem_NUAV(4, 64, 2e9, 2.2e9, iVar);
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
    
    for u=1:U
        [F, bu, rho, piuloc, Riub]  = initVars(    sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, etau, ru_v(:,u), rs, Hiu_c{u});
        [bu, rho, puks, F, Phi_vi]  = solve_BCD_v0(sys_params_c{u}, sys_res_c{u}, F, piuloc, Riub, Ti_c{u}, epe, ept, kapi, etau, Huh_c{u}, Hus_c{u}, tus_v(u));
        Phi_vi;
        Phi_all{u} = Phi_vi;
        Phi_vec(u) = Phi_vi(end);
        bu_all{u} = bu;
        rho_all{u} = rho;
        F_all{u} = F;
        Pi_all{u} = piuloc;
        Pu_all{u} = puks;
    end
    
    save(['./results/', lab, '/', lab, '_' ,num2str(iVar), '_v0.mat'])

end
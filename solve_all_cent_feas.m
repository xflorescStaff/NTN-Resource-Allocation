function [eval_vars, opti_vars] = solve_all_cent_feas(all_params)

    structUnrol(all_params);
    
    % Sys params
    [~, ~, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, 4); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform, 4: no partition)
    
    % Inits
    delay_c     = {};
    energ_c     = {};
    Phi_all     = {};
    Phi_vec     = [];

    bu_all      = cell(U,1);
    rho_all     = cell(U,1);
    alc_all     = cell(U,1);
    
    F_v         = cell(U,1);
    piuloc_v    = cell(U,1);
    puks_v      = cell(U,1);
    Riub_v      = cell(U,1);
    Ruh_v       = cell(U,1);
    Rus_v       = cell(U,1);

    
    % Get local powers and resources of all UAVs
    for u=1:U
        [F_v{u}, piuloc_v{u}, puks_v{u}, Riub_v{u}, Ruh_v{u}, Rus_v{u}, alc_all{u}]  = initVars_cent_u(sys_params_c{u}, sys_res_c{u}, Ti_c{u}, epe, ept, kapi, Hiu_c{u}, Huh_c{u}, Hus_c{u}, tus_v(u));
        bu_all{u} = zeros(I_v(u),3);
        rho_all{u} = zeros(I_v(u),B);
    end
    
    


    % figure; plot( cat(1,Ruh_v{:})); hold on ;plot( cat(1,Rus_v{:})); set(gca, 'YScale', 'log'); title(['d_max = ', num2str(all_params.d_max)]);
        % Save performance metrics
        ti_ui =  uhs_ti_v(F_v, rho_all, bu_all,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v, all_params);
        ei_ui =  uhs_ei_v(F_v, rho_all, bu_all, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
        [Phi_v, Phi_a] =  uhsf_v(piuloc_v, puks_v, rho_all, bu_all, F_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v, all_params);
        delay_c{end+1} = ti_ui;
        energ_c{end+1} = ei_ui;
        Phi_all{end+1} = Phi_v;
        Phi_vec(end+1) = Phi_a;
    
    % Start centralized greedy algorithm
    all_params.alc_all = alc_all;               % Nodes that are non feasible for local computation
    if alg_adaptive==0
        % [bu_min, rho_min, F_min, Phi_eac_vec, ti_eac_vec, ei_eac_vec] = greedy_solve_cent_feas(piuloc_v, puks_v, Riub_v, Ruh_v, ...
        %                                              Rus_v, B, F_v, Fu, Fhu, Fsu, I_v, ept, epe, etau, kapi, tus_v, Ti_c, all_params, alc_all);
        [bu_min, rho_min, F_min, Phi_eac_vec, ti_eac_vec, ei_eac_vec] = greedy_solve_cent_robust(piuloc_v, puks_v, Riub_v, Ruh_v, ...
                                                     Rus_v, B, F_v, Fu, Fhu, Fsu, I_v, ept, epe, etau, kapi, tus_v, Ti_c, all_params, alc_all);
    else
        [bu_min, rho_min, F_min, Phi_eac_vec, ti_eac_vec, ei_eac_vec] = greedy_solve_cent_noF(piuloc_v, puks_v, Riub_v, Ruh_v, ...
                                                     Rus_v, B, F_v, Fu, Fhu, Fsu, I_v, ept, epe, etau, kapi, tus_v, Ti_c, all_params);
        % [bu_min, rho_min, F_min, Phi_eac_vec, ti_eac_vec, ei_eac_vec] = greedy_solve_cent_robust_noF(piuloc_v, puks_v, Riub_v, Ruh_v, ...
        %                                              Rus_v, B, F_v, Fu, Fhu, Fsu, I_v, ept, epe, etau, kapi, tus_v, Ti_c, all_params, alc_all);
    end
        % Save performance metrics
        delay_c = [delay_c, ti_eac_vec];
        energ_c = [energ_c, ei_eac_vec];
        Phi_all = [Phi_all, Phi_eac_vec];
        Phi_vec = [Phi_vec, sum(Phi_eac_vec)];

        % Save performance metrics
        ti_ui =  uhs_ti_v(F_min, rho_min, bu_min,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v, all_params);
        ei_ui =  uhs_ei_v(F_min, rho_min, bu_min, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
        [Phi_v, Phi_a] =  uhsf_v(piuloc_v, puks_v, rho_min, bu_min, F_min, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v, all_params);
        delay_c{end+1} = ti_ui;
        energ_c{end+1} = ei_ui;
        Phi_all{end+1} = Phi_v;
        Phi_vec(end+1) = Phi_a;

                
    % Computation Frequency optimization
    F_rem_v = opt_solve_F_cent(bu_min, rho_min, Riub_v, Ruh_v, Rus_v, Fu, Fhu, Fsu, tus_v, Ti_c);
    
    % Check which got 0 resources, which are the ones that should be computed locally
    for u =1:U
        ji = find(sum(F_rem_v{u},2)==0);      % Find unfeasible nodes by frequency
        bu_min{u}(ji,:) = 0;                    % Remove the allocation
        rho_min{u}(ji,:) = 0;
        F_v{u}(:,2:4) = F_rem_v{u}(:,2:4);
    end

        % Save performance metrics
        ti_ui =  uhs_ti_v(F_v, rho_min, bu_min,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v, all_params);
        ei_ui =  uhs_ei_v(F_v, rho_min, bu_min, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
        [Phi_v, Phi_a] =  uhsf_v(piuloc_v, puks_v, rho_min, bu_min, F_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v, all_params);
        delay_c{end+1} = ti_ui;
        energ_c{end+1} = ei_ui;
        Phi_all{end+1} = Phi_v;
        Phi_vec(end+1) = Phi_a;
    
    
    % UAV power optimization
    for u = 1:U
        [pho, pso]  = uhs_solve_p(bu_min{u}(:,2), bu_min{u}(:,3), rho_min{u}, F_v{u}, Huh_c{u}, Hus_c{u}, Riub_v{u}, Ti_c{u}, ept, epe, Pnh, Pns, Pu, Bh, Bs, tus_v(u));
        puks_v{u}(1)     = pho;
        puks_v{u}(2)     = pso;
    
        Gh   = (max(svd(Huh_c{u}))^2);
        Gs   = (max(svd(Hus_c{u}))^2);
        Ruh_v{u}  = Bh*log2( 1 + ( pho.*Gh/Pnh ) );
        Rus_v{u}  = Bs*log2( 1 + ( pso.*Gs/Pns ) );
    end
    

        % Save performance metrics
        ti_ui =  uhs_ti_v(F_v, rho_min, bu_min,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v, all_params);
        ei_ui =  uhs_ei_v(F_v, rho_min, bu_min, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
        [Phi_v, Phi_a] =  uhsf_v(piuloc_v, puks_v, rho_min, bu_min, F_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v, all_params);
        delay_c{end+1} = ti_ui;
        energ_c{end+1} = ei_ui;
        Phi_all{end+1} = Phi_v;
        Phi_vec(end+1) = Phi_a;
        
        eval_vars.delay_c = delay_c;
        eval_vars.energ_c = energ_c;
        eval_vars.Phi_all = Phi_all;
        eval_vars.Phi_vec = Phi_vec;

        opti_vars.bu        =   bu_min;
        opti_vars.rho_min   =   rho_min;
        opti_vars.F_v       =   F_v;
        opti_vars.piuloc_v  =   piuloc_v;
        opti_vars.puks_v    =   puks_v;

        

end
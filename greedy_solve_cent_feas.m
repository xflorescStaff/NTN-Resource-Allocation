function [bu_min_v, rho_min_v, F_min_v, Phi_eac_vec, ti_eac_vec, ei_eac_vec] = greedy_solve_cent_feas(piuloc_v, puks_v, Riub_v, Ruh_v, ...
                                                     Rus_v, B, F_v, Fu, Fhu, Fsu, I_v, ept, epe, etau, kapi, tus_v, Ti_c, all_params, ...
                                                     alc_all, snc_inds, rho_b_opc)
    % This version of the QTCAJOSA algorithm considers initializations for
    % all the nodes in the system, but only nodes in snc_inds will be
    % chosen for offloading
    % Also, there is an initial allocation given by rho_b_opc

    global debug_

    % Parameters
    Phi_min     = 1e12;
    U           = size(piuloc_v,1);
    
    
    % Initializations
    beth_v          = cell(U,1);
    bets_v          = cell(U,1);
    rho_v           = cell(U,1);
    Vv_v            = cell(U,1);
    vh_v            = cell(U,1);
    vs_v            = cell(U,1);
    bu_v            = cell(U,1);
    bu_min_v        = cell(U,1);
    rho_min_v       = cell(U,1);
    F_min_v           = cell(U,1);

    
    % Initializations oooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooooo
    % All logic change is performed here
    for u=1:U
        beth_v{u}          = zeros(I_v(u),1);
        bets_v{u}          = zeros(I_v(u),1);
        vh_v{u}            = ones(I_v(u),1);
        vs_v{u}            = ones(I_v(u),1);
        % F_min_v{u}           = zeros(size(F_v{u}));
        % F_min_v{u}(:,1)      = F_v{u}(:,1);
        
        % Inits by previous allocations --- % S% oooooooooooooooooooooooooooooooooooooooooo
        F_min_v{u}          = F_v{u};
        rho_v{u}            = rho_b_opc{u};          % From previous allocations
        
        [i_inf, b_inf]      = find(rho_b_opc{u} ==1);
        Vv_v{u}             = ones(I_v(u),B);
        Vv_v{u}(i_inf,:)    = Inf;                  % Block previous allocations
        Vv_v{u}(:,b_inf)    = Inf;                  % Block previous channels

        % Now, include all nodes not in snc_inds{u}
        Vv_v{u}(setdiff(1:I_v(u), snc_inds{u}),:)    = Inf;            % this makes it so that nodes not included in snc_inds{u} are not considered for offloading
                                                    % But, the frequency init is still done considering those

        % Vv_v{u}            = rho_b_opc{u}*Inf;      % Block previous allocations
        % Vv_v{u}(isnan(Vv_v{u})) = 0;                % Housekeeping
        bu_v{u}            = zeros(I_v(u),3);
        bu_v{u}(:,1)       = sum(rho_b_opc{u},2);   % From previous allocations
        bu_min_v{u}        = bu_v{u};
        rho_min_v{u}       = rho_v{u};
    end

    % Fun  = Fu*ones(U,1);                                                        %******************************************
    if size(Fu,1) == 1
        Fun  = Fu*ones(U,1);
    else
        Fun = Fu;
    end

    Fhun = Fhu;
    Fsun = Fsu;
    Ii = 0;

    Phi_all_vec     = [];       % Store totals for objective function
    Phi_eac_vec     = [];       % Store objective function of each UAV
    [Phi_v, Phi_all] =  uhsf_v(piuloc_v, puks_v, rho_v, bu_v, F_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v, all_params );
    Phi_all_vec = [Phi_all_vec, Phi_all];
    Phi_eac_vec = [Phi_eac_vec, Phi_v];

    ti_eac_vec = {};
    ei_eac_vec = {};
    ti_ui =  uhs_ti_v(F_v, rho_v, bu_v,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v, all_params);
    ei_ui =  uhs_ei_v(F_v, rho_v, bu_v, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
    ti_eac_vec{end+1} = ti_ui;
    ei_eac_vec{end+1} = ei_ui;

    Fn_v = cell(U,1);

   % pause() 

    while 1==1
        % Per-UAV Inits
        % Vv_v{15}
        [min_val_u, min_val_h, min_val_s] = deal(zeros(U,1));
        [min_ind_u, min_ind_h, min_ind_s] = deal(zeros(U,1));
        [ind_i_u,   ind_i_h,   ind_i_s]   = deal(zeros(U,1));
        [ind_b_u,   ind_b_h,   ind_b_s]   = deal(zeros(U,1));

        [beth_b_v, bets_b_v, rho_b_v]     = deal(beth_v, bets_v, rho_v);
        
        % New Computation Init Method----------------
        global deltF;
        if isempty(deltF)||deltF==0
            delt_UF_h = Fhun*ones(1,U);
            delt_UF_s = Fsun*ones(1,U);
        else
            switch deltF
                case 1
                    butot = sum( cat(1,bu_v{:})==0) ;
                    delt_UF_h   = (U*Fhun/butot(1))*ones(1,U);
                    delt_UF_s   = (U*Fsun/butot(1))*ones(1,U);
                case 2
                    Iu = all_params.It/U;
                    chou = zeros(Iu,U);
                    for u=1:U
                        chou(:,u) = sqrt(Ti_c{u}(1,:).*Ti_c{u}(2,:)./Ti_c{u}(3,:))'.*(bu_v{u}(:,1)==0);
                    end
                    Nu = U;
                    delt_UF_h = (sum(chou,1)/sum(sum(chou,1)))*Nu*Fhun;
                    delt_UF_s = (sum(chou,1)/sum(sum(chou,1)))*Nu*Fsun;
                case 3
                    Iu = all_params.It/U;
                    chou = zeros(Iu,U);
                    for u=1:U
                        chou(:,u) = sqrt(Ti_c{u}(1,:).*Ti_c{u}(2,:)./Ti_c{u}(3,:))'.*(bu_v{u}(:,1)==0);
                    end
                    Nu = sum(chou(:))/max(chou(:));                             % Factor for which to expand resources for advertising
                    delt_UF_h = (sum(chou,1)/sum(sum(chou,1)))*Nu*Fhun;
                    delt_UF_s = (sum(chou,1)/sum(sum(chou,1)))*Nu*Fsun;
                case 4
                    Iu = all_params.It/U;
                    chou = zeros(Iu,U);
                    for u=1:U
                        chou(:,u) = sqrt(Ti_c{u}(1,:).*Ti_c{u}(2,:)./Ti_c{u}(3,:))'.*(bu_v{u}(:,1)==0);
                    end
                    alp_Nu = 1/max( sum(chou>0,1) );                            % Maximum proportion of resources to be allocated to a single task
                    Nu = sum(chou(:))/max(chou(:)) * alp_Nu;                    % Factor for which to expand resources for advertising (accounting with alp_Nu)
                    delt_UF_h = (sum(chou,1)/sum(sum(chou,1)))*Nu*Fhun;         
                    delt_UF_s = (sum(chou,1)/sum(sum(chou,1)))*Nu*Fsun;
                case 5
                    Iu = all_params.It/U;
                    chou = zeros(Iu,U);
                    for u=1:U
                        chou(:,u) = sqrt(Ti_c{u}(1,:).*Ti_c{u}(2,:)./Ti_c{u}(3,:))'.*(bu_v{u}(:,1)==0);
                    end
                    Nu = min(sum(chou(:))/max(chou(:)), U);                     % Choose U unless it goes under
                    delt_UF_h = (sum(chou,1)/sum(sum(chou,1)))*Nu*Fhun;
                    delt_UF_s = (sum(chou,1)/sum(sum(chou,1)))*Nu*Fsun;

                otherwise
                    fprintf('Not valid resource iniit per UAV!');
            end
        end
        
        % -------------------------------------------

        for u = 1:U
            
            % [Fn_v{u}, F_vec, inds_u] = greedy_step_u(Ti_c{u}, bu_v{u}, Riub_v{u}, Ruh_v{u}, Rus_v{u}, piuloc_v{u}, puks_v{u}, Vv_v{u}, vh_v{u}, vs_v{u},...
            %              F_v{u}, Fun(u), Fhun, Fsun, tus_v(u), epe, ept, etau, kapi);

            [Fn_v{u}, F_vec, inds_u] = greedy_step_u(Ti_c{u}, bu_v{u}, Riub_v{u}, Ruh_v{u}, Rus_v{u}, piuloc_v{u}, puks_v{u}, Vv_v{u}, vh_v{u}, vs_v{u},...
                         F_v{u}, Fun(u), delt_UF_h(u), delt_UF_s(u), tus_v(u), epe, ept, etau, kapi);

            % [Fn_v{u}, F_vec, inds_u] = greedy_step_u_robust(Ti_c{u}, bu_v{u}, Riub_v{u}, Ruh_v{u}, Rus_v{u}, piuloc_v{u}, puks_v{u}, Vv_v{u}, vh_v{u}, vs_v{u},...
            %              F_v{u}, Fun(u), Fhun, Fsun, tus_v(u), epe, ept, etau, kapi, snc_inds{u});
            
            
            [min_val_u(u), min_val_h(u), min_val_s(u)] = deal(inds_u.min_vals_u(1),inds_u.min_vals_u(2), inds_u.min_vals_u(3));
            [min_ind_u(u), min_ind_h(u), min_ind_s(u)] = deal(inds_u.min_inds_u(1),inds_u.min_inds_u(2), inds_u.min_inds_u(3));
            [ind_i_u(u),   ind_i_h(u),   ind_i_s(u)]   = deal(inds_u.inds_i_u(1),  inds_u.inds_i_u(2),   inds_u.inds_i_u(3)  );
            [ind_b_u(u),   ind_b_h(u),   ind_b_s(u)]   = deal(inds_u.inds_b_u(1),  inds_u.inds_b_u(2),   inds_u.inds_b_u(3)  );
            
            if isempty(deltF)||deltF==0
                [Fun(u), Fhun, Fsun] = deal(F_vec(1), F_vec(2), F_vec(3));
            end
            
        end

        min_val_all = [min_val_u, min_val_h, min_val_s];
        min_ind_all = [min_ind_u, min_ind_h, min_ind_s];
        ind_i_all   = [ind_i_u, ind_i_h, ind_i_s];
        ind_b_all   = [ind_b_u, ind_b_h, ind_b_s];
        
        % Get best remote allocation
        [min_val,  min_i_a]   = min(min_val_all,[],"all");              % Best allocation (minimum)
        
        [ind_u,  ind_k]       = ind2sub(size(min_val_all),min_i_a);     % Get UAV of the allocation and computing node
        min_ind = min_ind_all(ind_u, ind_k);                            % Get index
        ind_i   = ind_i_all(ind_u, ind_k);                              % Get user index
        ind_b   = ind_b_all(ind_u, ind_k);                              % Get subchannel index

        ind_lin = ind_k - 1;                        % Convention from what I've been doing

        if min_val < 0
            rho_b_v{ind_u}(ind_i,ind_b)    = 1;
            if      ind_lin==0          % Allocated to UAV
                if debug_
                    fprintf("Assigned to UAV\t min_val = %5f\n", min_val)
                end
            elseif  ind_lin==1          % Allocated to HAPS
                beth_b_v{ind_u}(ind_i)     = 1;
                if debug_
                    fprintf("Assigned to HAPS\t min_val = %5f\n", min_val)
                end
            elseif  ind_lin==2          % Allocated to LEO
                bets_b_v{ind_u}(ind_i)     = 1;
                if debug_
                    fprintf("Assigned to LEO\t min_val = %5f\n", min_val)
                end
            end
        else
            ind_i   = 0;
            ind_b   = 0;
            ind_lin = 0;
            if debug_
                fprintf("No Assignment!\t min_val = %5f\n", min_val)
            end
        end
        
        % Obtain objective function and delay
        bu_b_v = bu_v;

        bu_b_v{ind_u}(:,1) = sum(rho_b_v{ind_u},2);
        bu_b_v{ind_u}(:,2) = beth_b_v{ind_u};
        bu_b_v{ind_u}(:,3) = bets_b_v{ind_u};
        F_b_v       =  F_min_v;
        if ind_i ~= 0
            F_b_v{ind_u}(ind_i,ind_lin+2) = Fn_v{ind_u}(ind_i,ind_lin+2);
        end

        tdi_v =  uhs_ti_v(F_b_v, rho_b_v, bu_b_v, Riub_v, Ruh_v, Rus_v, Ti_c, tus_v, all_params);

        % If no new assignments occur, finish
        if (ind_i + ind_b + ind_lin == 0)
            % No new allocation performed. Finish.
            % fprintf("\t\t Algorithm Convergence!\t %i nodes allocated\n", Ii);
            break;
        end

        % Check if new assignment is unfeasible
        % if tdi_v{ind_u}(ind_i) > (Ti_c{ind_u}(3,ind_i) + all_params.ta
        if ( ( tdi_v{ind_u}(ind_i) - (Ti_c{ind_u}(3,ind_i) + all_params.ta) ) /(Ti_c{ind_u}(3,ind_i) + all_params.ta) ) > 1e-3
            F_min_a = uhs_getFmin(bu_b_v{ind_u}, Riub_v{ind_u}, Ruh_v{ind_u}, Rus_v{ind_u}, B, tus_v(ind_u), Ti_c{ind_u}); % If the value is negative, allocation is unfeasible.
            Ft = 0;
            switch ind_lin
                case 0
                    Ft = Fun(ind_u);                                          %*********************************************************
                case 1
                    Ft = Fhun;
                case 2
                    Ft = Fsun;
                otherwise
                    fprintf("ERROR!\n");
            end

            if (F_min_a(ind_i,ind_b,ind_lin+1) > Ft)||(F_min_a(ind_i,ind_b,ind_lin+1) <=0)
                % fprintf("No feasibility reached! Blocking!\n");
                if debug_
                    fprintf("X");
                end
                switch ind_lin
                    case 0
                        Vv_v{ind_u}(ind_i,ind_b) = inf;
                    case 1
                        vh_v{ind_u}(ind_i) = inf;
                    case 2
                        vs_v{ind_u}(ind_i) = inf;
                    otherwise
                        fprintf("ERROR!\n");
                end
                continue;
            else
                % fprintf("Feasible computation resource asjustment!\n");
                F_b_v{ind_u}(ind_i,ind_lin+2) = F_min_a(ind_i,ind_b,ind_lin+1);
                % fprintf("Feasibility reached! Assignment!\n");
                if debug_
                    fprintf("o");
                end
            end
            
        end
        
        % If it reaches this line, allocation occurs
        [Phi_v, Phi_all] =  uhsf_v(piuloc_v, puks_v, rho_b_v, bu_b_v, F_b_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v, all_params);
        
            if Phi_all<0
                fprintf("Negative Phi! greedy_solve_cent_feas\n");
                pause()
            end
        
        Phi_all_vec = [Phi_all_vec, Phi_all];
        Phi_eac_vec = [Phi_eac_vec, Phi_v];
        
        Ii = Ii + 1;
        % fprintf("Node Allocated!\n")

        % Save best iteration 
        if( Phi_all < Phi_min ) 
            % fprintf("Min!\n")
            Phi_min     = Phi_all;
            beth_min_v    = beth_b_v;
            bets_min_v    = bets_b_v;
            bu_min_v      = bu_b_v;
            rho_min_v     = rho_b_v;
            F_min_v       = F_b_v;
        end
        
        % Assign to the IoT-UAV link and clean user and band from
        % consideration
        rho_v{ind_u}(ind_i, ind_b) = 1;
        Vv_v{ind_u}(ind_i,:) = inf;
        Vv_v{ind_u}(:,ind_b) = inf;
        
        % Assign the corresponding UAV-HAP or UAV-LEO link
        % Adjust maximum computational resources available
        if      ind_lin==1 % Allocation at HAPS
            beth_v{ind_u}(ind_i) = 1;
            
            if ( Fhun < Fn_v{ind_u}(ind_i,3) )
                if abs(Fhun - Fn_v{ind_u}(ind_i,3))>1
                    fprintf("Negative computation result H! {greedy_solve_cent_noF}\n")
                    pause()
                end
            end

            Fhun            = Fhun - Fn_v{ind_u}(ind_i,3);
            F_min_v{ind_u}(ind_i,3)  = Fn_v{ind_u}(ind_i,3);
        elseif  ind_lin==2 % Allocation at LEO
            bets_v{ind_u}(ind_i) = 1;
            
            if (Fsun - Fn_v{ind_u}(ind_i,4))<0
                if abs(Fsun - Fn_v{ind_u}(ind_i,4))>1
                    fprintf("Negative computation result S! {greedy_solve_cent_noF}\n")
                    pause()
                end
            end
            
            
            Fsun            = Fsun - Fn_v{ind_u}(ind_i,4);
            F_min_v{ind_u}(ind_i,4)  = Fn_v{ind_u}(ind_i,4);
        else % Allocation at UAV
            
            if Fun(ind_u) <Fn_v{ind_u}(ind_i,2)
                if abs(Fun(ind_u) - Fn_v{ind_u}(ind_i,2))>1
                    fprintf("Negative computation result U! {greedy_solve_cent_noF}\n")
                    pause()
                end
            end

            Fun(ind_u)               = Fun(ind_u)  - Fn_v{ind_u}(ind_i,2);
            F_min_v{ind_u}(ind_i,2)  = Fn_v{ind_u}(ind_i,2);
        end

        bu_v{ind_u}(:,1) = sum(rho_v{ind_u},2);
        bu_v{ind_u}(:,2) = beth_v{ind_u};
        bu_v{ind_u}(:,3) = bets_v{ind_u};
            
            bu_outp = zeros(U,3);
            for ul = 1:U
                bu_outp(ul,:) = sum(bu_v{ul});
            end
            % dlmwrite('outputEPT40.csv', [min_val_all, bu_outp], '-append', 'delimiter', ';');
            % dlmwrite('outputEPT40.csv', [0,0,0, sum(bu_outp)], '-append', 'delimiter', ';');
            % dlmwrite('outputEPT40.csv', ['x','x','x','x','x','x'], '-append', 'delimiter', ';');
            % 
            % dlmwrite('outputEPT40_sum.csv', sum(bu_outp), '-append', 'delimiter', ';');

        ti_ui =  uhs_ti_v(F_min_v, rho_v, bu_v,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v, all_params);
        ei_ui =  uhs_ei_v(F_min_v, rho_v, bu_v, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
        ti_eac_vec{end+1} = ti_ui;
        ei_eac_vec{end+1} = ei_ui;

    end

end
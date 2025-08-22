function [bu_min_v, rho_min_v, F_min_v, Phi_eac_vec, ti_eac_vec, ei_eac_vec] = greedy_solve_cent(piuloc_v, puks_v, Riub_v, Ruh_v, ...
                                                     Rus_v, B, F_v, Fu, Fhu, Fsu, I_v, ept, epe, etau, kapi, tus_v, Ti_c, all_params)
    % A centralized version of greedy_solve_ind
    % CHANGES
    % piuloc,   -> piuloc_v
    % puks,     -> puks_v
    % Riub,     -> Riub_v
    % Ruh,      -> Ruh_v
    % Rus,      -> Rus_v
    % B, 
    % F,        -> F_v
    % Fu,
    % Fhu, 
    % Fsu, 
    % I,        -> I_v
    % ept, 
    % epe, 
    % etau, 
    % kapi, 
    % tus, 
    % Ti        -> Ti_c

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
    for u=1:U
        beth_v{u}          = zeros(I_v(u),1);
        bets_v{u}          = zeros(I_v(u),1);
        rho_v{u}           = zeros(I_v(u),B);
        Vv_v{u}            = ones(I_v(u),B);
        vh_v{u}            = ones(I_v(u),1);
        vs_v{u}            = ones(I_v(u),1);
        bu_v{u}            = zeros(I_v(u),3);
        bu_min_v{u}        = bu_v{u};
        rho_min_v{u}       = rho_v{u};
        F_min_v{u}           = zeros(size(F_v{u}));
        F_min_v{u}(:,1)      = F_v{u}(:,1);
    end
    
    if size(Fu,1) == 1
        Fun  = Fu*ones(U,1);
    else
        Fun = Fu;
    end

    % Fun  = Fu*ones(U,1);                                                        %******************************************
    Fhun = Fhu;
    Fsun = Fsu;
    Ii = 0;

    % Phi =                 uhsf(piuloc,   puks,   rho, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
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

    % Iteration over all possible assignations
    while 1==1

        % Per-UAV Inits
        min_val_u   = zeros(U,1);
        min_val_h   = zeros(U,1);
        min_val_s   = zeros(U,1);
        min_ind_u   = zeros(U,1);
        min_ind_h   = zeros(U,1);
        min_ind_s   = zeros(U,1);
        ind_i_u     = zeros(U,1);
        ind_i_h     = zeros(U,1);
        ind_i_s     = zeros(U,1);
        ind_b_u     = zeros(U,1);
        ind_b_h     = zeros(U,1);
        ind_b_s     = zeros(U,1);

        beth_b_v    = beth_v;
        bets_b_v    = bets_v;
        rho_b_v     = rho_v;

        for u = 1:U
            [Fn_v{u}, F_vec, inds_u] = greedy_step_u(Ti_c{u}, bu_v{u}, Riub_v{u}, Ruh_v{u}, Rus_v{u}, piuloc_v{u}, puks_v{u}, Vv_v{u}, vh_v{u}, vs_v{u},...
                         F_v{u}, Fun(u), Fhun, Fsun, tus_v(u), epe, ept, etau, kapi);
            
            [min_val_u(u), min_val_h(u), min_val_s(u)] = deal(inds_u.min_vals_u(1),inds_u.min_vals_u(2), inds_u.min_vals_u(3));
            [min_ind_u(u), min_ind_h(u), min_ind_s(u)] = deal(inds_u.min_inds_u(1),inds_u.min_inds_u(2), inds_u.min_inds_u(3));
            [ind_i_u(u),   ind_i_h(u),   ind_i_s(u)]   = deal(inds_u.inds_i_u(1),  inds_u.inds_i_u(2),   inds_u.inds_i_u(3)  );
            [ind_b_u(u),   ind_b_h(u),   ind_b_s(u)]   = deal(inds_u.inds_b_u(1),  inds_u.inds_b_u(2),   inds_u.inds_b_u(3)  );
            
            [Fun(u), Fhun, Fsun] = deal(F_vec(1), F_vec(2), F_vec(3));
            % % Initializations
            % beth_b    = beth_b_v{u};
            % bets_b    = bets_b_v{u};
            % rho_b     = rho_b_v{u};
            % 
            % Ti      = Ti_c{u};
            % bu      = bu_v{u};
            % Riub    = Riub_v{u};
            % Ruh     = Ruh_v{u};
            % Rus     = Rus_v{u};
            % piuloc  = piuloc_v{u};
            % puks    = puks_v{u};
            % Vv      = Vv_v{u};
            % vh      = vh_v{u};
            % vs      = vs_v{u};
            % 
            % ind_i   =0;
            % ind_b   =0;
            % ind_lin = 0;
            % 
            % di = Ti_c{u}(1,:);
            % ci = Ti_c{u}(2,:);
            % ti = Ti_c{u}(3,:);
            % 
            % % Initialize computation frequencies
            % Fn      = zeros(size(F_v{u}));
            % Fn(:,1) = F_v{u}(:,1);
            % Fn(:,2) = init_F_opt( Ti, Fun(u),  bu(:,1) ); % This function only considers tasks not included in bu(:,1)
            % Fn(:,3) = init_F_opt( Ti, Fhun, bu(:,1) );
            % Fn(:,4) = init_F_opt( Ti, Fsun, bu(:,1) );
            % 
            % Fn_v{u} = Fn;
            % 
            % if sum(Fn<0, 'all')
            %     % Check if it is a matter of precision.
            %     Fnt = Fn(Fn<0);
            %     if max(abs(Fnt)) > 1e-2
            %        fprintf("Negative computation init!\n")
            %         pause() 
            %     else
            %         Fn(Fn<0) = 0; % It's a precision error, correct
            %         if Fun(u)<0; Fun(u)=0; end
            %         if Fhun<0; Fhun=0; end
            %         if Fsun<0; Fsun=0; end
            %     end
            % end
            % 
            % % Compute constants
            %     % IoT - UAV
            % co = (ept*di'.*ci'./ti').*( 1./Fn(:,2) - 1./Fn(:,1) ) + epe*etau*di' - epe*kapi*(Fn(:,1).^2).*di'.*ci'...
            %     +(ept*di'./ti').*(1./Riub) + epe*di'.*piuloc./Riub;
            % 
            %     % UAV - HAPS
            % nh  = (ept*di'.*ci'./ti').*( 1./Fn(:,3) - 1./Fn(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
            %      +(ept*di'     ./Ruh)*( (1./ti)*bu(:,2) ) ...
            %      +(ept*(1./ti')./Ruh)*( di     *bu(:,2) ) ...
            %      +(ept*di'./ti').*(1./Ruh);
            % 
            %     % UAV - LEO
            % ns   = (ept*di'.*ci'./ti').*( 1./Fn(:,4) - 1./Fn(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
            %      +(ept*di'     ./Rus)*( (1./ti)*bu(:,3) ) ...
            %      +(ept*(1./ti')./Rus)*( di     *bu(:,3) ) ...
            %      +(ept*di'./ti').*(1./Rus) ...
            %    + 2*ept*(1./ti')*tus_v(u);
            % 
            % % Form decision matrices
            % Uu           = co;
            % Uu           = Uu .* Vv;
            % Uu(Uu==-Inf)  = Inf;
            % Uu(isnan(Uu)) = Inf;
            % 
            % ubh         = nh;
            % Uvh         = Uu + ubh.*vh;
            % Uvh(Uvh>0)  = 0;
            % Uvh         = Uvh.*(-sign(ubh));
            % Uvh(Uvh==-Inf)  = Inf;
            % Uvh(isnan(Uvh)) = Inf;
            % 
            % ubs         = ns;
            % Uvs         = Uu + ubs.*vs;
            % Uvs(Uvs>0)  = 0;
            % Uvs         = Uvs.*(-sign(ubs));
            % Uvs(Uvs==-Inf)  = Inf;
            % Uvs(isnan(Uvs)) = Inf;
            % 
            % 
            % 
            % % Find greedy IoT-UAV-HAPS minimums
            % 
            % % Best IoT-UAV link
            % [min_val_u(u),  min_ind_u(u)]   = min(Uu,[],"all");
            % [ind_i_u(u),    ind_b_u(u)]     = ind2sub(size(Uu),min_ind_u(u));
            % 
            % % Best UAV-HAP link
            % [min_val_h(u),  min_ind_h(u)]   = min(Uvh,[],"all");
            % [ind_i_h(u),    ind_b_h(u)]     = ind2sub(size(Uvh),min_ind_h(u));
            % 
            % % Best UAV-LEO link
            % [min_val_s(u),  min_ind_s(u)]   = min(Uvs,[],"all");
            % [ind_i_s(u),    ind_b_s(u)]     = ind2sub(size(Uvs),min_ind_s(u));
            
        end

        min_val_all = [min_val_u, min_val_h, min_val_s];
        min_ind_all = [min_ind_u, min_ind_h, min_ind_s];
        ind_i_all   = [ind_i_u, ind_i_h, ind_i_s];
        ind_b_all   = [ind_b_u, ind_b_h, ind_b_s];
        
        % [min_v_a,  min_i_a]   = min(min_val_all,[],"all");
        % [ind_v_i,  ind_v_b]   = ind2sub(size(min_val_all),min_i_a);

        % Get best remote allocation
        [min_val,  min_i_a]   = min(min_val_all,[],"all");              % Best allocation (minimum)
        % if min_val==0
        %     fprintf('eh?')
        % end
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

        % tdi_v =  uhs_ti_v(Fn_v, rho_b_v, bu_b_v, Riub_v, Ruh_v, Rus_v, Ti_c, tus_v);
        tdi_v =  uhs_ti_v(F_b_v, rho_b_v, bu_b_v, Riub_v, Ruh_v, Rus_v, Ti_c, tus_v, all_params);

        
        % If no new assignments occur, finish
        if (ind_i + ind_b + ind_lin == 0)
            % No new allocation performed. Finish.
            % fprintf("\t\t Algorithm Convergence!\t %i nodes allocated\n", Ii);
            break;
        end

        % Check if new assignment is unfeasible
        % Ti_c{ind_u}(3,ind_i)
        if tdi_v{ind_u}(ind_i) > Ti_c{ind_u}(3,ind_i) + all_params.ta
            % print('eeeeeh?')
            % fprintf("Allocation unfeasible... ")
            % F_min_a = uhs_getFmin(bu_b, Riub, Ruh, Rus, B, tus_v, Ti); % If the value is negative, allocation is unfeasible.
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
                % Fn_v{ind_u}(ind_i,ind_lin+2) = F_min_a(ind_i,ind_b,ind_lin+1);
                
                % fprintf("Feasibility reached! Assignment!\n");
                if debug_
                    fprintf("o");
                end
            end
            
        end
        
        % If it reaches this line, allocation occurs
        [Phi_v, Phi_all] =  uhsf_v(piuloc_v, puks_v, rho_b_v, bu_b_v, F_b_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v, all_params);
        % [Phi_v, Phi_all] =  uhsf_v(piuloc_v, puks_v, rho_b_v, bu_b_v, Fn_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v);
        

        % [Phi_v, Phi_all] =  uhsf_v(piuloc_v, puks_v, rho_b_v, bu_b_v, F_b_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v);
        % tdi_v =  uhs_ti_v(F_b_v, rho_b_v, bu_b_v, Riub_v, Ruh_v, Rus_v, Ti_c, tus_v);
        
            if Phi_all<0
                fprintf("Negative Phi!\n");
                pause()
            end
        
        Phi_all_vec = [Phi_all_vec, Phi_all];
        Phi_eac_vec = [Phi_eac_vec, Phi_v];
        % fprintf("\t Phi = %7f\n", Phi)

        Ii = Ii + 1;
        % fprintf("Node Allocated!\n")

        % Save best iteration 
        % tfeas = max(tdi - ti',0);
        if( Phi_all < Phi_min ) 
            % fprintf("Min!\n")
            Phi_min     = Phi_all;
            beth_min_v    = beth_b_v;
            bets_min_v    = bets_b_v;
            bu_min_v      = bu_b_v;
            rho_min_v     = rho_b_v;
            % F_min_v       = Fn_v;
            F_min_v       = F_b_v;
        end
        % bu_min_v, rho_min_v, F_min_v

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
                    fprintf("Negative computation result H!\n")
                    pause()
                end
            end

            Fhun            = Fhun - Fn_v{ind_u}(ind_i,3);
            F_min_v{ind_u}(ind_i,3)  = Fn_v{ind_u}(ind_i,3);
        elseif  ind_lin==2 % Allocation at LEO
            bets_v{ind_u}(ind_i) = 1;
            
            if (Fsun - Fn_v{ind_u}(ind_i,4))<0
                if abs(Fsun - Fn_v{ind_u}(ind_i,4))>1
                    fprintf("Negative computation result S!\n")
                    pause()
                end
            end
            
            
            Fsun            = Fsun - Fn_v{ind_u}(ind_i,4);
            F_min_v{ind_u}(ind_i,4)  = Fn_v{ind_u}(ind_i,4);
        else % Allocation at UAV
            
            if Fun(ind_u) <Fn_v{ind_u}(ind_i,2)
                if abs(Fun(ind_u) - Fn_v{ind_u}(ind_i,2))>1
                    fprintf("Negative computation result U!\n")
                    pause()
                end
            end

            % if (Fun  - Fn(ind_i,2))<0
            %     fprintf("Negative computation result U!\n")
            %     pause()
            % end
            
            
            Fun(ind_u)               = Fun(ind_u)  - Fn_v{ind_u}(ind_i,2);
            F_min_v{ind_u}(ind_i,2)  = Fn_v{ind_u}(ind_i,2);
        end

        % if (Fun<0)|(Fhun<0)|(Fsun<0)
        %     fprintf("Negative computation result!\n")
        %     pause()
        % end

        bu_v{ind_u}(:,1) = sum(rho_v{ind_u},2);
        bu_v{ind_u}(:,2) = beth_v{ind_u};
        bu_v{ind_u}(:,3) = bets_v{ind_u};
        
        % tdi_v =  uhs_ti_v(F_b_v, rho_b_v, bu_b_v, Riub_v, Ruh_v, Rus_v, Ti_c, tus_v);
        % ei_v =   uhs_ei_v(F_v, rho_v, bu_v, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c)

        ti_ui =  uhs_ti_v(F_min_v, rho_v, bu_v,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v, all_params);
        ei_ui =  uhs_ei_v(F_min_v, rho_v, bu_v, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
        ti_eac_vec{end+1} = ti_ui;
        ei_eac_vec{end+1} = ei_ui;
            
        % end
    
        % fprintf("")
    end
    % figure
    % plot(Phi_vec)
end
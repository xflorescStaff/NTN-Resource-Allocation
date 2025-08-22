function [bu_min, rho_min, F_min] = greedy_solve_ind(piuloc, puks, Riub, Ruh, Rus, B, F, Fu, Fhu, Fsu, I, ept, epe, etau, kapi, tus, Ti)
    % 
    global debug_
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    % Parameters
    min_vals    = zeros(min([I,B]),1);
    Phi_min     = 1e12;
    
    
    % Initializations
    beth        = zeros(I,1);
    bets        = zeros(I,1);
    rho         = zeros(I,B);
    Vv          = ones(I,B);
    vh          = ones(I,1);
    vs          = ones(I,1);
    Phi_vec     = [];
    bu          = zeros(I,3);

    bu_min      = bu;
    rho_min     = rho;
        
    F_min       = zeros(size(F));
    F_min(:,1)  = F(:,1);

    Fun = Fu; 
    Fhun = Fhu;  % Fhun = sys_res_c{u}.Fhu
    Fsun = Fsu;  % Fsun = sys_res_c{u}.Fsu
    Ii = 0;

    Phi =   uhsf(piuloc, puks, rho, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
    Phi_vec = [Phi_vec, Phi];
    % Iteration over all possible assignations
    % for Ii = 1:min([I,B])
    while 1==1
        ind_i   =0;
        ind_b   =0;
        ind_lin = 0;

        % Initialize computation frequencies
        Fn = zeros(size(F));
        Fn(:,1) = F(:,1);
        Fn(:,2) = init_F_opt( Ti, Fun,  bu(:,1) ); % This function only considers tasks not included in bu(:,1)
        Fn(:,3) = init_F_opt( Ti, Fhun, bu(:,1) );
        Fn(:,4) = init_F_opt( Ti, Fsun, bu(:,1) );

        if sum(Fn<0, 'all')
            fprintf("Negative computation init!\n")
            pause()
        end

        % Initialize beth, bets and rho
        beth_b    = beth;
        bets_b    = bets;
        rho_b     = rho;

        
        % Compute constants
            % IoT - UAV
        co = (ept*di'.*ci'./ti').*( 1./Fn(:,2) - 1./Fn(:,1) ) + epe*etau*di' - epe*kapi*(Fn(:,1).^2).*di'.*ci'...
            +(ept*di'./ti').*(1./Riub) + epe*di'.*piuloc./Riub;

            % UAV - HAPS
        nh  = (ept*di'.*ci'./ti').*( 1./Fn(:,3) - 1./Fn(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
             +(ept*di'     ./Ruh)*( (1./ti)*bu(:,2) ) ...
             +(ept*(1./ti')./Ruh)*( di     *bu(:,2) ) ...
             +(ept*di'./ti').*(1./Ruh);
        
            % UAV - LEO
        ns   = (ept*di'.*ci'./ti').*( 1./Fn(:,4) - 1./Fn(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
             +(ept*di'     ./Rus)*( (1./ti)*bu(:,3) ) ...
             +(ept*(1./ti')./Rus)*( di     *bu(:,3) ) ...
             +(ept*di'./ti').*(1./Rus) ...
           + 2*ept*(1./ti')*tus;
        
        % Form decision matrices
        U           = co;
        U           = U .* Vv;
        U(U==-Inf)  = Inf;
        U(isnan(U)) = Inf;

        ubh         = nh;
        Uvh         = U + ubh.*vh;
        Uvh(Uvh>0)  = 0;
        Uvh         = Uvh.*(-sign(ubh));
        Uvh(Uvh==-Inf)  = Inf;
        Uvh(isnan(Uvh)) = Inf;

        ubs         = ns;
        Uvs         = U + ubs.*vs;
        Uvs(Uvs>0)  = 0;
        Uvs         = Uvs.*(-sign(ubs));
        Uvs(Uvs==-Inf)  = Inf;
        Uvs(isnan(Uvs)) = Inf;
    
        % Find greedy IoT-UAV-HAPS minimums
        
        % Best IoT-UAV link
        [min_val_u,min_ind_u]   = min(U,[],"all");
        [ind_i_u,ind_b_u]       = ind2sub(size(U),min_ind_u);

        % Best UAV-HAP link
        [min_val_h,min_ind_h]   = min(Uvh,[],"all");
        [ind_i_h,ind_b_h]       = ind2sub(size(Uvh),min_ind_h);

        % Best UAV-LEO link
        [min_val_s,min_ind_s]   = min(Uvs,[],"all");
        [ind_i_s,ind_b_s]       = ind2sub(size(Uvs),min_ind_s);
        
        % Choose the best remote link
        if (min_val_s <= min_val_h)
            min_val = min_val_s;
            min_ind = min_ind_s;
            ind_i   = ind_i_s;
            ind_b   = ind_b_s;
            ind_lin = 2;
        else
            min_val = min_val_h;
            min_ind = min_ind_h;
            ind_i   = ind_i_h;
            ind_b   = ind_b_h;
            ind_lin = 1;
        end
        
        if min_val < 0
            % Set IoT-UAV and UAV-HAPS/LEO decision variables
            rho_b(ind_i,ind_b)    = 1;
            if ind_lin==1
                beth_b(ind_i)     = 1;
                if debug_
                    fprintf("Assigned to HAPS\t min_val = %5f\n", min_val)
                end
            else
                bets_b(ind_i)     = 1;
                if debug_
                    fprintf("Assigned to LEO\t min_val = %5f\n", min_val)
                end
            end
            
        elseif min_val_u < 0
            min_val = min_val_u;
            min_ind = min_ind_u;
            ind_i   = ind_i_u;
            ind_b   = ind_b_u;
            ind_lin = 0;
            rho_b(ind_i,ind_b)    = 1;
            if debug_
                fprintf("Assigned to UAV\t min_val = %5f\n", min_val)
            end
            % fprintf("Assigned to UAV\t min_val = %5f", min_val)
        else
            ind_i   = 0;
            ind_b   = 0;
            ind_lin = 0;
            if debug_
                fprintf("No Assignment!\t min_val = %5f\n", min_val)
                % close all
                % plot(Phi_vec, '*-')
            end
            % fprintf("No Assigned!\t min_val = %5f", min_val)
        end
        
        
        % Obtain objective function and delay
        bu_b = bu;
        bu_b(:,1) = sum(rho_b,2);
        bu_b(:,2) = beth_b;
        bu_b(:,3) = bets_b;
        F_b       =  F_min;
        if ind_i ~= 0
            F_b(ind_i,ind_lin+2) = Fn(ind_i,ind_lin+2);
        end
        
        Phi =   uhsf(piuloc, puks, rho_b, bu_b, F_b, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
        tdi =   uhs_ti(F_b, rho_b, bu_b, Riub, Ruh, Rus, Ti, tus);
        
            if Phi<0
                fprintf("Negative Phi!\n");
                pause()
            end
        
        % fprintf("\t Phi = %7f\n", Phi)

        Phi_vec = [Phi_vec, Phi];
        
        % If no new assignments occur, finish
        if (ind_i + ind_b + ind_lin == 0)
            % No new allocation performed. Finish.
            % fprintf("\t\t Algorithm Convergence!\t %i nodes allocated\n", Ii);
            break;
        end

        % Check if new assignment is unfeasible
        if tdi(ind_i) > ti(ind_i)
            % fprintf("Allocation unfeasible... ")
            F_min_v = uhs_getFmin(bu_b, Riub, Ruh, Rus, B, tus, Ti); % If the value is negative, allocation is unfeasible.
            Ft = 0;
            switch ind_lin
                case 0
                    Ft = Fun;
                case 1
                    Ft = Fhun;
                case 2
                    Ft = Fsun;
                otherwise
                    fprintf("ERROR!\n");
            end

            if (F_min_v(ind_i,ind_b,ind_lin+1) > Ft)||(F_min_v(ind_i,ind_b,ind_lin+1) <=0)
                % fprintf("No feasibility reached! Blocking!\n");
                fprintf("X");
                switch ind_lin
                    case 0
                        Vv(ind_i,ind_b) = inf;
                    case 1
                        vh(ind_i) = inf;
                    case 2
                        vs(ind_i) = inf;
                    otherwise
                        fprintf("ERROR!\n");
                end
                continue;
            else
                % fprintf("Feasible computation resource asjustment!\n");
                Fn(ind_i,ind_lin+2) = F_min_v(ind_i,ind_b,ind_lin+1);
                % fprintf("Feasibility reached! Assignment!\n");
                fprintf("o");
            end
            
        end
        
        % If it reaches this line, allocation occurs
        Ii = Ii + 1;
        % fprintf("Node Allocated!\n")

        % Save best iteration 
        % tfeas = max(tdi - ti',0);
        if( Phi < Phi_min ) 
            % fprintf("Min!\n")
            Phi_min     = Phi;
            beth_min    = beth_b;
            bets_min    = bets_b;
            bu_min      = bu_b;
            rho_min     = rho_b;
        end
        

            % Assign to the IoT-UAV link and clean user and band from
            % consideration
            rho(ind_i, ind_b) = 1;
            Vv(ind_i,:) = inf;
            Vv(:,ind_b) = inf;
            
            % Assign the corresponding UAV-HAP or UAV-LEO link
            % Adjust maximum computational resources available
            if      ind_lin==1 % Allocation at HAPS
                beth(ind_i) = 1;
                
                if ( Fhun < Fn(ind_i,3) )
                    if abs(Fhun - Fn(ind_i,3))>1
                        fprintf("Negative computation result H!\n")
                        pause()
                    end
                end

                Fhun            = Fhun - Fn(ind_i,3);
                F_min(ind_i,3)  = Fn(ind_i,3);
            elseif  ind_lin==2 % Allocation at LEO
                bets(ind_i) = 1;
                
                if (Fsun - Fn(ind_i,4))<0
                    if abs(Fsun - Fn(ind_i,4))>1
                        fprintf("Negative computation result S!\n")
                        pause()
                    end
                end
                
                
                Fsun            = Fsun - Fn(ind_i,4);
                F_min(ind_i,4)  = Fn(ind_i,4);
            else
                
                if Fun <Fn(ind_i,2)
                    if abs(Fun - Fn(ind_i,2))>1
                        fprintf("Negative computation result U!\n")
                        pause()
                    end
                end

                % if (Fun  - Fn(ind_i,2))<0
                %     fprintf("Negative computation result U!\n")
                %     pause()
                % end
                
                
                Fun             = Fun  - Fn(ind_i,2);
                F_min(ind_i,2)  = Fn(ind_i,2);
            end

            % if (Fun<0)|(Fhun<0)|(Fsun<0)
            %     fprintf("Negative computation result!\n")
            %     pause()
            % end
    
            bu(:,1) = sum(rho,2);
            bu(:,2) = beth;
            bu(:,3) = bets;
            
            
            

        % end
    
        % fprintf("")
    end
    % figure
    % plot(Phi_vec)
end
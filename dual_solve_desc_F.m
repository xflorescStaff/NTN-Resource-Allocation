function [bu_min, rho_min, F_min] = dual_solve_desc_F(piuloc, puks, Riub, Ruh, Rus, B, F, Fun, Fhun, Fsun, I, ept, epe, etau, kapi, tus, Ti)
    % Fun = Fu; Fhun = Fhu; Fsun = Fsu;
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    % Parameters
    nDual       = 1000;
    tn          = 1;
    min_vals    = zeros(nDual,min([I,B]));
    lam_v       = zeros(nDual,min([I,B]),I );
    Phi_min     = 1e12;
    
    % Initializations
    beth        = zeros(I,1);
    bets        = zeros(I,1);
    rho         = zeros(I,B);
    Vv          = ones(I,B);
    Phi_vec     = [];
    bu          = zeros(I,3);

    bu_min      = bu;
    rho_min     = rho;
        
    F_min       = zeros(size(F));
    F_min(:,1)  = F(:,1);
    
    % Iteration over all possible assignations
    for Ii = 1:min([I,B])
        
        % Initialize dual variables
        lam         = 0*ones(I,1);
        lamprev     = lam;

        % Initialize computation frequencies
        Fn = zeros(size(F));
        Fn(:,1) = F(:,1);
        Fn(:,2) = init_F_opt( Ti, Fun,  bu(:,1) );
        Fn(:,3) = init_F_opt( Ti, Fhun, bu(:,1) );
        Fn(:,4) = init_F_opt( Ti, Fsun, bu(:,1) );

        % Fn
        % Fsum = sum(Fn)
        % if (Fsum(3) < Fsum(2))||(Fsum(4) < Fsum(2))
        %     pause()
        % end
        
        % Dual subgradient ascend iterations
        for id = 1:nDual
            % Initialize beth, bets and rho
            beth_b    = beth;
            bets_b    = bets;
            rho_b     = rho;
    
            
            % Compute constants
                % IoT - UAV
            bt = di'.*ci'./Fn(:,1);
            ct = di'.*ci'.*( 1./Fn(:,2) - 1./Fn(:,1) ) + di'./Riub;
            co = (ept*di'.*ci'./ti').*( 1./Fn(:,2) - 1./Fn(:,1) ) + epe*etau*di' - epe*kapi*(Fn(:,1).^2).*di'.*ci'...
                + (ept*di'./ti').*(1./Riub) + epe*di'.*piuloc./Riub;

                % UAV - HAPS
            nh  = (ept*di'.*ci'./ti').*( 1./Fn(:,3) - 1./Fn(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
                 +(ept*di'./Ruh)*( (1./ti)*bu(:,2) ) ...
                 +(ept*(1./ti')./Ruh)*( di*bu(:,2) );
            
            nth = di'.*ci'.*( 1./Fn(:,3) - 1./Fn(:,2) ) + (1./Ruh)*(di*bu(:,2)) ; 
            
                % UAV - LEO
            ns   = (ept*di'.*ci'./ti').*( 1./Fn(:,4) - 1./Fn(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
                 +(ept*di'./Rus)*( (1./ti)*bu(:,3) ) ...
                 +(ept*(1./ti')./Rus)*( di*bu(:,3) ) ...
                 + 2*ept*(1./ti')*tus;
            
            nts  = di'.*ci'.*( 1./Fn(:,4) - 1./Fn(:,2) ) + (1./Rus)*(di*bu(:,3)) + 2*tus; 
            
            % Form decision matrices
            U           = co + lam.*ct;
            U           = U .* Vv;
            U(U==-Inf)  = Inf;
            U(isnan(U)) = Inf;
    
            ubh         = nh + lam.*nth + (di'/Ruh)*lam'*bu(:,2);
            Uvh         = U + ubh;
            Uvh(Uvh>0)  = 0;
            Uvh         = Uvh.*(-sign(ubh));
            Uvh(isnan(Uvh)) = Inf;
    
            ubs         = ns + lam.*nts + (di'/Rus)*lam'*bu(:,3);
            Uvs         = U + ubs;
            Uvs(Uvs>0)  = 0;
            Uvs         = Uvs.*(-sign(ubs));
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
                % U(ind_i,:)      = inf;
                % Set IoT-UAV and UAV-HAPS/LEO decision variables
                rho_b(ind_i,ind_b)    = 1;
                if ind_lin==1
                    beth_b(ind_i)     = 1;
                    fprintf("Assigned to HAP\t min_val = %5f\n", min_val)
                else
                    bets_b(ind_i)     = 1;
                    fprintf("Assigned to LEO\t min_val = %5f\n", min_val)
                end
                
            elseif min_val_u < 0
                min_val = min_val_u;
                min_ind = min_ind_u;
                ind_i   = ind_i_u;
                ind_b   = ind_b_u;
                ind_lin = 0;
                rho_b(ind_i,ind_b)    = 1;
                fprintf("Assigned to UAV\t min_val = %5f\n", min_val)
            else
                ind_i   = 0;
                ind_b   = 0;
                ind_lin = 0;
                fprintf("No Assigned!\t min_val = %5f\n", min_val)
            end
            
            % Update dual variables
            for i = 1:I
                deli = bt(i) + ct(i,:)*rho(i,:)' ...
                    + beth_b(i)*nth(i) ...
                    + (bu(i,2)/Ruh)*( di*(beth_b - bu(:,2)) ) ...
                    + bets_b(i)*nts(i) ...
                    + (bu(i,3)/Rus)*( di*(bets_b - bu(:,3)) );
                lam(i) = max(lam(i) + tn*(deli - ti(i)), 0 );
            end
            
            % Obtain objective function and delay
            bu_b = bu;
            bu_b(:,1) = sum(rho_b,2);
            bu_b(:,2) = beth_b;
            bu_b(:,3) = bets_b;
            
            Phi =  uhsf(piuloc, puks, rho_b, bu_b, Fn, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
            tdi = uhs_ti(Fn, rho_b, bu_b, Riub, Ruh, Rus, Ti, tus);
            
                if Phi<0
                    pause()
                end
    
            Phi_vec = [Phi_vec, Phi];
            
            % Save best iteration (if feasible)
            tfeas = max(tdi - ti',0);
            if( (sum(tfeas) == 0)&( Phi < Phi_min ) )
                Phi_min     = Phi;
                beth_min    = beth_b;
                bets_min    = bets_b;
                bu_min      = bu_b;
                rho_min     = rho_b;
            end
            lam_v(id, Ii,:) = lam;
            
            % Check for convergence (changes of dual variables from previous iteration to this one to zero)
            if ( max(abs((lamprev - lam)./lamprev)) <1e-5 )||( prod(lamprev == lam) )
                fprintf("n = %i\t id = %i \t Convergence!\t\t Min. val= %.8f\n", Ii, id, Phi);
                min_vals(id:end,Ii) = Phi;
                break
            end
            
            if id==nDual
                fprintf("\t\t Offloading Infeasible!\t %i nodes allocated\n", Ii-1);
                ind_i = 0;
                ind_b = 0;
                ind_lin = 0;
                break;
            end

            lamprev = lam;
        end
        
        if (ind_i + ind_b + ind_lin == 0)
            % No new allocation performed. Finish.
            fprintf("\t\t Algorithm Convergence!\t %i nodes allocated\n", Ii-1);
            break;
        else
            % Assign to the IoT-UAV link and clean user and band from
            % consideration
            rho(ind_i, ind_b) = 1;
            Vv(ind_i,:) = inf;
            Vv(:,ind_b) = inf;
            
            % Assign the corresponding UAV-HAP or UAV-LEO link
            % Adjust maximum computational resources available
            if ind_lin==1
                beth(ind_i) = 1;
                Fhun            =  Fhun - Fn(ind_i,3);
                F_min(ind_i,3)  = Fn(ind_i,3);
            elseif ind_lin==2
                bets(ind_i) = 1;
                Fsun            =  Fsun - Fn(ind_i,4);
                F_min(ind_i,4)  = Fn(ind_i,4);
            else
                Fun             =  Fun  - Fn(ind_i,2);
                F_min(ind_i,2)  = Fn(ind_i,2);
            end
    
            bu(:,1) = sum(rho,2);
            bu(:,2) = beth;
            bu(:,3) = bets;

            

        end
    
        fprintf("")
    end
    figure
    plot(min_vals')
    figure
    plot(Phi_vec)
end
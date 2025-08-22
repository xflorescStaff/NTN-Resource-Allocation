function [pho, pso] = uhs_solve_p(beth, bets, rho, F, Huh, Hus, Riub, Ti, ept, epe, Pnh, Pns, Pu, Bh, Bs, tus)
    
    Th = Ti(:,beth>=0.99);
    Fh = F(beth>=0.99, :);
    Riuh = Riub(rho.*beth >= 0.99);
    Gh = max(svd(Huh))^2;
    
    Ts = Ti(:,bets>=0.99);
    Fs = F(bets>=0.99, :);
    Rius = Riub(rho.*bets >= 0.99);
    Gs = max(svd(Hus))^2;
    
    

    % Minimum power
    phmin = uh_getpmin(Riuh, Fh, Gh, Th, Pnh, Bh);
    psmin = us_getpmin(Rius, Fs, Gs, Ts, Pns, Bs, tus);

    if isempty(phmin)
        phmin = 0;
    end
    if isempty(psmin)
        psmin = 0;
    end

    
    

    global etu;
    if any(etu == 0)        % Do not consider UAV power consumption, simpler algorithm
        gamh = Gh/Pnh;
        gams = Gs/Pns;

        dh = Th(1,:);    
        th = Th(3,:);
        ah = sum(1./th)*sum(dh);

        ds = Ts(1,:);    
        ts = Ts(3,:);
        as = sum(1./ts)*sum(ds);
        % Check Arbitrary Solutions
        if      (phmin == 0)&&(psmin >  0)
            pso = Pu;
            pho = 0;
            return;
        elseif  (phmin >  0)&&(psmin == 0)
            pso = 0;
            pho = Pu;
            return;
        elseif  (phmin == 0)&&(psmin == 0)
            pso = ( Gs/(Gs+Gh) )*Pu;
            pho = ( Gh/(Gs+Gh) )*Pu;
            return;
        elseif  (phmin + psmin == Pu)
            pso = psmin;
            pho = phmin;
            return;
        end

        % Check feasibilities
        if      (phmin >  Pu) && (psmin <= Pu)          % Infeasible UAV-HAPS
            pso = psmin;
            pho = Pu - psmin;
            return;
        elseif  (phmin <= Pu) && (psmin >  Pu)          % Infeasible UAV-LEO
            pso = Pu - phmin;
            pho = phmin;
            return;
        elseif  (phmin >  Pu) && (psmin >  Pu)          % Infeasible UAV-HAPS and UAV-LEO
            pso = ( psmin / (phmin + psmin) )*Pu;
            pho = ( phmin / (phmin + psmin) )*Pu;
            return;
        elseif  ( phmin + psmin > Pu )                  % Jointly infeasible UAV-HAPS/LEO
            % Check which one is best to leave feasible
            pso1 = psmin;
            pho1 = Pu - psmin;

            pso2 = Pu - phmin;
            pho2 = phmin;
            
            Ruh1 = Bh*log2( 1+gamh*pho1 );
            Rus1 = Bs*log2( 1+gams*pso1 );

            Ruh2 = Bh*log2( 1+gamh*pho2 );
            Rus2 = Bs*log2( 1+gams*pso2 );
            
            Phi1 = ah/Ruh1 + as/Rus1;
            Phi2 = ah/Ruh2 + as/Rus2;

            if Phi1 <= Phi2
                pho = pho1;
                pso = pso1;
            else
                pho = pho2;
                pso = pso2;
            end

            return;
        end
        
        % If it reaches here, the solution is jointly feasible
        thhs = (gamh*ah*Bs)/(gams*as*Bh);
        % Bisect!
        N = 20;             % check paper for precision expression (N = ceil( 10^(-r)/log10(2) ) ) -> 6 digits from maximum for N=20
        pmin = phmin;
        pmax = Pu - psmin;

        for n=1:N
            p = ( pmin + pmax )/2;
            q = Pu - p;
            f = ( (1+gamh*p)/(1+gams*q) )*( ( log(1+gamh*p)/log(1+gams*q) )^2);

            if f > thhs
                pmax = p;
            else
                pmin = p;
            end

        end

        pho = p;
        pso = q;
        return;
    end

    


    

    % Independent optimal
    phopt = uhs_getpopt(Gh, Pnh, Bh, Th, ept, epe, 0);
    psopt = uhs_getpopt(Gs, Pns, Bs, Ts, ept, epe, 0);

    % Algorithm ---------------------------------------------------------
    % Check feasibility of independent optimal
    pho = max([phopt, phmin]);
    pso = max([psopt, psmin]);
    if ( pho + pso <= Pu )
        % pho = max([phopt, phmin]);
        % pso = max([psopt, psmin]);

        % if ( (pho + pso) < 0.999*Pu )&&( (pho + pso) > 0 )
        %     pause()
        % end
        return;
    end

    % If independent optimal is not feasible, bisect over the dual variable
    
    lam_max = 10;          % Initialize maximum Dual variable
    lam_min = 0;            % Initialize minimum Dual variable

    lam_N = 50;             % Total number of iterations
    
    % phx = Pu;
    % psx = Pu;
    lamx = 0;
    
    ph_vec = zeros(lam_N,1);
    ps_vec = zeros(lam_N,1);

    for li=1:lam_N
        % li
        lambd = (lam_max + lam_min)/2;                          % Set dual variable value
        phs = uhs_getpopt(Gh, Pnh, Bh, Th, ept, epe, lambd);    % Compute corresponding ph
        pss = uhs_getpopt(Gs, Pns, Bs, Ts, ept, epe, lambd);    % Compute corresponding ps
        
        feas_h = ( phs>=phmin );
        feas_s = ( pss>=psmin );

        % phs
        % err = abs( (lamx - lambd)/lambd);
        % fprintf("It #%i \t phs=%.5f \t pss=%.5f \t lambd=%.8f\n",li, phs, pss, lambd)
        % fprintf("\t\t feas_h = %i \t feas_s = %i \t feas_p =%i \t err=%.8f \n",feas_h, feas_s, (phs + pss <= Pu), err)
        ph_vec(li) = phs;
        ps_vec(li) = pss;
    
        % If there is maximum power feasibility
        if (phs + pss <= Pu)
            % If there is maximum delay feasibility on both
            if feas_h*feas_s == 1
                % Check for convergence
                % errh = abs( (phs- phx)/phs);
                % errs = abs( (pss- psx)/pss);
                % if max([errh ,errs]) < 1e-5
                %     pho = phs;
                %     pso = pss;
                %     return;
                % end

                % Phi_i =  uhsf(piuloc, [phs, pss]', rho, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus)

                err = abs( (lamx - lambd)/lambd);
                if err < 1e-5
                    pho = phs;
                    pso = pss;

                    % if (pho + pso) < 0.999*Pu
                    %     pause()
                    % end
                    % fprintf('XXX BI its: %d\n', li);
                    return;
                end

                lam_max = lambd;
            end

            % If there is maximum delay feasibility on only one of them
            if feas_h+feas_s == 1
                lam_max = lambd;
            end

            % If there is NO maximum delay feasibility
            if feas_h+feas_s == 0
                lam_max = lambd;
            end
        else % If there is NO maximum power feasibility
            % If there is maximum delay feasibility on both
            if feas_h*feas_s == 1
                lam_min = lambd;
            end

            % If there is maximum delay feasibility on only one of them
            if feas_h+feas_s == 1
                % Set the maximum delay unfeasible one to the pmin
                if feas_h
                    pho = phmin;
                else
                    pso = psmin;
                end
                % Set the other power to the complement of the maximum power
                if feas_h
                    pso = Pu - pho;
                else
                    pho = Pu - pso;
                end
                % fprintf('XXX BI its: %d\n', li);
                return;
            end

            % If there is NO maximum delay feasibility
            if feas_h+feas_s == 0
                % This case should not happen, as it means the problem is
                % not feasible
                % Just for the sake of completion:
                pho = phmin*Pu/(phmin + psmin);
                pso = psmin*Pu/(phmin + psmin);
                % fprintf('XXX BI its: %d\n', li);
                return;
            end
        end
        
        % Save the current values
        lamx = lambd;
        % phx = phs;
        % psx = pss;
        
    end
    % fprintf('XXX BI its: %d\n', li);
    % 
    

    pho = phs;
    pso = pss;

    if (pho + pso) < 0.999*Pu
        pause()
    end
    

end
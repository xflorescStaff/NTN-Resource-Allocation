function [pho, pso] = uhs_solve_p_dual(beth, bets, rho, F, Huh, Hus, Riub, Ti, ept, epe, Pnh, Pns, Pu, Bh, Bs, tus)
    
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
    

    % Independent optimal
    phopt = uhs_getpopt(Gh, Pnh, Bh, Th, ept, epe, 0);
    psopt = uhs_getpopt(Gs, Pns, Bs, Ts, ept, epe, 0);

    % Algorithm ---------------------------------------------------------
    % Check feasibility of independent optimal
    if ( phopt + psopt <= Pu )
        pho = max([phopt, phmin]);
        pso = max([psopt, psmin]);
        return;
    end

    % If independent optimal is not feasible, perform subgradient method
    % over dual variables
    
    % Init step sizes
    alpT = 10;
    alpH = 10;
    alpS = 10;

    close all
    % Init Dual variables
    lamT = 100;
    lamH = 100;
    lamS = 100;

    dlT = 1000;  % Maximum number of iterations

    lamT_v = zeros(dlT,1);
    lamH_v = zeros(dlT,1);
    lamS_v = zeros(dlT,1);

    Phi_v = zeros(dlT,1);
    feas_v = zeros(dlT,1);

    sgT = 1;
    sgH = 1;
    sgS = 1;

    phs = phopt*(Pu/(phopt + psopt));
    pss = psopt*(Pu/(phopt + psopt));
    for i= 1:dlT
        Ruh  = Bh*log2( 1 + ( phs.*Gh/Pnh ) );
        Rus  = Bs*log2( 1 + ( pss.*Gs/Pns ) );
        Phi_v(i)    =  uhsf(piuloc, [phs, pss]', rho, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
        feas_v(i)   =   (phs + pss <= Pu)*(phmin <= phs)*(psmin <= pss);

        % Compute optimal primal
        phs = uhs_getpopt(Gh, Pnh, Bh, Th, ept, epe, lamT-lamH);    % Compute corresponding ph
        pss = uhs_getpopt(Gs, Pns, Bs, Ts, ept, epe, lamT-lamS);    % Compute corresponding ps
        

            % alpT = lamT/10;
            % alpH = lamH/5;
            % alpS = lamS/5;
            % alpT = lamT*2/i;
            % alpH = lamH*2/i;
            % alpS = lamS*2/i;
            % alpT = lamT/i^2;
            % alpH = lamH/i^2;
            % alpS = lamS/i^2;
            % alpT = 1/i;
            % alpH = 1/i;
            % alpS = 1/i;

            % if alpT==0
            %     alpT= 0.01;
            % end
            % if alpH==0
            %     alpH= 0.01;
            % end
            % if alpS==0
            %     alpS= 0.01;
            % end
        
        lamT_v(i) = lamT;
        lamH_v(i) = lamH;
        lamS_v(i) = lamS;

        % PGD for dual variables
        lamT = max( lamT + alpT*( phs + pss - Pu ) ,0);
        lamH = max( lamH + alpH*( phmin - phs ) ,0);
        lamS = max( lamS + alpS*( psmin - pss ) ,0);

        % Step size management
        sgT_n = sign( phs + pss - Pu );
        sgH_n = sign( phmin - phs );
        sgS_n = sign( psmin - pss );

        if sgT_n ~= sgT
            alpT = alpT/2;
        end
        if sgH_n ~= sgH
            alpH = alpH/2;
        end
        if sgS_n ~= sgS
            alpS = alpS/2;
        end
        
        sgT = sgT_n;
        sgH = sgH_n;
        sgS = sgS_n;
        

        
    
    end
    figure
    hold on
    plot(lamT_v)
    plot(lamH_v)
    plot(lamS_v)
    
    figure
    hold on
    yline(Phi_2)
    plot(Phi_v.*feas_v)

    figure
    hold on
    yline(Phi_2)
    plot(Phi_v(feas_v==1))

    figure
    hold on
    plot(Phi_v)
    plot(feas_v)


end
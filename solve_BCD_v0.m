function [bu, rho, puks, F, Phi_vi] = solve_BCD_v0(sys_params, sys_res, F, piuloc, Riub, Ti, epe, ept, kapi, etau, Huh, Hus, tus)
    
    di = Ti(1,:);    
    ci = Ti(2,:);
    ti = Ti(3,:);
    
    % Get the struct fields into variables
    structUnrol(sys_res);
    structUnrol(sys_params);


    % Power initializations for UAV-HAP/LEO links
    puks = zeros(2,1);
    puks(1) = uh_init_p(Riub, F, Huh, Pu, Pnh, Bh, Ti);
    puks(2) = us_init_p(Riub, F, Hus, Pu, Pns, Bs, Ti, tus);
    
    puks = Pu*puks/sum(puks);       % Normalization by the total power available

    % if sum(puks) > Pu
    %     puks = Pu*puks/sum(puks);
    % end

    % Channels 
    % UAV - HAPS
    Gh = (max(svd(Huh))^2);
    Ruh  = Bh*log2( 1 + ( puks(1).*Gh/Pnh ) );
    % UAV-LEO    
    Gs   = (max(svd(Hus))^2);
    Rus  = Bs*log2( 1 + ( puks(2).*Gs/Pns ) );


    % % Approximations Constants
    % % IoT - UAV
    % bt = di'.*ci'./F(:,1);
    % ct = di'.*ci'.*( 1./F(:,2) - 1./F(:,1) ) + di'./Riub;
    % co = (ept*di'.*ci'./ti').*( 1./F(:,2) - 1./F(:,1) ) + epe*etau*di' - epe*kapi*(F(:,1).^2).*di'.*ci'...
    %     + (ept*di'./ti').*(1./Riub) + epe*di'.*piuloc./Riub;
    % 
    % F_base = F;

    Phi_vi  = zeros(3,1);
    
    % Decision variable optimization - Greedy algorithm
    % [bu, rho] = dual_solve_desc(piuloc, puks, Riub, Ruh, Rus, bu, B, F, I, ept, epe, etau, co, ct, bt, kapi, tus, Ti);
    % [bu, rho, F] = dual_solve_desc_F(piuloc, puks, Riub, Ruh, Rus, B, F, Fu, Fhu, Fsu, I, ept, epe, etau, kapi, tus, Ti);
    [bu, rho, F] = greedy_solve_desc_F(piuloc, puks, Riub, Ruh, Rus, B, F, Fu, Fhu, Fsu, I, ept, epe, etau, kapi, tus, Ti);
    Phi_vi(1) =  uhsf(piuloc, puks, rho, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
    
    % Computation Frequency optimization
    F_rem = opt_solve_F(bu, rho, Riub, Ruh, Rus, Fu, Fhu, Fsu, tus, Ti);
    % Check which got 0 resources, which are the ones taht should be
    % computed locally
    ji = find(sum(F_rem,2)==0);      % Find unfeasible nodes
    bu(ji,:) = 0;                    % Remove the allocation
    rho(ji,:) = 0;

    

    F(:,2:4) = F_rem(:,2:4);
    Phi_vi(2) =  uhsf(piuloc, puks, rho, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);

    % Power optimization
    [pho, pso]  = uhs_solve_p(bu(:,2), bu(:,3), rho, F, Huh, Hus, Riub, Ti, ept, epe, Pnh, Pns, Pu, Bh, Bs, tus);
    puks(1)     = pho;
    puks(2)     = pso;
    Ruh  = Bh*log2( 1 + ( puks(1).*Gh/Pnh ) );
    Rus  = Bs*log2( 1 + ( puks(2).*Gs/Pns ) );
    Phi_vi(3) =  uhsf(piuloc, puks, rho, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);

    

    

end
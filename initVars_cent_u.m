function [F, piuloc, puks, Riub, Ruh, Rus, al_c] = initVars_cent_u(sys_params, sys_res, Ti, epe, ept, kapi, Hiu, Huh, Hus, tus)
    
    % Get the struct fields into variables
    structUnrol(sys_res);
    structUnrol(sys_params);

    % Inits, for now
    pi_sc = 1;
    bu      = zeros(sys_params.I, 3);               % IoT-UAV, UAV-HAP, UAV-LEO
    rho     = zeros(sys_params.I, sys_params.B);    % IoT-UAV, Subchannel
    F       = zeros(sys_params.I, 4);               % IoT, UAV, HAP, LEO

    % F(:,2)  = init_F( Ti, Fu  );
    % F(:,3)  = init_F( Ti, Fhu );
    % F(:,4)  = init_F( Ti, Fsu );

    % Initialize task comp. resources optimally for each node.
    F(:,2)  = init_F_opt( Ti, Fu,  bu(:,1).*(1-bu(:,2)).*(1-bu(:,3))  );
    F(:,3)  = init_F_opt( Ti, Fhu, bu(:,2) );
    F(:,4)  = init_F_opt( Ti, Fsu, bu(:,3) );

    % Solve for local computation frequency
    [Floc, al_c] = solve_local_v2(Ti, epe, ept, kapi, Fi);
    F(:,1) = Floc;

    % Solve for local power
    [V, G] = get_rxBF_MRC(0, Hiu, 0);       % Independent of power or noise
    piuloc_o = locp_solve_local_p(F, G, Hiu, Ti, ept, epe, Pnu, Pi, Bu);
    piuloc = real(piuloc_o);


    % V => (antennas, users, subbands)
    % G => (users, users, subbands)
    [gam, ~, ~, ~] = getSINR(G, V, piuloc, Pnu);
    Riub  = Bu*log2( 1 + gam  );
    



    % Power initializations for UAV-HAP/LEO links           THESE ARE THE ONES THAT CONSUME THE MOST RUNTIME
    puks = zeros(2,1);
    % puks(1) = uh_init_p(Riub, F, Huh, Pu, Pnh, Bh, Ti);
    % puks(2) = us_init_p(Riub, F, Hus, Pu, Pns, Bs, Ti, tus);
    puks = uhs_init_p(Ti, Pu, Huh, Pnh, Bh, Hus, Pns, Bs, tus, 2);
    % puks = uhs_init_p(Ti, Pu, Huh, Pnh, Bh, Hus, Pns, Bs, tus, 1);
    
    if sum(puks)~=0
        puks = Pu*puks/sum(puks);       % Normalization by the total power available
    end
    
        
    
    % Channels 
    % UAV - HAPS
    Gh = (max(svd(Huh))^2);
    Ruh  = Bh*log2( 1 + ( puks(1).*Gh/Pnh ) );

    % UAV-LEO    
    Gs   = (max(svd(Hus))^2);
    Rus  = Bs*log2( 1 + ( puks(2).*Gs/Pns ) );
    

    % dlmwrite('outputpowIoT.csv', piuloc, '-append', 'delimiter', ';');
    % dlmwrite('outputpowIoT.csv', 0, '-append', 'delimiter', ';');
    % 
    % dlmwrite('outputrateIoT.csv', Riub, '-append', 'delimiter', ';');
    % dlmwrite('outputrateIoT.csv', 0, '-append', 'delimiter', ';');


end
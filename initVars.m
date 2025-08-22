function [F, bu, rho, piuloc, Riub] = initVars(sys_params, sys_res, Ti, epe, ept, kapi, etau, ru, rs, Hiu)
    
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

    
    % Assume initialization has taken place
    
    % % Constants
    % fs_consts  =    get_v2new_smallconsts(bu, F, epe, ept, kapi, etau, ru, rs, Ti);
    %     % Get the struct fields into variables
    % structUnrol(fs_consts);



    % Solve for local computation frequency
    % [Floc, al_c] = solve_local(nei, nbi, ept, Fi);
    [Floc, al_c] = solve_local_v2(Ti, epe, ept, kapi, Fi);
    F(:,1) = Floc;

    % Solve for local power
    [V, G] = get_rxBF_MRC(0, Hiu, 0);
    % V => (antennas, users, subbands)
    % G => (users, users, subbands)
    piuloc_o = locp_solve_local_p(F, G, Hiu, Ti, ept, epe, Pnu, Pi, Bu);
    piuloc = real(piuloc_o);

    % Get RX combiners and SINR for IoT-UAV segments
    % [V, G] = get_rxBF_MRC(piuloc, Hiu, Pnu);
    
    [gam, ~, ~, ~] = getSINR(G, V, piuloc, Pnu);
    Riub  = Bu*log2( 1 + gam  );
    
    

end
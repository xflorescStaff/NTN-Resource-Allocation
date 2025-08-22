function [puks, Ruh, Rus] = solve_cent_puks(sys_params, sys_res, F, piuloc, Riub, Ti, epe, ept, kapi, etau, Huh, Hus, tus)
    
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

    
    % Channels 
    % UAV - HAPS
    Gh = (max(svd(Huh))^2);
    Ruh  = Bh*log2( 1 + ( puks(1).*Gh/Pnh ) );

    % UAV-LEO    
    Gs   = (max(svd(Hus))^2);
    Rus  = Bs*log2( 1 + ( puks(2).*Gs/Pns ) );

end

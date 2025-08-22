function Phi =  uhsf(piu, puk, rhx, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus, all_params)
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);
    
    I = size(Ti,2);
    
    bu(:,1) = max(rhx,[],2);
    
    Riu = sum(rhx.*Riub,2);
    pix = sum(rhx.*piu,2);
    
    iRiu = zeros(I,1);
    iRiu(Riu>0) = 1./Riu(Riu>0);

    iRuh = 0;
    iRuh(Ruh>0) = 1/Ruh;

    iRus = 0;
    iRus(Rus>0) = 1/Rus;

    iF = 1./F;
    iF(iF==Inf) = 0;
    
    global etu;
    if (any(etu == 1) || isempty(etu) )
        Phi_loc = sum( epe*kapi*di'.*ci'.*(F(:,1).^2) + ept*(di'.*ci'./ti').*iF(:,1));
        Phi_uav = bu(:,1)'*( ept*(di'.*ci'./ti').*(1.*iF(:,2) - 1.*iF(:,1)) ...
                     + epe*etau*di' -epe*kapi*di'.*ci'.*(F(:,1).^2) ...
                     + ept*(di'./ti').*iRiu + epe*di'.*pix.*iRiu );
	    Phi_hap = bu(:,2)'*( ept*(di'.*ci'./ti').*(1.*iF(:,3) - 1.*iF(:,2)) ...
                     - epe*etau*di' ...
                     + ept*bu(:,2)'*((di'./ti').*iRuh) + epe*di'.*puk(1)*iRuh );
        Phi_leo = bu(:,3)'*( ept*(di'.*ci'./ti').*(1.*iF(:,4) - 1.*iF(:,2)) ...
                     - epe*etau*di' ...
                     + ept*bu(:,3)'*((di'./ti').*iRus) + epe*di'.*puk(2)*iRus + 2*(ept./ti')*tus);
    elseif etu==0
        Phi_loc = sum( epe*kapi*di'.*ci'.*(F(:,1).^2) + ept*(di'.*ci'./ti').*iF(:,1));
        Phi_uav = bu(:,1)'*( ept*(di'.*ci'./ti').*(1.*iF(:,2) - 1.*iF(:,1)) ...
                     -epe*kapi*di'.*ci'.*(F(:,1).^2) ...
                     + ept*(di'./ti').*iRiu);
	    Phi_hap = bu(:,2)'*( ept*(di'.*ci'./ti').*(1.*iF(:,3) - 1.*iF(:,2)) ...
                     + ept*bu(:,2)'*((di'./ti').*iRuh) );
        Phi_leo = bu(:,3)'*( ept*(di'.*ci'./ti').*(1.*iF(:,4) - 1.*iF(:,2)) ...
                     + ept*bu(:,3)'*((di'./ti').*iRus) + 2*(ept./ti')*tus);
    end

    
        
    
    Phi = Phi_loc + Phi_uav + Phi_hap + Phi_leo + sum(all_params.ta./ti');

end
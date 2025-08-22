function Phi =  uhf(piu, puk, rhx, bu, F, Riub, Ruh, epe, ept, kapi, etau, Ti)
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);
    
    I = size(Ti,2);
    
    bu(:,1) = max(rhx,[],2);
    
    Riu = sum(rhx.*Riub,2);
    pix = sum(rhx.*piu,2);
    
    iRiu = zeros(I,1);
    iRiu(Riu>0) = 1./Riu(Riu>0);
    
    Phi_loc = sum( epe*kapi*di'.*ci'.*(F(:,1).^2) + ept*(di'.*ci'./ti')./F(:,1));
    Phi_uav = bu(:,1)'*( ept*(di'.*ci'./ti').*(1./F(:,2) - 1./F(:,1)) ...
                 + epe*etau*di' -epe*kapi*di'.*ci'.*(F(:,1).^2) ...
                 + ept*(di'./ti').*iRiu + epe*di'.*pix.*iRiu );
	Phi_hap = bu(:,2)'*( ept*(di'.*ci'./ti').*(1./F(:,3) - 1./F(:,2)) ...
                 - epe*etau*di' ...
                 + ept*bu(:,2)'*((di'./ti')./Ruh) + epe*di'.*puk(1)/Ruh );
        
    
    Phi = Phi_loc + Phi_uav + Phi_hap;

end
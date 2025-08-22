function ei = uhs_ei(F, rho, bu, piuloc, puks, Riub, Ruh, Rus, kapi, etau, Ti)
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    bu(:,1) = max(rho,[],2);

    Riub_inv = 1./( diag(Riub*rho') );
    Riub_inv(Riub_inv==inf) = 0;

    pix = diag(piuloc*rho');

    Ruh_inv = 1./Ruh;
    Ruh_inv(Ruh_inv==inf) = 0;

    Rus_inv = 1./Rus;
    Rus_inv(Rus_inv==inf) = 0;
    

    global etu;
    if (any(etu == 1) || isempty(etu) )
        eii =                         kapi*di'.*ci'.*(F(:,1).^2);
        eiu = bu(:,1).*(   etau*di' - kapi*di'.*ci'.*(F(:,1).^2) + di'.*pix.*Riub_inv );
	    eih = bu(:,2).*( - etau*di'                              + di'.*puks(1)*Ruh_inv );
        eis = bu(:,3).*( - etau*di'                              + di'.*puks(2)*Rus_inv );
    elseif etu==0
        eii =                         kapi*di'.*ci'.*(F(:,1).^2);
        eiu = bu(:,1).*(            - kapi*di'.*ci'.*(F(:,1).^2) + di'.*pix.*Riub_inv );
	    eih = 0;
        eis = 0;
    end
    ei = eii + eiu + eih + eis ;

end
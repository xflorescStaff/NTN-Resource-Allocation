function tdi = uh_ti(F, rho, bu, Riub, Ruh, Ti)
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    bu(:,1) = max(rho,[],2);

    Riub_inv = 1./( diag(Riub*rho') );
    Riub_inv(Riub_inv==inf) = 0;

    Ruh_inv = 1./Ruh;
    Ruh_inv(Ruh_inv==inf) = 0;
    
    tii = di'.*ci'.*1./F(:,1);
    tiu = bu(:,1).*( di'.*ci'.*( 1./F(:,2) - 1./F(:,1) ) + di'.*Riub_inv );
    tih = bu(:,2).*( di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) + di*bu(:,2).*Ruh_inv );
    
    tdi = tii + tiu + tih;
end
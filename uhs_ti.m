function tdi = uhs_ti(F, rho, bu, Riub, Ruh, Rus, Ti, tus, all_params)
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    bu(:,1) = max(rho,[],2);

    Riub_inv = 1./( diag(Riub*rho') );
    Riub_inv(Riub_inv==inf) = 0;

    Ruh_inv = 1./Ruh;
    Ruh_inv(Ruh_inv==inf) = 0;

    Rus_inv = 1./Rus;
    Rus_inv(Rus_inv==inf) = 0;
    
    iF = 1./F;
    iF(F==0) = 0;

    tii = di'.*ci'.*1./F(:,1);
    tiu = bu(:,1).*( di'.*ci'.*( 1.*iF(:,2) - 1.*iF(:,1) ) + di'.*Riub_inv );
    tih = bu(:,2).*( di'.*ci'.*( 1.*iF(:,3) - 1.*iF(:,2) ) + di*bu(:,2).*Ruh_inv );
    tis = bu(:,3).*( di'.*ci'.*( 1.*iF(:,4) - 1.*iF(:,2) ) + di*bu(:,3).*Rus_inv  +  2*tus);

    % tii = di'.*ci'.*1./F(:,1);
    % tiu = bu(:,1).*( di'.*ci'.*( 1./F(:,2) - 1./F(:,1) ) + di'.*Riub_inv );
    % tih = bu(:,2).*( di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) + di*bu(:,2).*Ruh_inv );
    % tis = bu(:,3).*( di'.*ci'.*( 1./F(:,4) - 1./F(:,2) ) + di*bu(:,3).*Rus_inv  +  2*tus);
    
    tdi = tii + tiu + tih + tis + all_params.ta;
end
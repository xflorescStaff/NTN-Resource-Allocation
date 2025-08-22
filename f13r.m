function y13r = f13r(piu, bu, F, Riub, Ruh, Rus, nei, nij, mus, e_p, ept, Ti)
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    rho = (piu-e_p > 0 );
    alp = (sum(rho,2) > 0 );
    
    % Riu = sum(Riub,2);
    % 
    % if Riu <= 0
    %     iRiu = 0;
    % else
    %     iRiu = 1./Riu;
    % end

    iRiu = zeros(size(Riub,1),1);
    sumRiub = sum(Riub,2);
    iRiu(sumRiub >0) = 1./sumRiub(sumRiub >0);

    if Ruh <= 0
        iRuh = 0;
    else
        iRuh = 1./Ruh;
    end

    if Rus <= 0
        iRus = 0;
    else
        iRus = 1./Rus;
    end
    
    phi_iu  = nei.*( 1./(F(:,2)+e_p) - 1./(F(:,1)+e_p) ) ;
    phi_uhi = nei.*( 1./(F(:,3)+e_p) - 1./(F(:,2)+e_p) ) ;
    phi_usi = nei.*( 1./(F(:,4)+e_p) - 1./(F(:,2)+e_p) ) + mus;
    
    wiu = phi_iu + (diag(nij).*iRiu) ; 
    wuh = phi_uhi + ( nij*bu(:,1).*iRuh );
    wus = phi_usi + ( nij*bu(:,2).*iRus );
    
    y13r = (nei.*(1./F(:,1)) + alp.*wiu + bu(:,1).*wuh + bu(:,2).*wus)/ept;
    
end
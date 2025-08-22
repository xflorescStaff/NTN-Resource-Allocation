function [chi_p, chi_R, chi_i, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R] = get_it_consts(piu, puk, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, ru, rs, Ti)
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);
    
    iRiub = zeros(size(Riub,1),1);
    sumRiub = sum(Riub,2);
    iRiub(sumRiub >0) = 1./sumRiub(sumRiub >0);

    
    % Small constant to avoid divergence in some terms
    e_p = 1e-10;

    % First constants
    nei = ept*di.*ci./ti;
    nbi = epe*kapi*di.*ci;
    niu = epe*etau*di;
    nij = ept*di./ti';
    mus = ept*2*norm(ru-rs)./((3e8)*ti );


    % Second constants
    phi_iu  = nei'.*( 1./(F(:,2)+e_p) - 1./(F(:,1)+e_p) ) + niu' - nbi'.*(F(:,1).^2);
    phi_uhi = nei'.*( 1./(F(:,3)+e_p) - 1./(F(:,2)+e_p) ) - niu';
    phi_usi = nei'.*( 1./(F(:,4)+e_p) - 1./(F(:,2)+e_p) ) - niu' + mus';


    % IoT-UAV constants
    tem_a = phi_iu./( sum(piu,2) + e_p );
    tem_b = diag(nij)./( sum(piu,2) + e_p ) + epe*di';

    chi_p = tem_a + tem_b.*iRiub;
    chi_R = tem_b.*sum(piu,2).*(iRiub.^2);
    chi_i = tem_b.*sum(piu,2).*iRiub;
    

    % UAV-HAPS constants
    if Ruh>0
        iRuh = 1/Ruh;
    else
        iRuh = 0;
    end
    

    prh_n = puk(1)*iRuh;
    brh_n = bu(:,1)*iRuh;

    bnuh_ij = (bu(:,1)').*nij;
    bnuh_ji = (bu(:,1)').*(nij');

    uph_b = phi_uhi + epe*di'*prh_n + ( (sum(bnuh_ij,2) + sum(bnuh_ji,2))*iRuh );
    uph_p = epe*di'.*brh_n;
    uph_R = epe*di'*prh_n.*brh_n + ( ( bu(:,1).*sum(bnuh_ij,2) )*(iRuh^2) ) ;


    % UAV-LEO constants
    if Rus>0
        iRus = 1/Rus;
    else
        iRus = 0;
    end


    prs_n = puk(2)*iRus;
    brs_n = bu(:,2)*iRus;

    bnus_ij = (bu(:,2)').*nij;
    bnus_ji = (bu(:,2)').*(nij');

    ups_b = phi_usi + epe*di'*prs_n + ( (sum(bnus_ij,2) + sum(bnus_ji,2))*iRus );
    ups_p = epe*di'.*brs_n;
    ups_R = epe*di'*prs_n.*brs_n + ( ( bu(:,2).*sum(bnus_ij,2) )*(iRus^2) ) ;
    

end
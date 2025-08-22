function [nei, nij, chi_p_t, chi_R_t, chi_i_t, uph_b_t, uph_bi_t, uph_R_t, ups_b_t, ups_bi_t, ups_R_t] = get_it_delconsts(piu, bu, F, Riub, Ruh, Rus, ept, ru, rs, Ti)
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    iRiub = zeros(size(Riub,1),1);
    sumRiub = sum(Riub,2);
    iRiub(sumRiub >0) = 1./sumRiub(sumRiub >0);

    % Small constant to avoid divergence in some terms
    e_p = 1e-10;

    % First constants
    nei = di.*ci./ti;
    nij = di./ti';
    mus = 2*norm(ru-rs)./((3e8)*ti );


    % Second constants
    phi_iu  = nei'.*( 1./(F(:,2)+e_p) - 1./(F(:,1)+e_p) );
    phi_uhi = nei'.*( 1./(F(:,3)+e_p) - 1./(F(:,2)+e_p) );
    phi_usi = nei'.*( 1./(F(:,4)+e_p) - 1./(F(:,2)+e_p) ) + mus';


    % IoT-UAV constants
    tem_a = phi_iu./( sum(piu,2) + e_p );
    tem_b = diag(nij)./( sum(piu,2) + e_p );

    chi_p_t = tem_a + tem_b.*iRiub;
    chi_R_t = tem_b.*sum(piu,2).*(iRiub.^2);
    chi_i_t = tem_b.*sum(piu,2).*iRiub;
    

    % UAV-HAPS constants
    brh_n = bu(:,1)/Ruh;
    if Ruh <= 0
        brh_n = bu(:,1)*0;
    end

    if Ruh>0
        iRuh = 1/Ruh;
    else
        iRuh = 0;
    end

    bnuh_ij = (bu(:,1)').*nij;
    
    uph_b_t = brh_n;
    uph_bi_t = phi_uhi + ( sum(bnuh_ij,2)*iRuh );
    uph_R_t = ( bu(:,1).*sum(bnuh_ij,2) )*(iRuh^2);

    if Ruh <= 0
        uph_bi_t = phi_uhi + ( sum(bnuh_ij,2)*0 );
        uph_R_t = ( bu(:,1).*sum(bnuh_ij,2) )*0;
    end


    % UAV-LEO constants
    brs_n = bu(:,2)/Rus;
    if Rus <= 0
        brs_n = bu(:,2)*0;
    end

    if Rus>0
        iRus = 1/Rus;
    else
        iRus = 0;
    end

    bnus_ij = (bu(:,2)').*nij;
    
    ups_b_t = brs_n;
    ups_bi_t = phi_usi + ( sum(bnus_ij,2)*iRus );
    ups_R_t = ( bu(:,2).*sum(bnus_ij,2) )*(iRus^2);

    if Ruh <= 0
        ups_bi_t = phi_usi + ( sum(bnus_ij,2)*0 );
        ups_R_t = ( bu(:,2).*sum(bnus_ij,2) )*0;
    end
    
    nei = nei';
end
function del_consts = get_new_delconsts(piu, bu, rho, Hiu, Riub, Ruh, Rus, e_p, fs_consts, sys_params)
    
    I = sys_params.I;
    B = sys_params.B;
    Pnu = sys_params.Pnu;
    Bu = sys_params.Bu;

    nei =    fs_consts.nei;
    nij =    fs_consts.nij;
    mus =    fs_consts.mus;
    ri0 =    fs_consts.ri0;
    rii =    fs_consts.rii;
    riu =    fs_consts.riu;
    rih =    fs_consts.rih;
    riuh =   fs_consts.riuh;
    ris =    fs_consts.ris;
    rius =   fs_consts.rius;
    
    % Inverse rates (fixing zeros)
    
    iRiub = zeros(size(Riub,1),1);
    sumRiub = sum(Riub,2);
    iRiub(sumRiub >0) = 1./sumRiub(sumRiub >0);
    
    Riu = diag(rho*Riub');
    iRiu = zeros(size(Riu,1),1);
    sumRiu = sum(Riu,2);
    iRiu(sumRiu >0) = 1./sumRiu(sumRiu >0);
    
    
    if Ruh>0
        iRuh = 1/Ruh;
    else
        iRuh = 0;
    end
    if Rus>0
        iRus = 1/Rus;
    else
        iRus = 0;
    end
    
    
    bnuh_ij = (bu(:,2)').*nij;
    bnus_ij = (bu(:,3)').*nij;
    
    xia_t     = 2*nei.*( riu - rii )  + 2*diag(nij).*( bu(:,1).*iRiu );
 
    xibh_t    = 2*nei.*( rih - riuh ) + sum(bnuh_ij,2)*iRuh;
    
    xibs_t    = 2*nei.*( ris - rius ) + sum(bnus_ij,2)*iRus + mus;
    
    brh_n = bu(:,2)*iRuh;
    uph_b_t = brh_n;
    uph_R_t = ( bu(:,2).*sum(bnuh_ij,2) )*(iRuh^2);
    
    

    brs_n = bu(:,3)*iRus;
    ups_b_t = brs_n;
    ups_R_t = ( bu(:,3).*sum(bnus_ij,2) )*(iRus^2);
    
    
    wit = ( diag(nij).*bu(:,1) );
    
    [V, G] = get_rxBF(piu, Hiu, Pnu);                               % Get channel gains
    [gam, ~, tot_s, int_s] = getSINR(G, V, piu, Pnu);              % Get SINR

    Gii = zeros(I,B);
    for ib=1:B
        Gii(:,ib) = diag(G(:,:,ib));
    end

    
    chi_o_t     = - ( Riub.*(iRiu.^2).*wit );
    
    chi_p_t     = -Bu*rho.*(iRiu.^2).*wit.*Gii./(int_s + Pnu);
    
    chi_ij_t    = Bu*reshape(rho, [size(rho,1),1, size(rho,2)]).*(iRiu.^2).*wit.*...
               ( G./reshape(int_s + Pnu, [size(int_s,1),1, size(int_s,2)]) ).*...
               reshape( gam./(1+gam), [size(gam,1), 1, size(gam,2)] );
           
	eta_iR      = diag(nij).*bu(:,1).*(iRiu.^2);
    
    mu_i        = Bu*Pnu*rho.*gam./(tot_s + Pnu);
    
    om_i_t        = (2*nei.*ri0) + eta_iR.*sum(mu_i,2);
    

    del_consts = struct(...
        'chi_p_t',  chi_p_t, ...
        'chi_o_t',  chi_o_t, ...
        'chi_ij_t', chi_ij_t, ...
        'om_i_t',   om_i_t, ...
        'xia_t',    xia_t, ...
        'xibh_t',   xibh_t, ...
        'xibs_t',   xibs_t, ...
        'uph_b_t',  uph_b_t, ...
        'uph_R_t',  uph_R_t, ...
        'ups_b_t',  ups_b_t, ...
        'ups_R_t',  ups_R_t);
    
end
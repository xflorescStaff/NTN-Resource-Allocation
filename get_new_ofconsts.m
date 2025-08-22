function of_consts = get_new_ofconsts(piu, puk, bu, rho, Hiu, Riub, Ruh, Rus, epe, Ti, e_p, fs_consts, sys_params)
    
    di = Ti(1,:);
    
    I = sys_params.I;
    B = sys_params.B;
    Pnu = sys_params.Pnu;
    Bu = sys_params.Bu;

    nei =    fs_consts.nei;
    nbi =    fs_consts.nbi;
    niu =    fs_consts.niu;
    nij =    fs_consts.nij;
    mus =    fs_consts.mus;
    ri0 =    fs_consts.ri0;
    ria =    fs_consts.ria;
    rif =    fs_consts.rif;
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
    bnuh_ji = (bu(:,2)').*(nij');
    
    bnus_ij = (bu(:,3)').*nij;
    bnus_ji = (bu(:,3)').*(nij');
    
    xia     = 2*nei.*( riu - rii )  + niu + 2*diag(nij).*( bu(:,1).*iRiu );
 
    xibh    = 2*nei.*( rih - riuh ) - niu + epe*di'*puk(1)*iRuh +  (sum(bnuh_ij,2) + sum(bnuh_ji,2))*iRuh;
    
    xibs    = 2*nei.*( ris - rius ) - niu + epe*di'*puk(2)*iRus +  (sum(bnus_ij,2) + sum(bnus_ji,2))*iRus + mus;
    
    prh_n = puk(1)*iRuh;
    brh_n = bu(:,2)*iRuh;
    uph_p   = epe*di'.*brh_n;
    uph_R   = epe*di'.*prh_n.*brh_n + ( ( bu(:,2).*sum(bnuh_ij,2) )*(iRuh^2) ) ;


    prs_n = puk(2)*iRus;
    brs_n = bu(:,3)*iRus;
    ups_p   = epe*di'.*brs_n;
    ups_R   = epe*di'.*prs_n.*brs_n + ( ( bu(:,3).*sum(bnus_ij,2) )*(iRus^2) ) ;
    
    
    pri_n = piu.*iRiu;
    bri_n = bu(:,1).*iRiu;
    
    pit = diag(rho*piu');
    wit = ( diag(nij).*bu(:,1) + epe*di'.*pit );
    
    [V, G] = get_rxBF(piu, Hiu, Pnu);                               % Get channel gains
    [gam, ~, ~, int_s] = getSINR(G, V, piu, Pnu);              % Get SINR

    Gii = zeros(I,B);
    for ib=1:B
        Gii(:,ib) = diag(G(:,:,ib));
    end
    
    chi_o = (epe*di'.*pri_n) - ( Riub.*(iRiu.^2).*wit );
    
    chi_p =      epe*di'.*rho.*iRiu ...
            -              Bu*        rho.*(                         iRiu.^2).*                          wit.*                   Gii./(     int_s + Pnu) ...
            + squeeze(sum( Bu*reshape(rho, [1, size(rho)]).*(reshape(iRiu, [1, size(iRiu)]).^2).*reshape(wit, [1, size(wit)]).*( G./reshape(int_s + Pnu, [1, size(int_s)]) ).*reshape( gam./(1+gam), [1, size(gam)] ), 2) ) ;
    
	om_i1 = nei.*( rii.^2 - ri0.^2 );
    om_i2 = nbi.*( 1 - (1/2)*ria );
    om_iu = nei.*( riu.^2 - riuh.^2 - rius.^2 );
    om_ih = nei.*(rih.^2);
    om_is = nei.*(ris.^2);
    om_ia = xia - (1/2)*nbi.*rif;
    
    
    of_consts = struct(...
        'chi_p', chi_p, ...
        'chi_o', chi_o, ...
        'xia', xia, ...
        'xibh', xibh, ...
        'xibs', xibs, ...
        'uph_p', uph_p, ...
        'uph_R', uph_R, ...
        'ups_p', ups_p, ...
        'ups_R', ups_R, ... 
        'om_i1', om_i1, ...
        'om_i2', om_i2, ...
        'om_iu', om_iu, ...
        'om_ih', om_ih, ...
        'om_is', om_is, ...
        'om_ia', om_ia);
    
%     nu_ph = epe*di'.*brh_n;
%     nu_Rh = epe*di'.*brh_n.*prh_n + ( ( bu(:,2).*sum(bnuh_ij,2) ).*(iRuh^2) );
%     
%     nu_ps = epe*di'.*brs_n;
%     nu_Rs = epe*di'.*brs_n.*prs_n + ( ( bu(:,3).*sum(bnus_ij,2) ).*(iRus^2) );
    

end
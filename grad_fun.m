function [grad_f, H_f] = grad_fun(piu, puk, bu, chi_p, chi_R, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R, Hiu, Huh, Hus,  sys_params, auki)
    
    Bu  = sys_params.Bu;
    Bh  = sys_params.Bh;
    Bs  = sys_params.Bs;
    Pnu = sys_params.Pnu;
    Pnh = sys_params.Pnh;
    Pns = sys_params.Pns;
    I = sys_params.I;
    auki = sys_params.auki;
    
    % Computing the gradient
    
    giu = squeeze(sum(abs(Hiu).^2,1));
    
    v_iu_ur = chi_p - ((Bu/log(2))*chi_R.*(1./(Pnu./giu + piu)));
    
    v_iu = reshape(v_iu_ur.',[],1);
    
    v_uh = sum(uph_p) - ((Bh/log(2))*sum(uph_R)*(1./(Pnh./(max(svd(Huh))^2) + puk(1))));
    
    v_us = sum(ups_p) - ((Bs/log(2))*sum(ups_R)*(1./(Pns./(max(svd(Hus))^2) + puk(2))));
    
    v_bh = uph_b - auki*( 2*bu(:,1) - 1 );
    
    v_bs = ups_b - auki*( 2*bu(:,2) - 1 );
    
    grad_f = [v_iu; v_uh; v_us; v_bh; v_bs];
    
    
    
    
    % Computing the Hessian
    
    h_iu_ur = (Bu/log(2))*chi_R.*( (1./(Pnu./giu + piu)).^2 );
    
    h_iu = reshape(h_iu_ur.',[],1);
    
    h_uh = (Bh/log(2))*sum(uph_R)*(1./(Pnh./(max(svd(Huh))^2) + puk(1)).^2);
    
    h_us = (Bs/log(2))*sum(ups_R)*(1./(Pns./(max(svd(Hus))^2) + puk(2)).^2);
    
    h_b = zeros(2*I,1);
    
    H_f = diag( [ h_iu ; h_uh; h_us; h_b ] );

end
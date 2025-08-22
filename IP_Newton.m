function x = IP_Newton(piu_i, puk_i, bu_i, F_i, epe, ept, kapi, etau, ru, rs, Ti, Hiu, Huh, Hus, sys_params)
    
    tv = 1;

    piu = piu_i;
    puk = puk_i;
    bu  = bu_i;

    Giu = squeeze(sum(abs(Hiu).^2));

    % Rates and constants initial values
    Riub_i = Bu*log2( 1 + ( piu_i.*Giu/Pnu ) );
    Ruh_i  = Bh*log2( 1 + ( puk_i(1).*(max(svd(Huh))^2)/Pnh ) );
    Rus_i  = Bs*log2( 1 + ( puk_i(2).*(max(svd(Hus))^2)/Pns ) );
    
    [chi_p, chi_R, chi_i, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R] = get_it_consts(piu_i, puk_i, bu_i, F, Riub_i, Ruh_i, Rus_i, epe, ept, kapi, etau, ru, rs, Ti);

    for iop = 1:100

        % Rates and constants
        Riub = Bu*log2( 1 + ( piu.*Giu/Pnu ) );
        Ruh  = Bh*log2( 1 + ( puk(1).*(max(svd(Huh))^2)/Pnh ) );
        Rus  = Bs*log2( 1 + ( puk(2).*(max(svd(Hus))^2)/Pns ) );
    
        % [chi_p, chi_R, chi_i, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R] = get_it_consts(piu, puk, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, ru, rs, Ti);
        
    
        % Function before step
        f2 = funf(piu, puk, bu, Riub, Ruh, Rus, chi_p, chi_R, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R);
    
        % Grad and Hessian
        [grad, Hes, f_all, grads_all, H_all] = get_grads(piu, puk, bu, F, Riub_i, Ruh_i, Rus_i, Hiu, Huh, Hus, epe, ept, kapi, etau, ru, rs, Ti, sys_params, tv, piu_i, puk_i, bu_i);
        
        % Step size
        dx = - inv(Hes)*grad;
        
        % Individual step sizes
        dpiu = reshape( dx(1:I*B), [B, I] )';
        dpuk = dx(I*B + 1: I*B + 2)';
        dbu  = reshape( dx( I*B + 3:end ), [I, 2] );
        
        
        % Backtracing for step-size
        bt_a = 1/10;
        bt_b = 3/4;
        bt_l = 1;
    
        bt_ln = backt(f2, bt_a, bt_b, bt_l, grad, dx, piu, dpiu, puk, dpuk, bu, dbu, Hiu, Huh, Hus, epe, ept, kapi, etau, ru, rs, Ti, F,sys_params);
    
    
        % Update point
        piu = piu + bt_ln*dpiu;
        puk = puk + bt_ln*dpuk;
        bu  = bu  + bt_ln*dbu;
    
        % Determine Newton weight for convergence
        
        lam2 = grad'*pinv(Hes)*grad;
        ep_lam = lam2/2
        pause()
    end

end
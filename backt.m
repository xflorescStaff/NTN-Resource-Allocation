function bt_ln = backt(f2, bt_a, bt_b, bt_l, grad, dx, piu, dpiu, puk, dpuk, bu, dbu, Hiu, Huh, Hus, epe, ept, kapi, etau, ru, rs, Ti, F,sys_params)
    
    Giu = squeeze(sum(abs(Hiu).^2));

    Pnh = sys_params.Pnh;
    Pns = sys_params.Pns;
    Pnu = sys_params.Pnu;
    Bu = sys_params.Bu;
    Bh = sys_params.Bh;
    Bs = sys_params.Bs;

    % Function after step

    Riub_d = Bu*log2( 1 + ( (piu + bt_l*dpiu).*Giu/Pnu ) );
    Ruh_d  = Bh*log2( 1 + ( (puk(1) + bt_l*dpuk(1) ).*(max(svd(Huh))^2)/Pnh ) );
    Rus_d  = Bs*log2( 1 + ( (puk(2) + bt_l*dpuk(2) ).*(max(svd(Hus))^2)/Pns ) );



    % Using Exhaustive Search for now

    f1v = [];
    f2v = [];
    f3v = [];

    l_vec = 0:0.01:10;
    for lv = l_vec
        Riub_d = Bu*log2( 1 + ( (piu + lv*dpiu).*Giu/Pnu ) );
        Ruh_d  = Bh*log2( 1 + ( (puk(1) + lv*dpuk(1) ).*(max(svd(Huh))^2)/Pnh ) );
        Rus_d  = Bs*log2( 1 + ( (puk(2) + lv*dpuk(2) ).*(max(svd(Hus))^2)/Pns ) );

        % Objective Function Constants
        [chi_p_d, chi_R_d, chi_i, uph_b_d, uph_p_d, uph_R_d, ups_b_d, ups_p_d, ups_R_d] = get_it_consts(piu,...
             puk, bu, F, Riub_d, Ruh_d, Rus_d, epe, ept, kapi, etau, ru, rs, Ti);
    
        f1 = funf(piu + lv*dpiu, puk + lv*dpuk, bu + lv*dbu, Riub_d, Ruh_d, Rus_d, chi_p_d, chi_R_d, uph_b_d, uph_p_d, uph_R_d, ups_b_d, ups_p_d, ups_R_d);

        f1v = [f1v, f1];
        f2v = [f2v, f2];
        f3v = [f3v, f2 + bt_a*lv*grad'*dx];
    end

    [~, minfiv] = min(f1v);

    bt_ln = l_vec(minfiv)

    figure
    hold on
    plot(l_vec,f1v)
    plot(l_vec,f2v)
    plot(l_vec,f3v)
    % pause()


    % % Objective Function Constants
    % [chi_p_d, chi_R_d, chi_i, uph_b_d, uph_p_d, uph_R_d, ups_b_d, ups_p_d, ups_R_d] = get_it_consts(piu + bt_l*dpiu,...
    %      puk + bt_l*dpuk, bu + bt_l*dbu, F, Riub_d, Ruh_d, Rus_d, epe, ept, kapi, etau, ru, rs, Ti);
    % 
    % f1 = funf(piu + bt_l*dpiu, puk + bt_l*dpuk, bu + bt_l*dbu, Riub_d, Ruh_d, Rus_d, chi_p_d, chi_R_d, uph_b_d, uph_p_d, uph_R_d, ups_b_d, ups_p_d, ups_R_d);
    % 
    % fprintf("f1: %.8f \t\t f2: %.8f \n ", f1, f2 + bt_a*bt_l*grad'*dx)
    % 
    % 
    % if f1 <= f2 + bt_a*bt_l*grad'*dx
    %     bt_ln = bt_l;
    %     return
    % else
    %     bt_l = bt_b*bt_l;
    %     bt_ln = backt(f2, bt_a, bt_b, bt_l, grad, dx, piu, dpiu, puk, dpuk, bu, dbu, Hiu, Huh, Hus, epe, ept, kapi, etau, ru, rs, Ti, F,sys_params);
    % end

end
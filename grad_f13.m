function [grad_f13v, H_f13] = grad_f13(piu, puk, nij, chi_p_t, chi_R_t, uph_b_t, uph_bi_t, uph_R_t, ups_b_t, ups_bi_t, ups_R_t, Hiu, Huh, Hus,  sys_params)
    
    Bu  = sys_params.Bu;
    Bh  = sys_params.Bh;
    Bs  = sys_params.Bs;
    Pnu = sys_params.Pnu;
    Pnh = sys_params.Pnh;
    Pns = sys_params.Pns;
    I = sys_params.I;
    B = sys_params.B;
    
    % Computing the gradient
    
    giu = squeeze(sum(abs(Hiu).^2,1));
    
    v_iu_ur = chi_p_t - ((Bu/log(2))*chi_R_t.*(1./(Pnu./giu + piu)));
    
    v_iu_t = reshape(v_iu_ur.',[],1);
    
    v_t = kron(v_iu_t, ones(1,I));
    
    M_t = kron(eye(I),ones(size(piu,2),1));
    
    v_iu = v_t.*M_t;
    
    v_uh = ( - ((Bh/log(2))*uph_R_t*(1./(Pnh./(max(svd(Huh))^2) + puk(1)))) )';
    
    v_us = ( - ((Bs/log(2))*ups_R_t*(1./(Pns./(max(svd(Hus))^2) + puk(2)))) )';
    
    
    
    v_bh = diag(uph_bi_t) + uph_b_t.*nij;

    v_bs = diag(ups_bi_t) + ups_b_t.*nij;


    
    grad_f13v = [v_iu; v_uh; v_us; v_bh; v_bs];
    
    
    % --------------------------------------------------------------------------
    
    
    
    % Computing the Hessian
    

    h_iu_ur = (Bu/log(2))*chi_R_t.*( (1./(Pnu./giu + piu)).^2 ) ;
    
    h_iu_t = reshape(h_iu_ur.',[],1);
    
    h_t = kron(h_iu_t, ones(1,I));

    M_t = kron(eye(I),ones(size(piu,2),1));
    
    h_iu = h_t.*M_t;


    
    h_uh = ( (Bh/log(2))*uph_R_t*(1./(Pnh./(max(svd(Huh))^2) + puk(1)).^2) )';
    
    h_us = ( (Bs/log(2))*ups_R_t*(1./(Pns./(max(svd(Hus))^2) + puk(2)).^2) )';
    
    h_b = zeros(2*I,I);

    M_f = [ h_iu ; h_uh; h_us; h_b ];

    M_fr = reshape(M_f, [size(M_f,1), 1, size(M_f,2)]);

    M_tr = ones([size(M_f,1), size(M_f,1), size(M_f,2)]);
    
    M_ftr = M_fr.*M_tr;

    M_et = eye(size(M_f,1));

    H_f13 = M_ftr.*M_et;


end
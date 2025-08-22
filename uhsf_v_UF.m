function [Phi_v, Phi_all] =  uhsf_v_UF(piu_v, puk_v, rhx_v, bu_v, F_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v, all_params)
    
    U = size(piu_v,1);
    Phi_v = zeros(U,1);

    for u=1:U
        Phi_v(u) = uhsf_UF(piu_v{u}, puk_v{u}, rhx_v{u}, bu_v{u}, F_v{u}, Riub_v{u}, Ruh_v{u}, Rus_v{u}, epe, ept, kapi, etau, Ti_c{u}, tus_v(u), all_params);
    end
    
    Phi_all = sum(Phi_v);
    
end
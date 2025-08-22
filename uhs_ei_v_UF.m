function ei_v = uhs_ei_v_UF(F_v, rho_v, bu_v, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c)
                
    U       = size(F_v,1);
    ei_v    = cell(U,1);

    for u=1:U
        ei_v{u} = uhs_ei(F_v{u}, rho_v{u}, bu_v{u}, piuloc_v{u}, puks_v{u}, Riub_v{u}, Ruh_v{u}, Rus_v{u}, kapi, etau, Ti_c{u});                  
    end
    
end
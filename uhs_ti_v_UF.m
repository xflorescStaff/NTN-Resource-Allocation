function tdi_v =  uhs_ti_v_UF(F_v, rhx_v, bu_v, Riub_v, Ruh_v, Rus_v, Ti_c, tus_v, all_params)
    
    U = size(F_v,1);
    tdi_v = cell(U,1);

    for u=1:U
        tdi_v{u} = uhs_ti(F_v{u}, rhx_v{u}, bu_v{u}, Riub_v{u}, Ruh_v{u}, Rus_v{u}, Ti_c{u}, tus_v(u), all_params);
    end
    
end
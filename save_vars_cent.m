function [del_V, ene_V, phi_V, del_all_V, ene_all_V, phi_all_V, buu_all_V, tic_all_V] = save_vars_cent(  ...
                                del_V, ene_V, phi_V, ...
                                del_all_V, ene_all_V, phi_all_V, buu_all_V, tic_all_V, ...
                                eval_vars, opti_vars, all_params, iVar)

    structUnrol(eval_vars)
    structUnrol(opti_vars)

    ti_rol = [];
    ei_rol = [];
    for k=1:size(delay_c,2)
        ti_rol(:,:,k) = cell2mat(delay_c{k}');
        ei_rol(:,:,k) = cell2mat(energ_c{k}');
    end

    del_V(iVar) = sum(ti_rol(:,:,end), [1,2]);
    ene_V(iVar) = sum(ei_rol(:,:,end), [1,2]);
    phi_V(iVar) = Phi_vec(end);

    del_all_V{iVar} = delay_c;
    ene_all_V{iVar} = energ_c;
    phi_all_V{iVar} = Phi_all;
    buu_all_V{iVar} = bu;
    tic_all_V{iVar} = all_params.Ti_c;
end
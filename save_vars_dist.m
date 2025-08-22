function [del_V, ene_V, phi_V, del_all_V, ene_all_V, phi_all_V, buu_all_V, tic_all_V] = save_vars_dist(  ...
                                del_V, ene_V, phi_V, ...
                                del_all_V, ene_all_V, phi_all_V, buu_all_V, tic_all_V, ...
                                eval_vars_v, opti_vars_v, all_params, iVar)

    del_V{iVar}      = zeros(1,all_params.U,1);
    ene_V{iVar}      = zeros(1,all_params.U,1);
    phi_V{iVar}      = zeros(1,all_params.U,1);
    
    del_all_V{iVar} = cell(all_params.U,1);
    ene_all_V{iVar} = cell(all_params.U,1);
    phi_all_V{iVar} = cell(all_params.U,1);
    buu_all_V{iVar} = cell(all_params.U,1);
    tic_all_V{iVar} = cell(all_params.U,1);


    for u=1:all_params.U
        structUnrol(eval_vars_v{u})
        structUnrol(opti_vars_v{u})
    
        ti_rol = [];
        ei_rol = [];
        for k=1:size(delay_c,2)
            ti_rol(:,:,k) = cell2mat(delay_c{k}');
            ei_rol(:,:,k) = cell2mat(energ_c{k}');
        end
         
        del_V{iVar}(u) = sum(ti_rol(:,:,end), [1,2]);
        ene_V{iVar}(u) = sum(ei_rol(:,:,end), [1,2]);
        phi_V{iVar}(u) = Phi_vec(end);
    
        del_all_V{iVar}{u} = delay_c;
        ene_all_V{iVar}{u} = energ_c;
        phi_all_V{iVar}{u} = Phi_all;
        buu_all_V{iVar}{u} = bu;
        tic_all_V{iVar}{u} = all_params.Ti_c{u};

        % del_all_V{iVar}{u} = delay_c;
        % ene_all_V{iVar}{u} = energ_c;
        % phi_all_V{iVar}{u} = Phi_all;
        % buu_all_V{iVar}{u} = bu;
        % tic_all_V{iVar}{u} = all_params.Ti_c{u};
    end
end
function [eval_vars_v, opti_vars_v, all_params_all] = solve_all_ind(all_params)

    [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(all_params.sys_res_all, all_params.sys_params_c, all_params.Ti_c, 1); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform, 4: no partition)
    
    eval_vars_v     = cell(all_params.U,1);
    opti_vars_v     = cell(all_params.U,1);
    all_params_all  = cell(all_params.U,1);
    for u=1:all_params.U
        all_params_u = all_params;
        all_params_u.sys_res_all    = sys_res_c{u};
        
        all_params_u.A_c            = all_params.A_c(u);
        all_params_u.Auh_c          = all_params.Auh_c(u);
        all_params_u.Aus_c          = all_params.Aus_c(u);
        all_params_u.Fhu            = Fhu_vec(u);
        all_params_u.sys_res_all.Fhu = Fhu_vec(u);
        for n=1:size(all_params_u.sys_params_c,1)
            all_params_u.sys_params_c{n}.Fhu = Fhu_vec(n);
        end
        all_params_u.Fsu            = Fsu_vec(u);
        all_params_u.sys_res_all.Fsu = Fsu_vec(u);
        for n=1:size(all_params_u.sys_params_c,1)
            all_params_u.sys_params_c{n}.Fsu = Fsu_vec(n);
        end
        all_params_u.Hiu_c          = all_params.Hiu_c(u);
        all_params_u.Huh_c          = all_params.Huh_c(u);
        all_params_u.Hus_c          = all_params.Hus_c(u);
        all_params_u.I_v            = all_params.I_v(u);
        all_params_u.Ti_c           = all_params.Ti_c(u);
        all_params_u.Ux             = all_params.Ux(u);
        all_params_u.Uy             = all_params.Uy(u);
        all_params_u.Uz             = all_params.Uz(u);
        all_params_u.ri_c           = all_params.ri_c(u);
        all_params_u.ru_v           = all_params.ru_v(:,u);
        all_params_u.ru_v           = sys_params_c{u};
        all_params_u.tus_v          = all_params.tus_v(u);
        all_params_u.It             = all_params.I_v(u);
        all_params_u.U              = 1;
        all_params_u.sys_res_all.U  = 1;
        

        


        [eval_vars_v{u}, opti_vars_v{u}]    = solve_all_cent(all_params_u);
        all_params_all{u}                   = all_params_u;
    end
        
end


function [eval_vars_v, opti_vars_v, all_params_all] = solve_all_modes_UF(all_params, mode)
    switch mode
        case 0
            % [eval_vars_v, opti_vars_v, all_params_all] = solve_all_ind(all_params);
            [eval_vars_v, opti_vars_v, all_params_all] = solve_all_ind_feas(all_params);
        case 1
            [eval_vars_v, opti_vars_v] = solve_all_cent_UF(all_params);
            % [eval_vars_v, opti_vars_v] = solve_all_cent(all_params);
            all_params_all = all_params;
        otherwise
            warning('Non-valid optimization mode!')
    end
end
function all_params_v = adjust_delay(all_params, del_op_all_i)
    all_params_v = cell(4*5,1);
    for j=1:4
        for i=1:5
            k = ((j-1)*5)+i;
            all_params_v{k} = all_params;
            for u=1:all_params.U
                ti = all_params.Ti_c{u}(3,:);
                tf = max( ti  - del_op_all_i.t_op_v{j}(i) , 0);
                all_params_v{k}.Ti_c{u}(3,:) = tf;
                all_params_v{k}.ta = del_op_all_i.t_op_v{j}(i);
            end
        end
    end

    all_params_m = cell()

    
    % str_cases
    % j = 1 ; Baseline
    % j = 2 ; No LEO
    % j = 3 ; No HAPS
    % j = 4 ; Non-Adaptive

    % str_modes
    % i= 1 ; Independent Resources - Fully Distributed (IoT-UAV)
    % i= 2 ; Independent Resources - Fully UAV (UAV)
    % i= 3 ; Central Resources - Extensively Distributed (IoT-UAV, messaging through HAPS)
    % i= 4 ; Central Resources - Distributed (UAV, no IOTs)
    % i= 5 ; Completely Centralized (HAPS)

end


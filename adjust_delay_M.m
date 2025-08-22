function all_params_v = adjust_delay_M(all_params, del_op_all_i, opal, inds_struct)
    
    N_ = size(opal,2);

    all_params_v = cell(N_,1);

    for n_ = 1:N_
            % I map the respective node case
        if      inds_struct.strc(opal(n_)) == 1
            m = 1;
        elseif  ismember( inds_struct.strc(opal(n_)) , [4,5,6,9] )
            m = 1;
        elseif  ismember( inds_struct.strc(opal(n_)) , [2,7] )
            m = 2;
        elseif  ismember( inds_struct.strc(opal(n_)) , [3,8] )
            m = 3;
        elseif  ismember( inds_struct.strc(opal(n_)) , [10] )
            m = 5;
        end
        
        if inds_struct.mods(opal(n_)) == 1        % If it is non-adaptive it supersedes the node case (also assumed all nodes)
            m = 4;
        end

        ji = inds_struct.strm(opal(n_));        % Map the optimization type

        ta = del_op_all_i.t_op_v{m}(ji);        % Get the corresponding exec. delay
        
        all_params_v{n_} = all_params;
        for u=1:all_params.U
            ti = all_params.Ti_c{u}(3,:);
            tf = max( ti  - ta , 0);
            all_params_v{n_}.Ti_c{u}(3,:) = tf;
            all_params_v{n_}.ta = ta;
        end

        % inds_struct.strm(opal(n_))
    end
    
    % str_cases (strc)
    % j = 1 ; All Nodes
    % j = 2 ; No LEO  (Fair)
    % j = 3 ; No HAPS (Fair)
    % j = 4 ; No UAV  (Fair to-LEO)
    % j = 5 ; No UAV  (Fair to-HAPS)
    % j = 6 ; No UAV  (Fair to-LEO/HAPS)
    % j = 7 ; No LEO  (None)
    % j = 8 ; No HAPS (None)
    % j = 9 ; No UAV  (None)
    
    % str_adapt (mods)
    % k = 1 ; Adaptive
    % k = 2 ; Non-Adaptive

    % str_modes (strm)
    % i = 1 ; Independent Resources - Fully Distributed (IoT-UAV)
    % i = 2 ; Independent Resources - Fully UAV (UAV)
    % i = 3 ; Central Resources - Extensively Distributed (IoT-UAV, messaging through HAPS)
    % i = 4 ; Central Resources - Distributed (UAV, no IOTs)
    % i = 5 ; Completely Centralized (HAPS)
    
    % del_op_all{iVar}.t_op_v
    % m = 1 ; All Nodes;
    % m = 2 ; No LEO
    % m = 3 ; No HAPS
    % m = 4 ; Non-Adaptive

    % del_op_all{iVar}.t_op_v{m}
    % i = 1 ; Independent Resources - Fully Distributed (IoT-UAV)
    % i = 2 ; Independent Resources - Fully UAV (UAV)
    % i = 3 ; Central Resources - Extensively Distributed (IoT-UAV, messaging through HAPS)
    % i = 4 ; Central Resources - Distributed (UAV, no IOTs)
    % i = 5 ; Completely Centralized (HAPS)





    % Maps: str_cases -> del_op_all{iVar}.t_op_v
    % j = 1         =>  m = 1
    % j = 4,5,6,9   =>  m = 1       % I am assuming No-UAV does not change from All nodes. May need to get revised
    % j = 2,7       =>  m = 2
    % j = 3,8       =>  m = 3
    
    % Maps: str_adapt -> del_op_all{iVar}.t_op_v
    % k = 1         =>  m = 1
    % k = 2         =>  m = 4

    % k= 2 only works for j = 1
    


    

end


function [bu_min_post, rho_min_post, F_min_post, Fun_post] = post_SNC_processing_UF(Ti_c, bu_min_snc, rho_min_snc, F_min_snc, Fun_nln,...
                            Riub_v, Ruh_v, Rus_v, piuloc_v, puks_v, Vv_v,...
                            Fhun, Fsun, tus_v, epe, ept, etau, kapi, all_params, snc_inds)
    U = all_params.U;
    % SNC Tasks not allocated, allocate as OPC
    bu_min_post     = bu_min_snc;
    rho_min_post    = rho_min_snc;
    F_min_post      = F_min_snc;
    snc_opc_inds    = cell(U,1);
    Fun_post        = Fun_nln;
    for u=1:U
        snc_opc_inds{u} = find(bu_min_snc{u}(snc_inds{u},1) == 0);
        cross_inds = snc_inds{u}(snc_opc_inds{u});

        Ti      = Ti_c{u};
        Riub    = Riub_v{u};
        Ruh     = Ruh_v{u};
        Rus     = Rus_v{u};
        piuloc  = piuloc_v{u};
        puks    = puks_v{u};
        Vv      = Vv_v{u};
        tus_u   = tus_v(u);
        
        bu      = bu_min_snc{u};
        Fun_u   = Fun_nln(u);
        F_v_u   = F_min_snc{u};
        Vv(:,sum(rho_min_snc{u},1)>=1) = Inf;

        


        di = Ti(1,:);
        ci = Ti(2,:);
        ti = ones(size(Ti(3,:)));                                       % CHANGE HERE

        
        
        % Initialize computation frequencies
        Fn      = F_v_u;
        % Fn(:,1) = F_v_u(:,1);
        Fn(:,2) = init_F_opt( Ti, Fun_u,  bu(:,1) ); 
        Fn(:,3) = init_F_opt( Ti, Fhun, 0*bu(:,1) );
        Fn(:,4) = init_F_opt( Ti, Fsun,   bu(:,1) );
    
            
    
        % Fn_v{u} = Fn;
    
        if sum(Fn<0, 'all')
            % Check if it is a matter of precision.
            Fnt = Fn(Fn<0);
            if max(abs(Fnt)) > 1e-2
               fprintf("Negative computation init!\n")
                pause() 
            else
                Fn(Fn<0) = 0; % It's a precision error, correct
                if Fun_u<0; Fun_u=0; end
                if Fhun<0; Fhun=0; end
                if Fsun<0; Fsun=0; end
            end
        end



        
        
        [co, ~, ~] = get_greed_mat(di, ci, ti, bu, Fn, piuloc, puks, Riub, Ruh, Rus, kapi, ept, epe, etau, tus_u );
        
        % Form decision matrices
        Uu           = co;
        Uu           = Uu .* Vv;
        Uu(Uu==-Inf)  = Inf;
        Uu(isnan(Uu)) = Inf;
        
        if ~isempty(snc_opc_inds{u})
        
                % Get the corresponding costs
            Uu_opc = Uu(cross_inds,:);
            
                % Get minimum resources per channel for OPC nodes
            Riui = Riub(cross_inds, :);                                          % Rates of all OPC nodes
            ai = di(cross_inds)'./Riui;                                               % Delay of IoT-UAV link
            f_min_i = di(cross_inds)'.*ci(cross_inds)'./( ti(cross_inds)' - ai);     % Minimum resources needed per task-subchannel
            
            % Vv_opc = ones(size(Uu_opc));
            Vv_opc = Vv(cross_inds,:);
            for i=1:size(Uu_opc,1)
                % Allocate one by one!
                    % Choose the one that requires the smallest amount of resources
                UuVv                = f_min_i.*Vv_opc;
                UuVv(UuVv==-Inf)    = Inf;
                UuVv(isnan(UuVv))   = Inf;
        
                [mvu,  miu]   = min(UuVv,[],"all");
                [iiu,  ibu]   = ind2sub(size(UuVv), miu);
                
                    % Check if UAV has enough resources
                % if f_min_i(iiu,  ibu) > Fun_u
                if ( f_min_i(iiu,  ibu) - Fun_u ) > 1e-3
                    % Insufficient resources, finish allocation
                    break;
                end
        
                    % Offload and assign resources
                rho_min_post{u}(cross_inds(iiu), ibu)  = 1;                    % Set the rho offloading variable
                bu_min_post{u}(cross_inds(iiu), 1)     = 1;                    % Set corresponding IoT-UAV offloading
                F_min_post{u}(cross_inds(iiu), 2)      = f_min_i(iiu, ibu);    % Assign the resources
                

                Fun_u = Fun_u - f_min_i(iiu,  ibu);             % Adjust total resources available at UAV
                    % Block node and subchannel
                Vv_opc( : ,ibu) = Inf;
                Vv_opc(iiu, : ) = Inf;
            end

        end
        Fun_post(u) = Fun_u;
    end

end
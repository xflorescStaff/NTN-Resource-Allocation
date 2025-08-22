function [bu_min_opc, rho_b_opc, f_min_opc, lnf_inds, snc_inds, opc_inds, Fun_] = LnF_processing(Ti_c, bu_v, Riub_v, Ruh_v, Rus_v, piuloc_v, puks_v, Vv_v, vh_v, vs_v,...
                            F_v, Fn_v, Fun,  Fhun, Fsun, I_v, tus_v, epe, ept, etau, kapi, alc_all, all_params)

    U           = size(piuloc_v,1);
    B           = all_params.B;
    
    Fun_ = Fun;

    bu_min_opc     = cell(U,1);
    rho_b_opc     = cell(U,1);
    f_min_opc     = cell(U,1);
    lnf_inds    = cell(U,1);
    opc_inds    = cell(U,1);
    snc_inds    = cell(U,1);

    % % Prepare SNC tasks
    % piuloc_snc   = piuloc_v;
    % Riub_snc     = Riub_v;
    % bu_snc       = bu_v;
    % F_snc        = F_v;
    % I_snc        = I_v;
    % Ti_snc       = Ti_c;
    % 
    % % Prepare non LnF tasks
    % piuloc_nln   = piuloc_v;
    % Riub_nln     = Riub_v;
    % bu_nln       = bu_v;
    % F_nln        = F_v;
    % I_nln        = I_v;
    % Ti_nln       = Ti_c;

    % Local UAV OPC processing and non-OPC gathering
    for u = 1:U
        % UAV instantiation
        Ti      = Ti_c{u};
        bu      = bu_v{u};
        Riub    = Riub_v{u};
        Ruh     = Ruh_v{u};
        Rus     = Rus_v{u};
        piuloc  = piuloc_v{u};
        puks    = puks_v{u};
        Vv      = Vv_v{u};
        vh      = vh_v{u};
        vs      = vs_v{u};
        F_v_u   = F_v{u};
        Fun_u   = Fun_(u);
        tus_u   = tus_v(u);

        rho_b_opc{u}    = zeros(I_v(u),B);
        bu_min_opc{u}   = zeros(I_v(u),3);
        f_min_opc{u}    = zeros(I_v(u),1);


        di = Ti(1,:);
        ci = Ti(2,:);
        ti = Ti(3,:);
        
        % Initialize computation frequencies
        Fn      = zeros(size(F_v_u));
        Fn(:,1) = F_v_u(:,1);
        Fn(:,2) = init_F_opt( Ti, Fun_u,  bu(:,1) ); % This function only considers tasks not included in bu(:,1)
        Fn(:,3) = init_F_opt( Ti, Fhun, bu(:,1) );
        Fn(:,4) = init_F_opt( Ti, Fsun, bu(:,1) );
    
        Fn_v{u} = Fn;
    
        if sum(Fn<0, 'all')
            % Check if it is a matter of precision.
            Fnt = Fn(Fn<0);
            if max(abs(Fnt)) > 1e-2
               fprintf("Negative computation init!\n")
                pause() 
            else
                Fn(Fn<0) = 0; % It's a precision error, correct
                if Fun_u<0; Fun_(u)=0; Fun_u=0; end
                if Fhun<0; Fhun=0; end
                if Fsun<0; Fsun=0; end
            end
        end
    
        F_vec = [Fun_u, Fhun, Fsun];
        
        % It's really an issue if either Fn(:,1) or Fn(:,2) equal zero.
        %   If Fn(:,3) or Fn(:,4) are zero, then the link will not be
        %   chosen.

        % For the moment lets just deal with the case where the UAV
        % frequency equals 0
        % PSYCHE! it messes things up even before whrn setting the IoT-UAV
        % powers. Lets try to just set the frequency to something very
        % small.
        % iF1 = 1./Fn(:,1);
        % iF2 = 1./Fn(:,2);
        % iF3 = 1./Fn(:,3);
        % iF4 = 1./Fn(:,4);



        % Compute constants
        [co, nh, ns] = get_greed_mat(di, ci, ti, bu, Fn, piuloc, puks, Riub, Ruh, Rus, kapi, ept, epe, etau, tus_u );
        %     % IoT - UAV
        % co = (ept*di'.*ci'./ti').*( 1./Fn(:,2) - 1./Fn(:,1) ) + epe*etau*di' - epe*kapi*(Fn(:,1).^2).*di'.*ci'...
        %     +(ept*di'./ti').*(1./Riub) + epe*di'.*piuloc./Riub;
        % 
        %     % UAV - HAPS
        % nh  = (ept*di'.*ci'./ti').*( 1./Fn(:,3) - 1./Fn(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
        %      +(ept*di'     ./Ruh)*( (1./ti)*bu(:,2) ) ...
        %      +(ept*(1./ti')./Ruh)*( di     *bu(:,2) ) ...
        %      +(ept*di'./ti').*(1./Ruh);
        % 
        %     % UAV - LEO
        % ns   = (ept*di'.*ci'./ti').*( 1./Fn(:,4) - 1./Fn(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
        %      +(ept*di'     ./Rus)*( (1./ti)*bu(:,3) ) ...
        %      +(ept*(1./ti')./Rus)*( di     *bu(:,3) ) ...
        %      +(ept*di'./ti').*(1./Rus) ...
        %    + 2*ept*(1./ti')*tus_u;

        
        % Form decision matrices
        Uu           = co;
        Uu           = Uu .* Vv;
        Uu(Uu==-Inf)  = Inf;
        Uu(isnan(Uu)) = Inf;
    
        ubh         = nh;
        Uvh         = Uu + ubh.*vh;
        Uvh(Uvh>0)  = 0;
        Uvh         = Uvh.*(-sign(ubh));
        Uvh(Uvh==-Inf)  = Inf;
        Uvh(isnan(Uvh)) = Inf;
    
        ubs         = ns;
        Uvs         = Uu + ubs.*vs;
        Uvs(Uvs>0)  = 0;
        Uvs         = Uvs.*(-sign(ubs));
        Uvs(Uvs==-Inf)  = Inf;
        Uvs(isnan(Uvs)) = Inf;
        
        








                    % % -----------------------------------------------------------------
                    % Uu_ = Uu;
                    % Uvh_ = Uvh;
                    % Uvs_ = Uvs;
                    % alc_all_ = alc_all{u};
                    % di_ = di;
                    % % -----------------------------------------------------------------
                    % Uu  = 2.1+randn(size(Uu));
                    % Uvh = 2.1+randn(size(Uu));
                    % Uvs = 2.1+randn(size(Uu));
                    % alc_all{u} = alc_all_;
                    % alc_all{u}(randperm(17,5)) = 0;
                    % di_m = 10e5;
                    % di_M = 10e6;
                    % di = di_m + (di_M- di_m)*rand(size(di_));
                    % % -----------------------------------------------------------------







        % OPC Task Offloading and resource allocation ---------------------
        
        % Get indeces of LnF nodes
        lnf_inds{u}    = find(alc_all{u}'==1);

        % Get costs of LnF nodes
        Uu_if       = Uu(lnf_inds{u},:);
        Uvh_if      = Uvh(lnf_inds{u},:);
        Uvs_if      = Uvs(lnf_inds{u},:);
    
        % Identify OPC tasks (no negative costs)
        uvu_opc = sum(Uu_if< 0,2) ==0;  % For offloading at UAV
        uvh_opc = sum(Uvh_if<0,2) ==0;  % For offloading at HAPS
        uvs_opc = sum(Uvs_if<0,2) ==0;  % For offloading at LEO
        opc_all = uvu_opc.*uvh_opc.*uvs_opc;   % For offloading anywhere
        opc_inds{u} = lnf_inds{u}(opc_all==1);            % Indices (original) of OPC tasks
        snc_inds{u} = setdiff(lnf_inds{u}, opc_inds{u});     % Indices (original) of SNC tasks
    
        
        
        % Allocate OPC tasks
        if ~isempty(opc_inds{u})
        
                % Get the corresponding costs
            Uu_opc = Uu(opc_inds{u},:);
            
                % Get minimum resources per channel for OPC nodes
            Riui = Riub_v{u}(opc_inds{u}, :);                                          % Rates of all OPC nodes
            ai = di(opc_inds{u})'./Riui;                                               % Delay of IoT-UAV link
            f_min_i = di(opc_inds{u})'.*ci(opc_inds{u})'./( ti(opc_inds{u})' - ai);     % Minimum resources needed per task-subchannel
            
            Vv_opc = ones(size(Uu_opc));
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
                rho_b_opc{u}(opc_inds{u}(iiu), ibu) = 1;                   % Set the rho offloading variable
                bu_min_opc{u}(opc_inds{u}(iiu), 1) = 1;                    % Set corresponding IoT-UAV offloading
    
    
                f_min_opc{u}(opc_inds{u}(iiu)) = f_min_i(iiu, ibu);  % Assign the resources
                Fun_u = Fun_u - f_min_i(iiu,  ibu);             % Adjust total resources available at UAV
                    % Block node and subchannel
                Vv_opc(:  ,ibu) = Inf;
                Vv_opc(iiu,:  ) = Inf;
            end

        end

        Fun_(u) = Fun_u;

        % % Prepare SNC tasks
        % piuloc_snc{u}   = piuloc_v{u}(snc_inds{u},:);
        % Riub_snc{u}     = Riub_v{u}(snc_inds{u},:)  ;
        % bu_snc{u}       = bu_v{u}(snc_inds{u},:)    ;
        % F_snc{u}        = F_v{u}(snc_inds{u},:)     ;
        % I_snc(u)        = size(snc_inds{u},1)       ; 
        % Ti_snc{u}       = Ti_c{u}(:,snc_inds{u})    ;
        % 
        % % Prepare non-LnF tasks
        % nlnf_inds       = setdiff(1:I_v(u),lnf_inds)';
        % 
        % piuloc_nln{u}   = piuloc_v{u}(nlnf_inds{u},:);
        % Riub_nln{u}     = Riub_v{u}(nlnf_inds{u},:)  ;
        % bu_nln{u}       = bu_v{u}(nlnf_inds{u},:)    ;
        % F_nln{u}        = F_v{u}(nlnf_inds{u},:)     ;
        % I_nln(u)        = size(nlnf_inds{u},1)       ; 
        % Ti_nln{u}       = Ti_c{u}(:,nlnf_inds{u})    ;

    end

    % % Prepare outputs
    % [bu_min_snc, rho_min_snc, F_min_snc, Phi_eac_snc, ti_eac_snc, ei_eac_snc]
    % 
    % bu_min_opc{u}
    % rho_b_opc{u}
    % f_min_opc{u}
    % 
    % [bu_min_opc, rho_b_opc, f_min_opc, snc_inds, opc_inds]

    % snc_params = struct();
    % snc_params.piuloc_snc = piuloc_snc;
    % snc_params.Riub_snc = Riub_snc;
    % snc_params.bu_snc = bu_snc;
    % snc_params.F_snc = F_snc;
    % snc_params.I_snc = I_snc;
    % snc_params.Ti_snc = Ti_snc;
    % 
    % nln_params = struct();
    % nln_params.piuloc_nln = piuloc_nln;
    % nln_params.Riub_nln = Riub_nln;
    % nln_params.bu_nln = bu_nln;
    % nln_params.F_nln = F_nln;
    % nln_params.I_nln = I_nln;
    % nln_params.Ti_nln = Ti_nln;
    
    
    % Run QTCAJOSA for SNC tasks
    % Not quite. I cannot just send only a subset of the tasks to the
    % QTCAJOSA, because they would eat up all of the resources. I need a
    % different function that performs all inits with all the nodes
    % considered, but only chooses from the subset.
    
    
    % [bu_min_snc, rho_min_snc, F_min_snc, Phi_eac_snc, ti_eac_snc, ei_eac_snc] = greedy_solve_cent( ...
    %                                                     piuloc_snc, ...
    %                                                     puks_v, ...
    %                                                     Riub_snc, ...
    %                                                     Ruh_v, ...
    %                                                     Rus_v, ...
    %                                                     B, ...
    %                                                     F_snc, ...
    %                                                     Fun, ...
    %                                                     Fhun, ...
    %                                                     Fsun, ...
    %                                                     I_snc, ...
    %                                                     ept, epe, etau, kapi, ...
    %                                                     tus_v, ...
    %                                                     Ti_snc, ...
    %                                                     all_params);
    % 
    % % Update computing resources
    % 
    % 
    % % Run QTCAJOSA for non LNF tasks
    % [bu_min_snc, rho_min_snc, F_min_snc, Phi_eac_snc, ti_eac_snc, ei_eac_snc] = greedy_solve_cent( ...
    %                                                     piuloc_nln, ...
    %                                                     puks_v, ...
    %                                                     Riub_nln, ...
    %                                                     Ruh_v, ...
    %                                                     Rus_v, ...
    %                                                     B, ...
    %                                                     F_nln, ...
    %                                                     Fun, ...
    %                                                     Fhun, ...
    %                                                     Fsun, ...
    %                                                     I_nln, ...
    %                                                     ept, epe, etau, kapi, ...
    %                                                     tus_v, ...
    %                                                     Ti_nln, ...
    %                                                     all_params);

end
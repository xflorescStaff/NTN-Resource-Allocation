%%
Ax = zeros(1,5);
Bx = zeros(1,5);
[Ax(2), Bx(3)] = test_func(1,2)

%%
Uu_ = Uu;
Uvh_ = Uvh;
Uvs_ = Uvs;
alc_all_ = alc_all{u};
di_ = di;

%%    
% Feasibility -------------------------------------------------
    % Tm = (randi(2,size(Uu)) - 1.5)*2
    Uu  = 1.5+randn(size(Uu));
    Uvh = 1.5+randn(size(Uu));
    Uvs = 1.5+randn(size(Uu));
    alc_all{u}(randperm(17,5)) = 0;
    % -------------------------------------------------------------
    Uu_if  = alc_all{u}'.*Uu;           % Matrices of only LnF tasks
    Uvh_if = alc_all{u}'.*Uvh;
    Uvs_if = alc_all{u}'.*Uvs;
    
    Uu_if( isnan(Uu_if) ) = 0;          % Set NaNs to 0
    Uvh_if(isnan(Uvh_if)) = 0;          % Set NaNs to 0
    Uvs_if(isnan(Uvs_if)) = 0;

    uvu_neg = sum(Uu_if<0,2)>0;
    uvh_neg = sum(Uvh_if<0,2)>0;
    uvs_neg = sum(Uvs_if<0,2)>0;
%%
        Uu  = 2.1+randn(size(Uu));
        Uvh = 2.1+randn(size(Uu));
        Uvs = 2.1+randn(size(Uu));
        alc_all{u} = alc_all_;
        alc_all{u}(randperm(17,5)) = 0;
        di_m = 10e5;
        di_M = 10e6;
        di = di_m + (di_M- di_m)*rand(size(di_));
    rho_b_v           = zeros(size(Uu));



    % Get indeces of LnF nodes
    lnf_inds    = find(alc_all{u}'==1);
    % Get costs of LnF nodes
    Uu_if       = Uu(lnf_inds,:);
    Uvh_if      = Uvh(lnf_inds,:);
    Uvs_if      = Uvs(lnf_inds,:);

    % Identify OPC tasks (no negative costs)
    uvu_opc = sum(Uu_if< 0,2) ==0;  % For offloading at UAV
    uvh_opc = sum(Uvh_if<0,2) ==0;  % For offloading at HAPS
    uvs_opc = sum(Uvs_if<0,2) ==0;  % For offloading at LEO
    opc_all = uvu_opc.*uvh_opc.*uvs_opc;   % For offloading anywhere
    opc_inds = lnf_inds(opc_all==1);        % Indices (original) of OPC tasks

    
    
    % Allocate OPC tasks
        % Get the corresponding costs
    Uu_opc = Uu(opc_inds,:);
    F_opc = zeros(size(opc_inds));          % Vector to hold the resources of the OPC nodes
    
        % Allocate one by one to local UAV
    Riui = Riub_v{u}(opc_inds, :);                                          % Rates of all OPC nodes
    ai = di(opc_inds)'./Riui;                                               % Delay of IoT-UAV link
    f_min_i = di(opc_inds(i))*ci(opc_inds(i))./( ti(opc_inds(i)) - ai);     % Minimum resources needed per task-subchannel
    
    Vv_opc = ones(size(Uu_opc));
    f_min_v = zeros(size(opc_inds));
    for i=1:size(Uu_opc,1)
        % Allocate one by one!
            % Choose the one that requires the smallest amount of resources
        UuVv                = f_min_i.*Vv_opc;
        UuVv(UuVv==-Inf)    = Inf;
        UuVv(isnan(UuVv))   = Inf;

        [mvu,  miu]   = min(UuVv,[],"all");
        [iiu,  ibu]   = ind2sub(size(UuVv), miu);
        
            % Check if UAV has enough resources
        if f_min_i(iiu,  ibu) > Fun_u
            % Insufficient resources, finish allocation
            break;
        end

            % Offload and assign resources
        rho_b_v(opc_inds(iiu), ibu) = 1;                % Set the rho offloading variable
        F_opc(iiu) = f_min_i(iiu,  ibu);                % Assign the resources
        Fun_u = Fun_u - f_min_i(iiu,  ibu);             % Adjust total resources available at UAV

            % Block node and subchannel
        Vv_opc(:  ,ibu) = Inf;
        Vv_opc(iiu,:  ) = Inf;
    end




        % Assign minimum resources to each at UAV
    
    % au      = di'./Riuu;
    % f_min = dx'.*cx'./(tx' - ax);

        % Check if enough resources at UAV
        % If not, remove the one with highest resources and try again



    sum(opc_all)
%%

    sum( uvu_neg - alc_all{u}')
    sum( uvh_neg - alc_all{u}')
    sum( uvs_neg - alc_all{u}')
    % Allocate minimum resources to OPC tasks


%%
    while 1==1
       pause() 

    end

    % -------------------------------------------------------------
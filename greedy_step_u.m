function [Fn, F_vec, inds_u] = greedy_step_u(Ti,      bu,      Riub,      Ruh,      Rus,      piuloc,      puks,      Vv,      vh,      vs,...
                            F_v_u, Fun_u,  Fhun, Fsun, tus_u,    epe, ept, etau, kapi)
%[Fn_v{u}, inds_u] = greedy_step_u(Ti_c{u}, bu_v{u}, Riub_v{u}, Ruh_v{u}, Rus_v{u}, piuloc_v{u}, puks_v{u}, Vv_v{u}, vh_v{u}, vs_v{u},...
           %               F_v{u}, Fun(u), Fhun, Fsun, tus_v(u), epe, ept, etau, kapi)
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);
    
    % Initialize computation frequencies
    Fn      = zeros(size(F_v_u));
    Fn(:,1) = F_v_u(:,1);
    Fn(:,2) = init_F_opt( Ti, Fun_u,  bu(:,1) ); % This function only considers tasks not included in bu(:,1)
    global deltF;
    if isempty(deltF) || (deltF==0) || (deltF>=2)
        Fn(:,3) = init_F_opt( Ti, Fhun, 0*bu(:,1) );
        Fn(:,4) = init_F_opt( Ti, Fsun, bu(:,1) );
    else
        Fn(:,3) = init_F_opt( Ti, sum(bu(:,1)==0)*Fhun, bu(:,1) );
        Fn(:,4) = init_F_opt( Ti, sum(bu(:,1)==0)*Fsun, bu(:,1) );
    end
    
    % Fn(:,3) = init_F_opt( Ti, Fhun, bu(:,1) );
    % Fn(:,4) = init_F_opt( Ti, Fsun, bu(:,1) );
    % Fn(:,3) = init_F_opt( Ti, sum(bu(:,1)==0)*Fhun, bu(:,1) );
    % Fn(:,4) = init_F_opt( Ti, sum(bu(:,1)==0)*Fsun, bu(:,1) );

        

    % Fn_v{u} = Fn;

    if sum(Fn<0, 'all')
        % Check if it is a matter of precision.
        Fnt = Fn(Fn<0);
        if max(abs(Fnt)) > 1e-2
           fprintf("Negative computation init! (greedy_step_u)\n")
            pause() 
        else
            Fn(Fn<0) = 0; % It's a precision error, correct
            if Fun_u<0; Fun_u=0; end
            if Fhun<0; Fhun=0; end
            if Fsun<0; Fsun=0; end
        end
    end

    F_vec = [Fun_u, Fhun, Fsun];

    % F_vec = [];

    % Compute constants
    [co, nh, ns] = get_greed_mat(di, ci, ti, bu, Fn, piuloc, puks, Riub, Ruh, Rus, kapi, ept, epe, etau, tus_u );

        % dlmwrite('MatStep_v0.csv', Fn, '-append', 'delimiter', ';');
        % dlmwrite('MatStep_v0.csv', ['x'], '-append', 'delimiter', ';');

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
    % 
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

    

    % Find greedy IoT-UAV-HAPS minimums
    
    % Best IoT-UAV link
    [mvu,  miu]   = min(Uu,[],"all");
    [iiu,  ibu]   = ind2sub(size(Uu ), miu);

    % Best UAV-HAP link
    [mvh,  mih]   = min(Uvh,[],"all");
    [iih,  ibh]   = ind2sub(size(Uvh), mih);

    % Best UAV-LEO link
    [mvs,  mis]   = min(Uvs,[],"all");
    [iis,  ibs]   = ind2sub(size(Uvs), mis);


    

    inds_u = [];
    inds_u.min_vals_u =  [mvu, mvh, mvs];
    inds_u.min_inds_u =  [miu, mih, mis];
    inds_u.inds_i_u   =  [iiu, iih, iis];
    inds_u.inds_b_u   =  [ibu, ibh, ibs];
    

    % min_val_u(u), min_val_h(u), min_val_s(u)
    % mvu, mvh, mvs

    % min_ind_u(u), min_ind_h(u), min_ind_s(u)
    % miu, mih, mis

    % ind_i_u(u), ind_i_h(u), ind_i_s(u)
    % iiu, iih, iis

    % ind_b_u(u), ind_b_h(u), ind_b_s(u)
    % ibu, ibh, ibs

end
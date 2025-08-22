function F_rem_v = opt_solve_F_cent_UF(bu_v, rho_v, Riub_v, Ruh_v, Rus_v, Fu, Fhu, Fsu, tus_v, Ti_c)
    % There is an optimization at each UAV, but only one for the HAPS and
    % one for the LEO
    
    

    U       = size(Ti_c,1);
    F_rem_v = cell(U,1);               
    Th_v    = cell(U,1);
    Ts_v    = cell(U,1);
    ah_v    = cell(U,1);
    as_v    = cell(U,1);
    beth_v  = cell(U,1);
    bets_v  = cell(U,1);

    % %%
    %     sol = zeros(U,3);
    %     for u=1:U
    %         sol(u,1) = sum(bu_v{u}(:,1).*(1 - bu_v{u}(:,2).*(1 - bu_v{u}(:,3))));
    %         sol(u,2) = sum(bu_v{u}(:,2));
    %         sol(u,3) = sum(bu_v{u}(:,3));
    %     end
    %     figure
    %     hold on
    %     plot(sol)
    % 
    % %%

    % Computation at every UAV
    
    for u=1:U
        % Instatiate UAV u
        Ti      = Ti_c{u};
        bu      = bu_v{u};
        rho     = rho_v{u};
        Riub    = Riub_v{u};
        Ruh     = Ruh_v{u};
        Rus     = Rus_v{u};

        F_rem_v{u}  = zeros(size(bu,1),4);              % Instantiate resources matrix

        % Compute Resource allocation for tasks computed at u
        betu    = bu(:,1).*(1-bu(:,2)).*(1-bu(:,3));        % Indicator of computing at UAV
        bu_r    = bu(bu(:,1)>0.99, :);                      % Only nodes offloaded to UAV
        betu_r  = bu_r(:,1).*(1-bu_r(:,2)).*(1-bu_r(:,3));  % Nodes computed at UAV (only offloaded)

        Tu      = Ti(:,betu>=0.99);                         % Tasks corresponding to u (only)
        du      = Tu(1,:);                                  % Payloads corresponding to u
        Riu     = Riub(rho == 1);                           % Rate of offloaded to u (indicator)
        Riuu    = Riu(betu_r>=0.99);                        % Rate of offloaded to u (only) (from offloaded)

        au      = du'./Riuu;                                % Transmit delay of tasks offloaded u

        Fu_val                  = uhs_getFopt_UF(Tu, Fu, au);  % UAV computing resource allocation at u
        F_rem_v{u}(betu==1,2)   = Fu_val;                   % Store Resource allocation at u

        % Store tasks computed at HAPS and LEO for central processing
        beth    = bu(:,2);
        bets    = bu(:,3);
        beth_r  = bu_r(:,2);
        bets_r  = bu_r(:,3);
        Th      = Ti(:,beth>=0.99);
        Ts      = Ti(:,bets>=0.99);
        dh      = Th(1,:);
        ds      = Ts(1,:);
        Riuh    = Riu(beth_r>=0.99);
        Rius    = Riu(bets_r>=0.99);
        ah      = dh'./Riuh + sum(dh)/Ruh;
        as      = ds'./Rius + sum(ds)/Rus + 2*tus_v(u);

            % Store for central processing
        Th_v{u} = Th;
        Ts_v{u} = Ts;
        ah_v{u} = ah;
        as_v{u} = as;
        beth_v{u} = beth;
        bets_v{u} = bets;

    end

    % Compute resource allocation for HAPS and LEO
    Th_a    = cell2mat(Th_v');
    Ts_a    = cell2mat(Ts_v');
    ah_a    = cell2mat(ah_v);
    as_a    = cell2mat(as_v);

    Fh_val  = uhs_getFopt_UF(Th_a, Fhu, ah_a);
    Fs_val  = uhs_getFopt_UF(Ts_a, Fsu, as_a);
    
    % Assign to the respective UAVs
    for u=1:U
        nh                          = sum(beth_v{u});
        F_rem_v{u}(beth_v{u}==1,3)  = Fh_val(1:nh);
        Fh_val                      = Fh_val(nh+1:end);

        ns                          = sum(bets_v{u});
        F_rem_v{u}(bets_v{u}==1,4)  = Fs_val(1:ns);
        Fs_val                      = Fs_val(ns+1:end);
    end





   
    % % Get computation frequencies
    % Fu_val  = uhs_getFopt(Tu, Fu, au);       % UAV
    % Fh_val  = uhs_getFopt(Th, Fhu, ah);      % HAP
    % Fs_val  = uhs_getFopt(Ts, Fsu, as);      % LEO
    % 
    % % Aggregate
    % F_rem_v               = zeros(size(bu,1),4);
    % F_rem_v(betu==1,2)    = Fu_val;
    % F_rem_v(beth==1,3)    = Fh_val;
    % F_rem_v(bets==1,4)    = Fs_val;

end
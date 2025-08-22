function F_rem = opt_solve_F(bu, rho, Riub, Ruh, Rus, Fu, Fhu, Fsu, tus, Ti)
    
    % Get indeces for tasks offloaded to each node
    betu    = bu(:,1).*(1-bu(:,2)).*(1-bu(:,3));
    beth    = bu(:,2);
    bets    = bu(:,3);

    bu_r    = bu(bu(:,1)>0.99, :);
    betu_r  = bu_r(:,1).*(1-bu_r(:,2)).*(1-bu_r(:,3));
    beth_r  = bu_r(:,2);
    bets_r  = bu_r(:,3);
    
    % Get tasks corresponding to each node
    Tu = Ti(:,betu>=0.99);
    Th = Ti(:,beth>=0.99);
    Ts = Ti(:,bets>=0.99);
    
    du = Tu(1,:);
    dh = Th(1,:);
    ds = Ts(1,:);
    
    % Get constants
    Riu     = Riub(rho == 1);
    Riuu    = Riu(betu_r>=0.99);
    Riuh    = Riu(beth_r>=0.99);
    Rius    = Riu(bets_r>=0.99);
    au      = du'./Riuu;
    ah      = dh'./Riuh + sum(dh)/Ruh;
    as      = ds'./Rius + sum(ds)/Rus + 2*tus;

    % Get computation frequencies
    Fu_val  = uhs_getFopt(Tu, Fu, au);       % UAV
    Fh_val  = uhs_getFopt(Th, Fhu, ah);      % HAP
    Fs_val  = uhs_getFopt(Ts, Fsu, as);      % LEO

    % Aggregate
    F_rem               = zeros(size(bu,1),4);
    F_rem(betu==1,2)    = Fu_val;
    F_rem(beth==1,3)    = Fh_val;
    F_rem(bets==1,4)    = Fs_val;

end
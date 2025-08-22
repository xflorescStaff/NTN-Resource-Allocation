function F_min = uhs_getFmin(bu, Riub, Ruh, Rus, B, tus, Ti)

    % Get indeces for tasks offloaded to each node
    betu    = bu(:,1);
    beth    = bu(:,2);
    bets    = bu(:,3);

    % Get tasks corresponding to each node
    Tu = Ti(:,betu>=0.99);
    Th = Ti(:,beth>=0.99);
    Ts = Ti(:,bets>=0.99);

    du = Tu(1,:);
    dh = Th(1,:);
    ds = Ts(1,:);

    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    % Get constants
    au      = di'./Riub;
    ah      = di'./Riub + sum(dh)/Ruh;
    as      = di'./Riub + sum(ds)/Rus + 2*tus;
    
    % Compute minimum frequencies
    F_min       = zeros(size(bu,1), B,3);

    F_min(:,:,1)  = di'.*ci'./(ti' - au);
    F_min(:,:,2)  = di'.*ci'./(ti' - ah);
    F_min(:,:,3)  = di'.*ci'./(ti' - as);

    % If the value is negative, the allocation is unfeasible

end
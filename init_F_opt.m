function Fxt = init_F_opt( Tx, Fx, betx )
    
    di = Tx(1,:);
    ci = Tx(2,:);
    ti = Tx(3,:);
    
    ti(ti==0) = inf;                  % To avoid division by zero

    di(betx==1) = 0;                % By what initVars passes, this does nothing, the initialization of F is done without considering offloading decisions

    if(sum(di) == 0)
        Fxt = sum(di);           % All zeros
        return;
    end

    Fxt = sqrt(di'.*ci'./ti')*Fx/sum(sqrt(di.*ci./ti));
    
end
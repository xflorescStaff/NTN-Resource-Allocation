function pi = uhs_getpopt(Gx, Pnx, Bx, Tx, ept, epe, lamd)
    
    if isempty(Tx)
        pi = 0;
        return;
    end

    dx = Tx(1,:);    
    tx = Tx(3,:);
    
    a = ept*sum(1./tx)*sum(dx);
    b = epe*sum(dx);
    c = Bx;
    d = Gx/Pnx;
    e = lamd;

    pi = 1;
    


    for it=1:50
        f0 = -d*( (a + b*pi) / (1 + d*pi) )*log(2) + log(1 + d*pi)*( b*log(2) + c*e*log(1 + d*pi) );    % First derivative at pi
        f1 = ((d) / (1 + d*pi ))*( d*((a+b*pi)/(1+d*pi))*log(2) + 2*c*e*log(1+d*pi) );                  % Second derivative at ps
        
        % f0/f1

        pst = pi - f0/f1;   % Newton's method
        
        err = abs( ( pi - pst )/ pi );

        pi = max(pst,0);
        
        if err < 1e-10
            break;
        end
    end
    % fprintf('OOO NM its: %d\n', it);
    
    % pause()

end
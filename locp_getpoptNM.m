function pin = locp_getpoptNM(Hiu, Pnu, Bu, Ti, ept, epe)
    
    di = Ti(1,:);    
    ti = Ti(3,:);

    Gx = squeeze( sum(abs(Hiu).^2,1) );
    
    a = ept*(di'./ti');
    b = epe*di';
    c = Bu;
    d = Gx/Pnu;
    e = 0;

    pin = ones(size(Gx));
    
    for it=1:50
        f0 = -d.*( (a + b.*pin) ./ (1 + d.*pin) )*log(2) + log(1 + d.*pin).*( b*log(2) + c.*e.*log(1 + d.*pin) );    % First derivative at pi
        f1 = ( d./ (1 + d.*pin )).*( d.*((a+b.*pin)./(1+d.*pin))*log(2) + 2*c.*e.*log(1+d.*pin) );                  % Second derivative at ps
        
        pst = pin - f0./f1;   % Newton's method
        
        err = max(abs( ( pin - pst )./ pin ), [], 'all');

        pin = max(pst,0);

        if err < 1e-10
            break;
        end
    end
    

end
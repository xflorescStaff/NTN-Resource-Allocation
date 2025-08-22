function ps = uh_getpopt(Gh, Pnh, Th, ept, epe)
    
    dh = Th(1,:);    
    th = Th(3,:);
    
    
%     a2 = (ept./epe)*sum(1./th') - cnr;
%     
%     a3 = (ept./epe)*sum(1./th')*cnr - 1;

%     ps = 100;
    

    a = epe*sum(dh);
    b = ept*sum(dh)*sum(1./th);
    d = Gh/Pnh;
    
    ps = 100;
    
    
    
    for it=1:50
        
        f0 = log(1 + d*ps) - ( (b*d/a - 1) / (1 + ps*d) ) - 1;  % First derivative at ps
        f1 = (d/(1+d*ps))*( (d*ps + b*d/a) / (1+d*ps) );        % Second derivative at ps
        
        pst = ps - f0/f1;   % Newton's method
        
        err = abs( ( ps(:) - pst(:) )./( ps(:) ) );
        ps = max(pst,0);

        if max(err) < 1e-10
            break;
        end
    end
    

end
function ps = locp_getpopt(cnr, Ti, ept, epe)
    
    ti = Ti(3,:);

    ps = ones(size(cnr));
    
    a2 = ept./(epe*ti') - cnr;


    for it=1:50
        
        pst = ( a2./( log( 1 + ps./cnr ) - 1 ) ) - cnr;
        
        err = abs( ( ps(:) - pst(:) )./( ps(:) ) );

        ps = pst;

        if max(err) < 1e-10
            break;
        end
    end
    

end
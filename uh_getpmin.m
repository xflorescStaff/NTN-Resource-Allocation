function pmin = uh_getpmin(Riuh, Fh, Gh, Th, Pnh, Bh)

    dh = Th(1,:);
    ch = Th(2,:);
    th = Th(3,:);
    
    pmins = (Pnh./Gh)*( 2.^(1./( (Bh/sum(dh))*( (th') - ( dh'./Riuh ) - (dh'.*ch'./Fh(:,3)) ) )) - 1 );
    
    pmin = max(pmins);

end
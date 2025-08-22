function pmin = us_getpmin(Rius, Fs, Gs, Ts, Pns, Bs, tus)

    ds = Ts(1,:);
    cs = Ts(2,:);
    ts = Ts(3,:);
    
    pmins = (Pns./Gs)*( 2.^(1./( (Bs/sum(ds))*( (ts') - ( ds'./Rius ) - (ds'.*cs'./Fs(:,4)) - 2*tus ) )) - 1 );
    
    pmin = max(pmins);

end
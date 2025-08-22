function g = getAntPat_Cos(n, r_loc, r_rem)
    
    dij = sqrt( sum( ( r_loc    - r_rem   ).^2 ) ) ;
    zij =  abs( r_loc(3) - r_rem(3,:));
    s   = acos(zij./dij);
    
    g = cos(s).^(n);
end
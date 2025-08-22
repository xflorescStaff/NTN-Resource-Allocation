function g = getAntPat_Horn(D, lam, r_loc, r_rem)
    
    dij = sqrt( sum( ( r_loc    - r_rem   ).^2 ) ) ;
    zij =  abs( r_loc(3) - r_rem(3,:));
    s   = acos(zij./dij);


    p = 2;
    T = 9/10;
    u = pi*(D/lam).*(sin(s));
    
    f0 = (p+1)*(1-T)/( (p+1)*(1-T) + T );
    f1 = 2*besselj(1,u)./u;
    f2 = (2^(p+1))*factorial(p)*( T/(1-T) )*( besselj(p+1,u)./(u.^(p+1)) );

    g = f0.*( f1 + f2 );

    g(isnan(g)) = 1;
    
end
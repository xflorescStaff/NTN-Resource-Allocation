function [Floc, al_c] = solve_local_v2(Tx, epe, ept, kapi, Fi)

    di = Tx(1,:);
    ci = Tx(2,:);
    ti = Tx(3,:);

    nbi = epe*kapi*di.*ci;
    nei = ept*di.*ci./ti;

    fa = di.*ci./ti;
    fb = (ept./( 2*epe*kapi*ti )).^(1/3);
    fc = ones(size(nei))*Fi;

    % fa = nei/ept;
    % fb = (nei.^(1/3))./((2*nbi).^(1/3));
    % fc = ones(size(nei))*Fi;
    
    ya = nbi.*(fa.^2) + nei./fa;                % Value of lower bound frequency
    yb = nbi.*(fb.^2) + nei./fb;                % Value of OF optimal frequency (not used)
    yc = nbi.*(fc.^2) + nei./fc;                % Value of upper bound frequency
    
    Floc = zeros(size(nei));
    al_c = zeros(size(nei));
    
    Floc( yc <= ya ) = fc( yc <= ya );                              % Better upper bound
    Floc( ya <= yc ) = fa( ya <= yc );                              % Better lower bound
    Floc( (fa <= fb)&(fb <= fc) ) = fb( (fa <= fb)&(fb <= fc) );    % Feasible OF optimal
    Floc( fc < fa ) = Fi;                                           % Infeasible cases (lower bound higher than upper bound)

    al_c( fc < fa ) = 1;                                           % Flag for alpha=1 for infeasible cases
    
    yf = nbi.*(Floc.^2) + nei./Floc;
    
end
function [Floc, al_c] = solve_local(nei, nbi, ept, Fi)

    fa = nei/ept;
    fb = (nei.^(1/3))./((2*nbi).^(1/3));
    fc = ones(size(nei))*Fi;
    
    ya = nbi.*(fa.^2) + nei./fa;                % Value of lower bound frequency
    yb = nbi.*(fb.^2) + nei./fb;                % Value of OF optimal frequency (not used)
    yc = nbi.*(fc.^2) + nei./fc;                % Value of upper bound frequency
    
    Floc = zeros(size(nei));
    al_c = zeros(size(nei));
    
    Floc( yc <= ya ) = fc( yc <= ya );                              % Better upper bound
    Floc( ya <= yc ) = fa( ya <= yc );                              % Better lower bound
    Floc( (fa <= fb)&(fb <= fc) ) = fb( (fa <= fb)&(fb <= fc) );    % Feasible OF optimal
    Floc( fc-fa <0 ) = Fi;                                          % Infeasible cases (lower bound higher than upper bound)

    al_c( fc-fa <0 ) = 1;                                           % Flag for alpha=1 for infeasible cases
    
    yf = nbi.*(Floc.^2) + nei./Floc;
    
end
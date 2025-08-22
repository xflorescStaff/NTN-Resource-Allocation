function phs = uh_solve_p(bet, rho, F, Huh, Riub, Ti, ept, epe, Pnh, Pu, Bh)
    
    Th = Ti(:,bet>=0.99);
    Fh = F(bet>=0.99, :);
    Riuh = Riub(rho.*bet >= 0.99);
    Gh = max(svd(Huh))^2;
    
    %     Ruh  = Bh*log2( 1 + ( puks(1).*(max(svd(Huh))^2)/Pnh ) );
    
    dh = Th(1,:);    
    ch = Th(2,:);
    th = Th(3,:);

    % Minimum power
    pmin = uh_getpmin(Riuh, Fh, Gh, Th, Pnh, Bh);
    
    % Maximum power
    pmax = Pu;
    
    % Optimal (Objective Function) power
    ps = uh_getpopt(Gh, Pnh, Th, ept, epe);
    
    % Get Objective Function values
    Ruh_min  = Bh*log2( 1 + ( pmin.*(max(svd(Huh))^2)/Pnh ) );
    Ruh_max  = Bh*log2( 1 + ( pmax.*(max(svd(Huh))^2)/Pnh ) );
    Ruh_ps   = Bh*log2( 1 + (   ps.*(max(svd(Huh))^2)/Pnh ) );

    
    a = epe*sum(dh);
    b = ept*sum(dh)*sum(1./th);

    ymin = b.*(1./Ruh_min) + a.*(pmin./Ruh_min);
    ymax = b.*(1./Ruh_max) + a.*(pmax./Ruh_max);
    yps  = b.*(1./Ruh_ps)  + a.*(  ps./Ruh_ps);
    
    phs = 0;
    
    phs( ymax < ymin ) = pmax( ymax < ymin );        % Better upper bound
    phs( ymin < ymax ) = pmin( ymin < ymax );        % Better lower bound
    phs( (pmin<=ps)&(ps<=pmax) ) = ps((pmin<=ps)&(ps<=pmax)); % Feasible OF optimal
    phs( (pmax - pmin < 0) ) = Pu;       % Infeasible cases (lower bound higher than upper bound)

    % plot(yps' - ymax')
    % plot(yps' - ymin')
    
    % figure
    % hold on
    % plot(pmin')
    % plot(pmax')
    % plot(ps')

    % %%
    % 
    % prange = 0:Pi/100:Pi;
    % yrange = zeros(I,B,size(prange,2));
    % ip = 1;
    % for dp = prange
    %     pk = dp*ones(I,B);
    %     % [V, G] = get_rxBF(pk, Hiu, Pnu);
    %     [gam_k, ~, ~, ~] = getSINR(G, V, pk, Pnu);
    %     Riub_k  = Bu*log2( 1 + gam_k );
    %     y_k  = (ept*di'./ti').*(1./Riub_k) + epe*di'.*(pk./Riub_k);
    % 
    %     yrange(:,:,ip) = y_k;
    % 
    %     plot(y_k)
    %     ylim([0, 1e-5])
    %     pause(0.1)
    % 
    %     ip = ip + 1;
    % end
    % figure
    % for ii = 1:I
    %     for bi=1:B
    %         valrange = squeeze(yrange(ii,bi,:));
    %         [v1 v2] = min(valrange);
    % 
    %         plot(prange, valrange)
    %         hold on
    %         xline(ps(ii,bi))
    %         plot(prange(v2), v1, 'xr')
    %         hold off
    %         pause(0.1)
    %     end
    % end
    % 
    % 
    % %%

end
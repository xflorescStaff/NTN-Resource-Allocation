function piuloc = locp_solve_local_p(F, G, Hiu, Ti, ept, epe, Pnu, Pi, Bu)
    
    di = Ti(1,:);
    ti = Ti(3,:);

    % Minimum power
    [pmin, cnr] = locp_getpmin(F, G, Ti, Pnu, Bu);
    
    % Maximum power
    pmax = Pi*ones(size(pmin));
    
    % Optimal (Objective Function) power
    % ps = locp_getpopt(cnr, Ti, ept, epe);
    ps = locp_getpoptNM(Hiu, Pnu, Bu, Ti, ept, epe);
    
    % Get Objective Function values
    
    [V, G] = get_rxBF_MRC(pmin, Hiu, Pnu);
    [gam_min, ~, ~, ~] = getSINR(G, V, pmin, Pnu);

    [V, G] = get_rxBF_MRC(pmax, Hiu, Pnu);
    [gam_max, ~, ~, ~] = getSINR(G, V, pmax, Pnu);

    [V, G] = get_rxBF_MRC(ps, Hiu, Pnu);
    [gam_ps, ~, ~, ~] = getSINR(G, V, ps, Pnu);

    Riub_min = Bu*log2( 1 + gam_min );
    Riub_max = Bu*log2( 1 + gam_max );
    Riub_ps  = Bu*log2( 1 + gam_ps  );


    ymin = (ept*di'./ti').*(1./Riub_min) + epe*di'.*(pmin./Riub_min);
    ymax = (ept*di'./ti').*(1./Riub_max) + epe*di'.*(pmax./Riub_max);
    yps  = (ept*di'./ti').*(1./Riub_ps) + epe*di'.*(ps./Riub_ps);
    
    piuloc = zeros(size(pmin));
    
    piuloc( ymax < ymin ) = pmax( ymax < ymin );        % Better upper bound
    piuloc( ymin < ymax ) = pmin( ymin < ymax );        % Better lower bound
    piuloc( (pmin<=ps)&(ps<=pmax) ) = ps((pmin<=ps)&(ps<=pmax)); % Feasible OF optimal
    piuloc( (pmax - pmin < 0) ) = Pi;       % Infeasible cases (lower bound higher than upper bound)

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
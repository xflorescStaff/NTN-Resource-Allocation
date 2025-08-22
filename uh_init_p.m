function puks = uh_init_p(Riub, F, Huh, Pu, Pnh, Bh, Ti)

    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    Riub_min = min(Riub,[],2);
    
    % term1 = (1/sum(di))*( ti' -  (di'./Riub_min) - (di'.*ci'./F(:,3)) );
    % term2 = (1/Bh)*(1./term1);
    % term3 = (Pnh/(max(svd(Huh))^2))*( 2.^( term2 ) - 1 );
    % 
    % puks = min( max(term3), Pu );


    term1 = (1./di').*( ti' -  (di'./Riub_min) - (di'.*ci'./F(:,3)) );
    term2 = (1/Bh)*(1./term1);
    term3 = (Pnh/(max(svd(Huh))^2))*( 2.^( term2 ) - 1 );
    
    puks = min( min(term3), Pu );

    puks = max(puks, 0);

end
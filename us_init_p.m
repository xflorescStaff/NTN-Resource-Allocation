function puss = us_init_p(Riub, F, Hus, Pu, Pns, Bs, Ti, tus)

    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    Riub_min = min(Riub,[],2);
    
    % term1 = (1/sum(di))*( ti' -  (di'./Riub_min) - (di'.*ci'./F(:,4)) - 2*tus );     
    % term2 = (1/Bs)*(1./term1);
    % term3 = (Pns/(max(svd(Hus))^2))*( 2.^( term2 ) - 1 );
    % 
    % puss = min( max(term3), Pu );
    % 
    % puss = max(puss, 0);



    term1 = (1./di').*( ti' -  (di'./Riub_min) - (di'.*ci'./F(:,4)) - 2*tus );
    term2 = (1/Bs)*(1./term1);
    term3 = (Pns/(max(svd(Hus))^2))*( 2.^( term2 ) - 1 );
    
    puss = min( max(term3), Pu );

    puss = max(puss, 0);

end
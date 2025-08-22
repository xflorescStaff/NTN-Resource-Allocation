function [pmin, cnr] = locp_getpmin_UF(F, G, Ti, Pnu, Bu)

    B = size(G,3);
    I = size(G,1);

    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    % sqrt(sum(abs(V).^2,1))
    pmin = zeros(I,B);
    cnr = zeros(I,B);
    
    a1 = 2.^(1./( Bu*( (ti'./di') - (ci'./F(:,2)) ) )) - 1;

    % If a1 is negative, then the remote computation itself goes beyond the
    % maximum delay. Thus
    a1(a1<0) = inf;
    
    for bi=1:B
        cnr(:,bi) = Pnu./diag(G(:,:,bi));
        pmin(:,bi) = cnr(:,bi).*a1;
    end
    

end
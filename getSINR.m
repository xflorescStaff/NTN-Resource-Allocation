function [gam, sig_s, tot_s, int_s] = getSINR(G, V, piu, Pnu)

    B = size(G,3);
    I = size(G,1);
    gam = zeros(I,B);
    sig_s = zeros(I,B);
    tot_s = zeros(I,B);
    int_s = zeros(I,B);
    
    piu(piu==inf) = 0;                          % I'm assuming no interference

    for bi=1:B
        Sig = diag(G(:,:,bi)).*piu(:,bi);
        
        Tot = G(:,:,bi)*piu(:,bi);
        Int = Tot - Sig;
        
        NormV = sum(abs(V(:,:,bi)).^2,1)';
        
        gam(:,bi) = Sig./(Int + NormV*Pnu);
        gam(NormV==0,bi) = 0;

        gam(piu(:,bi)==inf) = inf;

        sig_s(:,bi) = Sig;
        tot_s(:,bi) = Tot;
        int_s(:,bi) = Int;
    end
    
    % fprintf('')

end
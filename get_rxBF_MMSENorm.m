function [V, G] = get_rxBF_MMSENorm(piu, Hiu, Pnu)
    
    Mup = size(Hiu,1);
    I   = size(Hiu,2);
    B   = size(Hiu,3);
    V   = zeros(size(Hiu));
    G   = zeros(I,I,B);
    
    for bi = 1:B
        M = (Hiu(:,:,bi)*diag(piu(:,bi))*Hiu(:,:,bi)') + (Pnu*eye(Mup));
        V(:,:,bi) = pinv(M)*Hiu(:,:,bi)*diag(piu(:,bi));
        V(:,:,bi) = V(:,:,bi)./sqrt(sum(abs(V(:,:,bi)).^2,1));  % Normalization
        Gb = V(:,:,bi)'*Hiu(:,:,bi);
        G(:,:,bi) = abs(Gb).^2;
         
    end

end
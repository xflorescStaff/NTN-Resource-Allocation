function [V, G] = get_rxBF_MRC(piu, Hiu, Pnu)
    
    V = Hiu./sqrt(sum(abs(Hiu).^2,1)) ;
    
    I   = size(Hiu,2);
    B   = size(Hiu,3);
    G   = zeros(I,I,B);
    
    for bi = 1:B
        Gb = V(:,:,bi)'*Hiu(:,:,bi);
        G(:,:,bi) = abs(Gb).^2;         
    end
    % Orthogonal channels
    G = G.*eye(I);
end
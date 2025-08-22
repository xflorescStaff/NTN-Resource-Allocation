function [Vz, Gz] = get_rxBFZF(piu, Hiu, Pnu)
    
    Mup = size(Hiu,1);
    I   = size(Hiu,2);
    B   = size(Hiu,3);
    Vz   = zeros(size(Hiu));
    Gz   = zeros(I,I,B);
    
    for bi = 1:B
        M = (Hiu(:,:,bi)'*Hiu(:,:,bi)) ;
        Vz(:,:,bi) = Hiu(:,:,bi)*inv(M);
        Gb = Vz(:,:,bi)'*Hiu(:,:,bi);
        Gz(:,:,bi) = abs(Gb).^2;
         
    end

end
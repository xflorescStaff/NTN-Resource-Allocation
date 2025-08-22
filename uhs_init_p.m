function puks = uhs_init_p(Ti, Pu, Huh, Pnh, Bh, Hus, Pns, Bs, tus, mode)
    puks = zeros(2,1);
    gams = (max(svd(Hus))^2)/Pns;
    gamh = (max(svd(Huh))^2)/Pnh;
    di = Ti(1,:);
    if mode == 1            % Equaling rate (approximate)
        gam1 = (gamh*Bh)/(gams*Bs);
        gam2 = (gams*Bs)/(gamh*Bh);
        
        ph1 = Pu/(gam1+1);
        ps1 = Pu - ph1;
        
        ps2 = Pu/(gam2+1);
        ph2 = Pu - ps2;
        
        Ruh1 = Bh*log2( 1 + gamh*ph1);
        Rus1 = Bs*log2( 1 + gams*ps1);
        
        Ruh2 = Bh*log2( 1 + gamh*ph2);
        Rus2 = Bs*log2( 1 + gams*ps2);
        
        if abs(Ruh1 - Rus1) < abs(Ruh2 - Rus2)
            puks(1) = ph1;
            puks(2) = ps1;
        else
            puks(1) = ph2;
            puks(2) = ps2;
        end
    elseif mode ==2         % Equaling virtual rate (numerical)
        b = sum(di)/(2*tus);
        
        pmin = 0;
        pmax = Pu;
        
        for n=1:20
            p = (pmin+pmax)/2;
            Ruh = Bh*log2( 1 + gamh*p );
            Rus = Bs*log2( 1 + gams*(Pu - p) );
        
            f1 = 1/Ruh;
            % f1 = 1/(10*Ruh);
            f2 = 1/Rus + 1/b;
            if f1 < f2
                pmax = p;
            else
                pmin = p;
            end
        
        end
        
        puks(1) = p;
        puks(2) = Pu - p;

            % puks(1) = (Bh*gamh/(Bh*gamh + Bs*gams))*Pu;
            % puks(2) = (Bs*gams/(Bh*gamh + Bs*gams))*Pu;

            puks(1) = 0.7*Pu;
            puks(2) = 0.3*Pu;
    else
        warning('Not valid UAV power init!');
        puks = 0;
    end

    

    
end

function y456 = f456(puk, Pu)
    
    y4 = puk(1) + puk(2) - Pu;

    y5 = -puk(1);

    y6 = -puk(2);

    y456 = cat(1, y4, y5, y6);

end
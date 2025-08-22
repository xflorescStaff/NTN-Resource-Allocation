function yf = funf(piu, puk, bu, Riub, Ruh, Rus, chi_p, chi_R, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R)

    yf =    chi_p'*( sum(piu,2) ) - chi_R'*( sum(Riub,2) ) + ...
            uph_b'*bu(:,1) + puk(1)*sum(uph_p) - Ruh*sum(uph_R) + ...
            ups_b'*bu(:,2) + puk(2)*sum(ups_p) - Rus*sum(ups_R) ;

end
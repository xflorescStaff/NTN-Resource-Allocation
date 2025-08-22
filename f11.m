function y11 = f11(piu, bu, e_p)
    
    y11 = bu(:,1) - ( sum(piu,2)./(sum(piu,2) + e_p) );
     
end
function y12 = f12(piu, bu, e_p)
    
    y12 = bu(:,2) - ( sum(piu,2)./(sum(piu,2) + e_p) );
     
end
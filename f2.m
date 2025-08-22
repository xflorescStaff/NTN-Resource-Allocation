function y2 = f2(piu, e_p)
    
    y2 = ( sum( piu./(piu + e_p),1 ) - 1 )';

end
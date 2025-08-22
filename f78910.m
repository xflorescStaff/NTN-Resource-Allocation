function y78910 = f78910(bu)
    
    y7 = -bu(:,1);

    y8 = bu(:,1) - 1;

    y9 = -bu(:,2);

    y10 = bu(:,2) - 1; 
    
    y78910 = cat(1, y7, y8, y9, y10);

end
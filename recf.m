function y = recf(x)
    if x<5
        z = recf(x+1);
    else
        z = 1;
    end
    y = x+z;
end
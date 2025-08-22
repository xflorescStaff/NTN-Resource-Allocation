function Fxt = init_F( Ti, Fx )
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    Fxt = (di'.*ci'./ti')*Fx/sum(di.*ci./ti);
    
end
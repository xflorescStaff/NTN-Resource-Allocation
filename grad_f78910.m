function [grad_f78910v, H_f78910] = grad_f78910(sys_params)
    
    I = sys_params.I;
    B = sys_params.B;

    M1 = eye(I);
    grad_f7 = [zeros(I*B + 2,I) ;-M1; zeros(I,I)];
    H_f7 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I,I);
    
    grad_f8 = [zeros(I*B + 2,I) ;M1; zeros(I,I)];
    H_f8 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I,I);
    
    grad_f9 = [zeros(I*B + 2,I); zeros(I,I) ;-M1];
    H_f9 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I,I);
    
    grad_f10 = [zeros(I*B + 2,I); zeros(I,I) ;M1];
    H_f10 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I,I);
    
    
    
    grad_f78910v   = cat(2,grad_f7, grad_f8, grad_f9, grad_f10);
    H_f78910      = cat(3,H_f7, H_f8, H_f9, H_f10);
end
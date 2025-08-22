function [grad_f456v, H_f456] = grad_f456(sys_params)
    
    I = sys_params.I;
    B = sys_params.B;

    grad_f4 = [zeros(I*B,1);1;1; zeros(2*I,1)];
    H_f4 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I);
    
    grad_f5 = [zeros(I*B,1);-1;0; zeros(2*I,1)];
    H_f5 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I);
    
    grad_f6 = [zeros(I*B,1);0;-1; zeros(2*I,1)];
    H_f6 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I);
    
    
    grad_f456v   = cat(2,grad_f4, grad_f5,grad_f6);
    H_f456      = cat(3,H_f4, H_f5, H_f6);
end
function [grad_f1v, H_f1] = grad_f1(sys_params)
    
    I = sys_params.I;
    B = sys_params.B;
    
    M1 = eye(I);
    v1 = ones(B,1);
    grad_f1v = [kron(M1,v1); zeros(2 + 2*I,I)];
    H_f1 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I,I);
end
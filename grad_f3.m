function [grad_f3v, H_f3] = grad_f3( sys_params)
    
    I = sys_params.I;
    B = sys_params.B;

    M1 = -eye(I*B);
    grad_f3v = [M1; zeros(2 + 2*I,I*B)];
    H_f3 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I,I*B);
    
end
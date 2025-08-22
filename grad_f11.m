function [grad_f11v, H_f11] = grad_f11(piu, sys_params, e_p)
    
    I = sys_params.I;
    B = sys_params.B;
    
    v0 = -1./( sum(piu,2) + e_p);
    
%     v0 = (1:1:size(piu,1))';
    
    vi = v0'.*kron(eye(I),ones(size(piu,2),1));
    
    M1 = eye(I);
    grad_f11v = [vi;zeros(2,I);M1; zeros(I,I)];
    H_f11 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I,I);
    
end
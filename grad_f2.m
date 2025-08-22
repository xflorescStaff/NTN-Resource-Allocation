function [grad_f2v, H_f2] = grad_f2(piu, sys_params, e_p)
    
    I = sys_params.I;
    B = sys_params.B;
    
    v1 = 1./( piu + e_p);
    
%     v2 = [1 2 3; 4 5 6];
%     kron(v2, ones(size(v2,2),1)).*kron(ones(size(v2,1),1),eye(size(v2,2)));
    
    v2 = kron(v1, ones(size(v1,2),1)).*kron(ones(size(v1,1),1),eye(size(v1,2)));
    grad_f2v = [v2; zeros(2 + 2*I,B)];
    H_f2 = zeros(I*B + 2 + 2*I,I*B + 2 + 2*I,B);
    
end
function [pi, pu, bu, rho, F] = init_new_vars(sys_params, sys_res, pi_sc)
    % Feasible Initial Point generation

    pi = ones(sys_params.I,sys_params.B);
    pu = ones(1,2);
    bu = ones(sys_params.I, 3);         % alpha, beta_h, beta_s
    rho = ones(sys_params.I,sys_params.B);  % rho variables.

    fi = ones(sys_params.I,1);
    fu = ones(sys_params.I,1);
    fh = ones(sys_params.I,1);
    fs = ones(sys_params.I,1);

    
    % For the moment, we don't care about the FIP, we just initialize in a 'dumb' way

    pi = pi*sys_res.Pi*pi_sc/(sys_params.B*2);
    pu = pu*sys_res.Pu/4;
    % bu = bu*0.9;
    fi = fi*sys_res.Fi/2;
    fu = fu*sys_res.Fu/(sys_params.I*2);
    fh = fh*sys_res.Fhu/(sys_params.I*2);
    fs = fs*sys_res.Fsu/(sys_params.I*2);



    F = [fi, fu, fh, fs];

end
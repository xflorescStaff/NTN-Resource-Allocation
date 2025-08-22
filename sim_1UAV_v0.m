%%
clc, clear, close all

%% Initialization
all_params                  = init_problem();
structUnrol(all_params);

[F, bu, rho, piuloc, Riub]  = initVars(sys_params, sys_res, Ti, epe, ept, kapi, etau, ru, rs, Hiu);

%% Solution - Dual LP
[bu, rho, puks, F, Phi_vi] = solve_BCD_v0(sys_params, sys_res, F, piuloc, Riub, Ti, epe, ept, kapi, etau, Huh, Hus, tus);
Phi_vi
%% Solution - QCQP
% % The QCQP is not really working it seems. It always goes to all 0s, so all
% % local computation.
% [bu, rho] = qcqp_solve_desc(sys_res, sys_params, piuloc, F, Riub, Huh, Hus, ept, epe, etau, kapi, tus, Ti);
% 
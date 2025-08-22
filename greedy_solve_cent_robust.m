function [bu_min_v, rho_min_v, F_min_v, Phi_eac_vec_, ti_eac_vec_, ei_eac_vec_] = greedy_solve_cent_robust(piuloc_v, puks_v, Riub_v, Ruh_v, ...
                                                     Rus_v, B, F_v, Fu, Fhu, Fsu, I_v, ept, epe, etau, kapi, tus_v, Ti_c, all_params, alc_all)
    global debug_


    % Parameters
    Phi_min     = 1e12;
    U           = size(piuloc_v,1);
    
    
    % Initializations
    beth_v          = cell(U,1);
    bets_v          = cell(U,1);
    rho_v           = cell(U,1);
    Vv_v            = cell(U,1);
    vh_v            = cell(U,1);
    vs_v            = cell(U,1);
    bu_v            = cell(U,1);
    bu_min_v        = cell(U,1);
    rho_min_v       = cell(U,1);
    F_min_v           = cell(U,1);
    for u=1:U
        beth_v{u}          = zeros(I_v(u),1);
        bets_v{u}          = zeros(I_v(u),1);
        rho_v{u}           = zeros(I_v(u),B);
        Vv_v{u}            = ones(I_v(u),B);
        vh_v{u}            = ones(I_v(u),1);
        vs_v{u}            = ones(I_v(u),1);
        bu_v{u}            = zeros(I_v(u),3);
        bu_min_v{u}        = bu_v{u};
        rho_min_v{u}       = rho_v{u};
        F_min_v{u}           = zeros(size(F_v{u}));
        F_min_v{u}(:,1)      = F_v{u}(:,1);
    end

    Fun  = Fu*ones(U,1);                                                        %******************************************
    Fhun = Fhu;
    Fsun = Fsu;
    Ii = 0;

    Phi_all_vec     = [];       % Store totals for objective function
    Phi_eac_vec     = [];       % Store objective function of each UAV
    [Phi_v, Phi_all] =  uhsf_v(piuloc_v, puks_v, rho_v, bu_v, F_v, Riub_v, Ruh_v, Rus_v, epe, ept, kapi, etau, Ti_c, tus_v, all_params );
    Phi_all_vec = [Phi_all_vec, Phi_all];
    Phi_eac_vec = [Phi_eac_vec, Phi_v];


    ti_eac_vec = {};
    ei_eac_vec = {};
    ti_ui =  uhs_ti_v(F_v, rho_v, bu_v,                   Riub_v, Ruh_v, Rus_v,             Ti_c, tus_v, all_params);
    ei_ui =  uhs_ei_v(F_v, rho_v, bu_v, piuloc_v, puks_v, Riub_v, Ruh_v, Rus_v, kapi, etau, Ti_c);
    ti_eac_vec{end+1} = ti_ui;
    ei_eac_vec{end+1} = ei_ui;

    Fn_v = cell(U,1);
    

    % LnF tasks

    % Identify LnF tasks
        % Identify only-positive cost (OPC) tasks 
            % Offload OPC tasks to local UAV one by one through least costly subchannel
            % Allocate minimum resources in UAV one by one.
            % If not enough resources, just stop and they will be left local unfeasible
        % Identify OPC tasks again. If there are, run OPC processing again
        % Identify some-negative cost (SNC) tasks
        % Run QTCAJOSA for SNC tasks
        % If OPC tasks are left, perform OPC processing for them 
    

    % OPC tasks resource allocation
    [bu_min_opc, rho_b_opc, f_min_opc, lnf_inds, snc_inds, opc_inds, Fun_lnf] = LnF_processing(Ti_c, bu_v, Riub_v, Ruh_v, Rus_v, piuloc_v, puks_v, Vv_v, vh_v, vs_v,...
                        F_min_v, Fn_v, Fun,  Fhun, Fsun, I_v, tus_v, epe, ept, etau, kapi, alc_all, all_params);

    for u=1:U
        F_min_v{u}(:,2) = f_min_opc{u};
        % sum(F_min_v{u}(:,2))
    end

    % Selective QTCAJOSA (S-QTCAJOSA) for SNC tasks
    % dlmwrite('outputEPT40.csv', ['SNC'], '-append', 'delimiter', ';');
    [bu_min_snc, rho_min_snc, F_min_snc, Phi_eac_snc, ti_eac_snc, ei_eac_snc] = greedy_solve_cent_feas(piuloc_v, puks_v, Riub_v, Ruh_v, ...
                                                     Rus_v, B, F_min_v, Fun_lnf, Fhu, Fsu, I_v, ept, epe, etau, kapi, tus_v, Ti_c, all_params, ...
                                                     alc_all, snc_inds, rho_b_opc);
    % dlmwrite('outputEPT40.csv', ['Post-SNC'], '-append', 'delimiter', ';');
% 
    % Adjust frequency and NLN indexes
    F_snc = 0;
    Fun_nln = zeros(U,1);
    nln_inds = cell(U,1);
    for u=1:U
        % F_min_snc{u}
        F_snc_u = sum(F_min_snc{u});
        F_snc = F_snc + F_snc_u;
        Fun_nln(u) = Fun(u) - F_snc_u(2);

        nln_inds{u} = setdiff(1:I_v(u), snc_inds{u});
    end

    % SNC Tasks not allocated, allocate as OPC
    [bu_min_post, rho_min_post, F_min_post, Fun_post] = post_SNC_processing(Ti_c, bu_min_snc, rho_min_snc, F_min_snc, Fun_nln,...
                            Riub_v, Ruh_v, Rus_v, piuloc_v, puks_v, Vv_v,...
                            Fhun, Fsun, tus_v, epe, ept, etau, kapi, all_params, snc_inds);

    

    
    % S-QTCAJOSA for nLnF tasks
    [bu_min_nln, rho_min_nln, F_min_nln, Phi_eac_nln, ti_eac_nln, ei_eac_nln] = greedy_solve_cent_feas(piuloc_v, puks_v, Riub_v, Ruh_v, ...
                                                     Rus_v, B, F_min_post, Fun_post, Fhun - F_snc(3), Fsun - F_snc(4), I_v, ept, epe, etau, kapi, tus_v, Ti_c, all_params, ...
                                                     alc_all, nln_inds, rho_min_post);
    
    % F_nln = 0;
    % Fun_all = zeros(U,1);
    % for u=1:U
    %     F_nln_u = sum(F_min_nln{u});
    %     F_nln = F_nln + F_nln_u;
    %     Fun_all(u) = Fun_nln(u) - F_nln_u(2);
    % end

    for u=1:U
        bu_min_v{u}     = ( ( bu_min_nln{u} +  bu_min_post{u} ) >=1 );
        rho_min_v{u}    = ( (rho_min_nln{u} + rho_min_post{u})  >=1 );
    end

    Phi_eac_vec_ = cat(2, Phi_eac_vec, Phi_eac_snc, Phi_eac_nln);
    Phi_all_vec_ = sum(Phi_eac_vec_)';
    ti_eac_vec_  = cat(2, ti_eac_vec, ti_eac_snc, ti_eac_nln);
    ei_eac_vec_  = cat(2, ei_eac_vec, ei_eac_snc, ei_eac_nln);
    F_min_v = F_min_nln;

end
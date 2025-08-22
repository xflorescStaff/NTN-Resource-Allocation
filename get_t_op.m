function [t_op, i_op, top_all, nop_all, t_op_v] = get_t_op(all_params)
    % Assuming 1 cycle per operation
    It  = all_params.It;
    B   = all_params.B;
    U   = all_params.U;
    Fu  = all_params.Fu;
    Fi  = all_params.Fi;
    Fhu = all_params.Fhu;
    Fsu = all_params.Fsu;
    

    Iu = It/U;
    tuMax = max(all_params.tus_v);

    % 1) B) IoT Computation Resources
        o_LC    = zeros(1,3);
        t_LC    = zeros(1,3);
        
        % At HAPS
        o_LC(1) = 26*It;
        t_LC(1) = o_LC(1)/Fhu;
        % At UAVs
        o_LC(2) = 26*Iu;
        t_LC(2) = o_LC(2)/Fu;
        % At IoT
        o_LC(3) = 26;
        t_LC(3) = o_LC(3)/Fi;


    % 2) C) IoT Power Allocation
        o_LP    = zeros(1,3);
        t_LP    = zeros(1,3);

        % At HAPS
        o_LP(1) = 390*It*B;
        t_LP(1) = o_LP(1)/Fhu;
        % At UAVs
        o_LP(2) = 390*Iu*B;
        t_LP(2) = o_LP(2)/Fu;
        % At IoT
        o_LP(3) = 390*B;
        t_LP(3) = o_LP(3)/Fi;

    % 3) E) Offloading
        o_RO    = zeros(1,3);
        t_RO    = zeros(1,3);

        % 1) At HAPS centralized
        o_RO(1) = It*( 6*(It^2) + 6*It*B + 100*It + 3*B + 100 );
        t_RO(1) = o_RO(1)/Fhu;
        % 2) At UAVs distributed
        o_RO(2) = It*( 6*(Iu^2) + 6*Iu*B + 100*Iu + 3*B + 100 );
        t_RO(2) = o_RO(2)/Fu;
        % 3) At UAVs independent
        o_RO(3) = Iu*( 6*(Iu^2) + 6*Iu*B + 100*Iu + 3*B + 100 );
        t_RO(3) = o_RO(3)/Fu;
        
        

    % 4) D) Remote Computation Resources
        o_RR    = zeros(1,2);
        t_RR    = zeros(1,2);
        
        % At HAPS centralized/distributed
        o_RR(1) = (U+2)*(2*(Iu^2) + 24*Iu + 15);
        t_RR(1) = o_RR(1)/Fhu;
        % At UAVs independent
        o_RR(2) =     3*(2*(Iu^2) + 24*Iu + 15);
        t_RR(2) = o_RR(1)/Fu;

    % 5) F) UAV Power Allocation
        o_RP    = zeros(1,2);
        t_RP    = zeros(1,2);

        % At HAPS
        % o_RP(1) = U*( 22*Iu + 25893 );        % Previous
        N = 20;
        o_RP(1) = U*( 18*Iu + 38 + 36*N );
        t_RP(1) = o_RP(1)/Fhu;
        % At UAVs
        % o_RP(2) = 22*Iu + 25893;              % Previous
        o_RP(2) = 18*Iu + 38 + 36*N;
        t_RP(2) = o_RP(2)/Fu;
    






    

    % 6) B1-A) NO LEO - Offloading
        o_NL_RO    = zeros(1,3);
        t_NL_RO    = zeros(1,3);

        % 1) At HAPS centralized
        o_NL_RO(1) = It*( 4*(It^2) + 5*It*B + 65*It + 3*B + 71 );
        t_NL_RO(1) = o_NL_RO(1)/Fhu;
        % 2) At UAVs distributed
        o_NL_RO(2) = It*( 4*(Iu^2) + 5*Iu*B + 65*Iu + 3*B + 71 );
        t_NL_RO(2) = o_NL_RO(2)/Fu;
        % 3) At UAVs independent
        o_NL_RO(3) = Iu*( 4*(Iu^2) + 5*Iu*B + 65*Iu + 3*B + 71 );
        t_NL_RO(3) = o_NL_RO(3)/Fu;

    % 7) B1-B) NO LEO - Remote Computation Resources
        o_NL_RR    = zeros(1,2);
        t_NL_RR    = zeros(1,2);
        
        % At HAPS centralized/distributed
        o_NL_RR(1) = (U+1)*(2*(Iu^2) + 24*Iu + 15);
        t_NL_RR(1) = o_NL_RR(1)/Fhu;
        % At UAVs independent
        o_NL_RR(2) =     2*(2*(Iu^2) + 24*Iu + 15);
        t_NL_RR(2) = o_NL_RR(1)/Fu;


    


    % 8) B2-A) NO HAPS - Offloading
        o_NH_RO    = zeros(1,3);
        t_NH_RO    = zeros(1,3);

        % 1) At LEO centralized
        o_NH_RO(1) = It*( 4*(It^2) + 5*It*B + 65*It + 3*B + 71 );
        t_NH_RO(1) = o_NH_RO(1)/Fsu + 2*tuMax;
        % 2) At UAVs distributed
        o_NH_RO(2) = It*( 4*(Iu^2) + 5*Iu*B + 65*Iu + 3*B + 71 );
        t_NH_RO(2) = o_NH_RO(2)/Fu + It*2*tuMax;
        % 3) At UAVs independent
        o_NH_RO(3) = Iu*( 4*(Iu^2) + 5*Iu*B + 65*Iu + 3*B + 71 );
        t_NH_RO(3) = o_NH_RO(3)/Fu + 2*tuMax;
    
    % 9) B2-B) NO HAPS - Remote Computation Resources
        o_NH_RR    = zeros(1,2);
        t_NH_RR    = zeros(1,2);
        
        % At LEO centralized/distributed
        o_NH_RR(1) = (U+1)*(2*(Iu^2) + 24*Iu + 15);
        t_NH_RR(1) = o_NH_RR(1)/Fsu;
        % At UAVs independent
        o_NH_RR(2) =     2*(2*(Iu^2) + 24*Iu + 15);
        t_NH_RR(2) = o_NH_RR(1)/Fu;



    % 10) B3) Non-Adaptive Greedy - Offloading
        o_NA_RO    = zeros(1,3);
        t_NA_RO    = zeros(1,3);

        % 1) At HAPS centralized
        o_NA_RO(1) = It*( 6*It*B + 28*It + 3*B + 55 ) + 3*( 2*(It^2) + 24*It + 15 );
        t_NA_RO(1) = o_NA_RO(1)/Fhu;
        % 2) At UAVs distributed
        o_NA_RO(2) = It*( 6*Iu*B + 28*Iu + 3*B + 55 ) + 3*( 2*(Iu^2) + 24*Iu + 15 );
        t_NA_RO(2) = o_NA_RO(2)/Fu;
        % 3) At UAVs independent
        o_NA_RO(3) = Iu*( 6*Iu*B + 28*Iu + 3*B + 55 ) + 3*( 2*(Iu^2) + 24*Iu + 15 );
        t_NA_RO(3) = o_NA_RO(3)/Fu;
    

        
    % Total Delays
        i_op =    [ 3 3 3 2 2;      % Independent Resources - Fully Distributed (IoT-UAV)
                    2 2 3 2 2;      % Independent Resources - Fully UAV (UAV)
                    3 3 2 2 2;      % Central Resources - Extensively Distributed (IoT-UAV, messaging through HAPS)
                    2 2 2 2 2;      % Central Resources - Distributed (UAV, no IOTs)
                    1 1 1 1 1];     % Completely Centralized (HAPS)
        
        t_op       = zeros(1,size(i_op,1));
        t_op_nl    = zeros(1,size(i_op,1));
        t_op_nh    = zeros(1,size(i_op,1));
        t_op_na    = zeros(1,size(i_op,1));
        t_op_ni    = zeros(1,size(i_op,1));
        
        for i = 1:size(i_op,1)
            t_op(i)    = t_LC(i_op(i,1)) + t_LP(i_op(i,2)) +    t_RO(i_op(i,3)) +    t_RR(i_op(i,4)) + t_RP(i_op(i,5));     % All nodes
            t_op_nl(i) = t_LC(i_op(i,1)) + t_LP(i_op(i,2)) + t_NL_RO(i_op(i,3)) + t_NL_RR(i_op(i,4)) + t_RP(i_op(i,5));     % No LEO
            t_op_nh(i) = t_LC(i_op(i,1)) + t_LP(i_op(i,2)) + t_NH_RO(i_op(i,3)) + t_NH_RR(i_op(i,4)) + t_RP(i_op(i,5));     % No HAPS
            t_op_na(i) = t_LC(i_op(i,1)) + t_LP(i_op(i,2)) + t_NA_RO(i_op(i,3)) +    t_RR(i_op(i,4)) + t_RP(i_op(i,5));     % No UAV

            t_op_ni(i) = t_LC(i_op(i,1)) + 0               + 0                  + 0                  + 0;                   % Only IoT
        end

    
    top_all = [];
    top_all.t_LC    = t_LC;
    top_all.t_LP    = t_LP;
    top_all.t_RO    = t_RO;
    top_all.t_RR    = t_RR;
    top_all.t_RP    = t_RP;

    nop_all = [];
    nop_all.t_LC    = o_LC;
    nop_all.t_LP    = o_LP;
    nop_all.t_RO    = o_RO;
    nop_all.t_RR    = o_RR;
    nop_all.t_RP    = o_RP;
    
    t_op_v  = {t_op, t_op_nl, t_op_nh, t_op_na};


    t_op_v  = {t_op, t_op_nl, t_op_nh, t_op_na, t_op_ni};


    

    % t_op_v  = [];
    % t_op_v.t_op     = t_op;
    % t_op_v.t_op_nl  = t_op_nl;
    % t_op_v.t_op_nh  = t_op_nh;
    % t_op_v.t_op_na  = t_op_na;

    
    
end
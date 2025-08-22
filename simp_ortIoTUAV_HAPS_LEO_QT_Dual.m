%% 
% This script models the second, "easiest" case
% 1 subchannel chosen by every IoT node in the IoT-UAV segment
% UAV-HAPS segment present
% UAV-LEO segment present
%   Using QT and dual decomposition
%   Greedy algorithm

%% Single IoT cluster (1 UAV case)
clc, clear, close all

I       = 40;       % Number of IoTs
B       = 20;       % Number of available channels
Mup     = 64;       % Number of antenna elements in UAV square UPA (sqrt(M) X sqrt(M))
Mul     = 64;       % Number of antenna elements in UAV ULA
Mh      = 64;       % Number of antenna elements in HAPS
Ms      = 64;       % Number of antenna elements in LEO

% Carrier frequencies
fiu     = 2.4e9;
fua     = 23e9;

% Carrier wavelengths
liu     = 3e8/fiu;
lua     = 3e8/fua;

% Bandwidths
Bu = 100e6;     % Bandwidth per Iot-UAV subchannel [Hz]
Bh = 1e9;     % Bandwidth per UAV-HAPS  subchannel [Hz]
Bs = 1e9;     % Bandwidth per UAV-LEO   subchannel [Hz]

% Available resources at nodes
% Fi      = 0.1e9;    % Total computation frequency available at IoT devices [Hz]
% Fu      = 10e9;     % Total computation frequency available at UAV [Hz]
% Fhu     = 20e9;     % Total computation frequency available at HAPS [Hz]
% Fsu     = 30e9;     % Total computation frequency available at LEO [Hz]

Fi      = 0.1e8;    % Total computation frequency available at IoT devices [Hz]
Fu      = 10e9;     % Total computation frequency available at UAV [Hz]
Fhu     = 20e9;     % Total computation frequency available at HAPS [Hz]
Fsu     = 30e9;     % Total computation frequency available at LEO [Hz]

Pi      = 0.1;        % Total power available at IoT device in watts [W]
Pu      = 50;       % Total power available at UAV [W]

auki = 10;          % Penalty function weight

% Positions of nodes
ru = [0,    0,      200]'  ;    % Position of UAV
rh = [200,  0,      20e3]' ;    % Position of HAPS
rs = [0,    200,    500e3]';   	% Position of LEO

tus = norm(ru - rs)/(3e8);      % One way UAV-LEO delay

    rng(2024)
ri = 10*randn(3,I);
ri(3,:) = 0;
    rng('default')


% Compute IoT (omni) - UAV (UPA) beamsteering vectors
A = get_as_UPA(ru, ri, Mup);

% Computing IoT-UAV Rice channels
Hiu = get_hiu(ru, ri, A, fiu, B);          % ALERT! I'm using 

% Compute UAV-HAPS channels
Auh = get_as_UH(ru, rh, Mul, Mh);
Huh = get_H_UH(ru, rh, lua, Auh);

% Compute UAV-LEO channels
Aus = get_as_UH(ru, rs, Mul, Ms);
Hus = get_H_UH(ru, rs, lua, Aus);






N0          = -174;                             % Noise dBm per Hz
Pnu_dBm      = pow2db(db2pow(N0)*Bu);     % IoT-UAV noise power in dBm
Pnu          = db2pow(Pnu_dBm)*(1e-3);           % IoT-UAV noise power in W
Pnh_dBm      = pow2db(db2pow(N0)*Bh);     % UAV-HAPS noise power in dBm
Pnh          = db2pow(Pnh_dBm)*(1e-3);           % UAV-HAPS noise power in W
Pns_dBm      = pow2db(db2pow(N0)*Bs);     % UAV-LEO noise power in dBm
Pns          = db2pow(Pns_dBm)*(1e-3);           % UAV-LEO noise power in W


Pn_dB   = -109 - 30;        % Noise power in dBW
Pn      = db2pow(Pn_dB);    % Noise power [W]



sys_res = struct(...
            'Fi',   Fi, ...
            'Fu',   Fu, ...
            'Fhu',   Fhu, ...
            'Fsu',   Fsu, ...
            'Pi',   Pi, ...
            'Pu',   Pu, ...
            'Pnu',  Pnu,...
            'Pnh',  Pnh,...
            'Pns',  Pns,...
            'Bu',   Bu,...
            'B',   B);

sys_params = struct( ...
            'I',    I, ...
            'B',    B, ...
            'Bu',   Bu, ...
            'Bh',   Bh, ...
            'Bs',   Bs, ...
            'Mup',  Mup, ...
            'Mul',  Mul, ...
            'Mh',   Mh, ...
            'Ms',   Ms, ...
            'auki', auki, ...
            'Fi',   Fi, ...
            'Fu',   Fu, ...
            'Fhu',   Fhu, ...
            'Fsu',   Fsu, ...
            'Pi',   Pi, ...
            'Pu',   Pu, ...
            'Pnu',  Pnu,...
            'Pnh',  Pnh,...
            'Pns',  Pns,...
            'fiu',  fiu, ...
            'fua',  fua, ...
            'liu',  liu, ...
            'lua',  lua);

% Task generation

rng(2025)

    % Sizes
% mTask = 50e6 ;      % Mean around 50 Mb
% sTask = 20e6 ;      % Std. dev. of 20 Mb

mTask = 5e3 ;      % Mean around 5 Kb
sTask = 2e3 ;      % Std. dev. of 2 Kb

di = abs( mTask +  sTask*randn(1,I) );

    % Cycles/bit
ci = 100*ones(1,I);

    % Maximum delay
% mti = 3e0 ;           % Mean around 3s
% sti = 1e0 ;           % Std. dev. of 1s
mti = 3e0 ;           % Mean around 3s
sti = 0.1e0 ;           % Std. dev. of 1s
ti = abs( mti +  sti*randn(1,I) );

Ti = [di; ci; ti];      % Tasks in total

rng('default')

% ept = 1e-5;
ept = 0.1;
epe = 1 - ept;

kapi = 1e-28;           % Switching capacitance of IoT device i
etau = 1e-4;            % Energy per bit for UAV
                            % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems
                            
e_p = 1e-2;             % Helper variable to avoid divergence


%% Initializations

% Scaling factor por piu powers
Giu = squeeze(sum(abs(Hiu).^2));
pi_sc = 1;

% Initializations
[piu_i, puk_i, bu_i, rho_i, F_i] = init_new_vars(sys_params, sys_res, pi_sc);
[V, G] = get_rxBF_MRC(piu_i, Hiu, Pnu);
% % Rates
% [V, G] = get_rxBF_MMSENorm(piu_i, Hiu, Pnu);
[gam, ~, ~, ~] = getSINR(G, V, piu_i, Pnu);
Riub_i = Bu*log2( 1 + gam );


piu = piu_i;
puk = puk_i;
bu  = bu_i;
% rho = rho_i;
F   = F_i;


%% Solution - Local frequency computation (from before)

fs_consts  =    get_v2new_smallconsts(bu, F, epe, ept, kapi, etau, ru, rs, Ti);
% Get the struct fields into variables
fields = fieldnames(fs_consts);
for i = 1:length(fields)
    assignin('caller', fields{i}, fs_consts.(fields{i}));
end

[Floc, al_c] = solve_local(nei, nbi, ept, Fi);
F(:,1) = Floc;

F(:,2)  = init_F( Ti, Fu  );
F(:,3)  = init_F( Ti, Fhu );
F(:,4)  = init_F( Ti, Fsu );


%% Solution - Local Tx power

piuloc = locp_solve_local_p(F, G, Hiu, Ti, ept, epe, Pnu, Pi, Bu);
piuloc = real(piuloc);

% IoT - UAV
[V, G] = get_rxBF_MRC(piuloc, Hiu, Pnu);
[gam, ~, ~, ~] = getSINR(G, V, piuloc, Pnu);
Riub  = Bu*log2( 1 + gam  );

%% Initializations UAV-HAP/LEO

puks = zeros(2,1);
puks(1) = 10*uh_init_p(Riub, F, Huh, Pu, Pnh, Bh, Ti);
puks(2) = 10*us_init_p(Riub, F, Hus, Pu, Pns, Bs, Ti, tus);

if sum(puks) > Pu
    puks = Pu*puks/sum(puks);
end

% puks = Pu*puks/sum(puks);

% bu(:,2) = round(rand(I,1));
% bu(:,3) = 1 - bu(:,2);

% bu(:,2) = 0.5*ones(I,1);
% bu(:,3) = 0.5*ones(I,1);

% bu(:,2) = zeros(I,1);
% bu(:,3) = zeros(I,1);

bu = bu*0;

%% Constants

% IoT - UAV
bt = di'.*ci'./F(:,1);
ct = di'.*ci'.*( 1./F(:,2) - 1./F(:,1) ) + di'./Riub;

co = (ept*di'.*ci'./ti').*( 1./F(:,2) - 1./F(:,1) ) + epe*etau*di' - epe*kapi*(F(:,1).^2).*di'.*ci'...
    + (ept*di'./ti').*(1./Riub) + epe*di'.*piuloc./Riub;

rhx = 0.5*ones(I,B);

% UAV - HAPS
Gh = (max(svd(Huh))^2);
Ruh  = Bh*log2( 1 + ( puks(1).*Gh/Pnh ) );
% 
% nh  = (ept*di'.*ci'./ti').*( 1./F(:,3) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
%      +(ept*di'./Ruh)*( (1./ti)*bu(:,2) ) ...
%      +(ept*(1./ti')./Ruh)*( di*bu(:,2) );
% 
% nth = di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) + (1./Ruh)*(di*bu(:,2)) ; 
% 
% 
% UAV - LEO
Gs   = (max(svd(Hus))^2);
Rus  = Bs*log2( 1 + ( puks(2).*Gs/Pns ) );
% 
% ns   = (ept*di'.*ci'./ti').*( 1./F(:,4) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
%      +(ept*di'./Rus)*( (1./ti)*bu(:,3) ) ...
%      +(ept*(1./ti')./Rus)*( di*bu(:,3) ) ...
%      + 2*ept*(1./ti')*tus;
% 
% nts  = di'.*ci'.*( 1./F(:,4) - 1./F(:,2) ) + (1./Rus)*(di*bu(:,3)) + 2*tus; 


%%
%% Improved greedy solution (one by one)

% Parameters
nDual       = 1000;
tn          = 1;
min_vals    = zeros(nDual,min([I,B]));
lam_v       = zeros(nDual,min([I,B]),I );
Phi_min     = 1e12;

% Initializations
beth        = zeros(I,1);
bets        = zeros(I,1);
rho         = zeros(I,B);
Vv          = ones(I,B);
Phi_vec     = [];
    

% Iteration
for Ii = 1:min([I,B])
    
    % Initialize dual variables
    lam = 0*ones(I,1);

    % Phi_vec = [];
    % bethprev = bu(:,2);
    % betsprev = bu(:,3);
    % rhoprev = rhx;

    lamprev     = lam;
    bethprev    = beth;
    betsprev    = bets;
    rhoprev     = rho;
    
    for id = 1:nDual
        % Initialize beth, bets and rho
        beth_b    = beth;
        bets_b    = bets;
        rho_b     = rho;

        % % Initialize auxiliary vectors
        % 
        % u_h     = zeros(I,1);
        % u_s     = zeros(I,1);
        % v       = zeros(I,1);
        
        % Compute constants
            % UAV - HAPS
        nh  = (ept*di'.*ci'./ti').*( 1./F(:,3) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
             +(ept*di'./Ruh)*( (1./ti)*bu(:,2) ) ...
             +(ept*(1./ti')./Ruh)*( di*bu(:,2) );
        
        nth = di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) + (1./Ruh)*(di*bu(:,2)) ; 
        
            % UAV - LEO
        ns   = (ept*di'.*ci'./ti').*( 1./F(:,4) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
             +(ept*di'./Rus)*( (1./ti)*bu(:,3) ) ...
             +(ept*(1./ti')./Rus)*( di*bu(:,3) ) ...
             + 2*ept*(1./ti')*tus;
        
        nts  = di'.*ci'.*( 1./F(:,4) - 1./F(:,2) ) + (1./Rus)*(di*bu(:,3)) + 2*tus; 
        
        % Form decision matrices
        U           = co + lam.*ct;
        U           = U .* Vv;

        ubh         = nh + lam.*nth + (di'/Ruh)*lam'*bu(:,2);
        Uvh         = U + ubh;
        Uvh(Uvh>0)  = 0;
        Uvh         = Uvh.*(-sign(ubh));

        ubs         = ns + lam.*nts + (di'/Rus)*lam'*bu(:,3);
        Uvs         = U + ubs;
        Uvs(Uvs>0)  = 0;
        Uvs         = Uvs.*(-sign(ubs));
    
        % Find greedy IoT-UAV-HAPS minimums
        
        % Best IoT-UAV link
        [min_val_u,min_ind_u]   = min(U,[],"all");
        [ind_i_u,ind_b_u]       = ind2sub(size(U),min_ind_u);

        % Best UAV-HAP link
        [min_val_h,min_ind_h]   = min(Uvh,[],"all");
        [ind_i_h,ind_b_h]       = ind2sub(size(Uvh),min_ind_h);

        % Best UAV-LEO link
        [min_val_s,min_ind_s]   = min(Uvs,[],"all");
        [ind_i_s,ind_b_s]       = ind2sub(size(Uvs),min_ind_s);
        
        % Choose the best remote link
        if min_val_s <= min_val_h
            min_val = min_val_s;
            min_ind = min_ind_s;
            ind_i   = ind_i_s;
            ind_b   = ind_b_s;
            ind_lin = 2;
            fprintf("Assigned to LEO\t min_val = %5f\n", min_val)
        else
            min_val = min_val_h;
            min_ind = min_ind_h;
            ind_i   = ind_i_h;
            ind_b   = ind_b_h;
            ind_lin = 1;
            fprintf("Assigned to HAP\t min_val = %5f\n", min_val)
        end
        
        if min_val < 0
            % U(ind_i,:)      = inf;
            % Set IoT-UAV and UAV-HAPS/LEO decision variables
            rho_b(ind_i,ind_b)    = 1;
            if ind_lin==1
                beth_b(ind_i)     = 1;
            else
                bets_b(ind_i)     = 1;
            end
            
        elseif min_val_u < 0
            min_val = min_val_u;
            min_ind = min_ind_u;
            ind_i   = ind_i_u;
            ind_b   = ind_b_u;
            ind_lin = 0;
            rho_b(ind_i,ind_b)    = 1;
        else
            ind_i   = 0;
            ind_b   = 0;
            ind_lin = 0;
        end
        
        % Update dual variables
        for i = 1:I
            deli = bt(i) + ct(i,:)*rho(i,:)' ...
                + beth(i)*nth(i) ...
                + (bu(i,2)/Ruh)*( di*(beth - bu(:,2)) ) ...
                + bets(i)*nts(i) ...
                + (bu(i,3)/Rus)*( di*(bets - bu(:,3)) );
            lam(i) = max(lam(i) + tn*(deli - ti(i)), 0 );
        end
        
        % Obtain objective function and delay
        bu_b = bu;
        bu_b(:,1) = sum(rho_b,2);
        bu_b(:,2) = beth_b;
        bu_b(:,3) = bets_b;
        
        Phi =  uhsf(piuloc, puks, rho_b, bu_b, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
        tdi = uhs_ti(F, rho_b, bu_b, Riub, Ruh, Rus, Ti, tus);
        
            if Phi<0
                pause()
            end

        Phi_vec = [Phi_vec, Phi];
        
        % Save best iteration (if feasible)
        tfeas = max(tdi - ti',0);
        if( (sum(tfeas) == 0)&( Phi < Phi_min ) )
            Phi_min     = Phi;
            beth_min    = beth_b;
            bets_min    = bets_b;
            bu_min      = bu_b;
            rho_min     = rho_b;
        end
        lam_v(id, Ii,:) = lam;
        % Phi_vec = [Phi_vec, Phi];
        % min_vals(id,Ii) = Phi;
        
        

        
        % Check for convergence
        % if (sum(lam)<=0)&(bethprev==beth)&(betsprev==bets)&(rhoprev == rho)
        %     fprintf("n = %i\t\t Convergence!\t\t Min. val= %.8f\n", Ii, Phi);
        %     min_vals(id:end,Ii) = Phi;
        %     break
        % end
        if ( max(abs((lamprev - lam)./lamprev)) <1e-5 )||( prod(lamprev == lam) )
            fprintf("n = %i\t id = %i \t Convergence!\t\t Min. val= %.8f\n", Ii, id, Phi);
            min_vals(id:end,Ii) = Phi;
            break
        end
        
        lamprev = lam;
        bethprev = beth_b;
        betsprev = bets_b;
        rhoprev = rho_b; 
    end
    
    if (ind_i + ind_b + ind_lin == 0)
        % No new allocation performed. Finish.
        fprintf("\t\t Algorithm Convergence!\t %i nodes allocated\n", Ii-1);
        break;
    else
        % Assign to the IoT-UAV link and clean user and band from
        % consideration
        rho(ind_i, ind_b) = 1;
        Vv(ind_i,:) = inf;
        Vv(:,ind_b) = inf;
        
        % Assign the corresponding UAV-HAP or UAV-LEO link
        if ind_lin==1
            beth(ind_i) = 1;
        elseif ind_lin==2
            bets(ind_i) = 1;
        end

        bu(:,1) = sum(rho,2);
        bu(:,2) = beth;
        bu(:,3) = bets;
    end
        
        % ind_i   = 0;
        %     ind_b   = 0;
        %     ind_lin = 0;
    % plot(Phi_vec)
    
    
    % if id == nDual
    %     fprintf("No convergence! :(\t\t Highest value for convergence: %i \n", Ii-1);
    %     % break;
    % end
    fprintf("")
end

figure
plot(min_vals')
figure
plot(Phi_vec)

%%
% %% Greedy solution
% 
% % Ii = 1;
% nDual       = 1000;
% tn          = 1;
% min_vals    = zeros(nDual,min([I,B]));
% lam_v       = zeros(nDual,min([I,B]),I );
% Phi_min     = 1e12;
% 
% for Ii = 1:min([I,B])
%     Phi_vec = [];
%     bethprev = bu(:,2);
%     betsprev = bu(:,3);
%     rhoprev = rhx;
% 
%     % Initialize dual variables
%     lam = 10*ones(I,1);
%     for id = 1:nDual
%         % Initialize beth, bets y rho
%         beth    = zeros(I,1);
%         bets    = zeros(I,1);
%         rho     = zeros(I,B);
% 
%         % Initialize index (b, {1,0}) and value vectors
%         uh_ind  = zeros(I,2);
%         uh_val  = zeros(I,2);
% 
%         us_ind = zeros(I,2);
%         us_val = zeros(I,2);
% 
%         v_ind   = zeros(I,2);
%         v_val   = zeros(I,2);
% 
%         % Form the decision matrices
%         U       = co + lam.*ct;
% 
%         ubh         = nh + lam.*nth + (di'/Ruh)*lam'*bu(:,2);
%         Uvh         = U + ubh;
%         Uvh(Uvh>0)  = 0;
%         Uvh         = Uvh.*(-sign(ubh));
% 
%         ubs         = ns + lam.*nts + (di'/Rus)*lam'*bu(:,3);
%         Uvs         = U + ubs;
%         Uvs(Uvs>0)  = 0;
%         Uvs         = Uvs.*(-sign(ubs));
% 
%         % Find greedy IoT-UAV-HAPS minimums
% 
%         for it=1:min([Ii,I,B])
%             % Best UAV-HAP link
%             [min_val_h,min_ind_h]   = min(Uvh,[],"all");
%             [ind_i_h,ind_j_h]       = ind2sub(size(Uvh),min_ind_h);
% 
%             % Best UAV-LEO link
%             [min_val_s,min_ind_s]   = min(Uvs,[],"all");
%             [ind_i_s,ind_j_s]       = ind2sub(size(Uvs),min_ind_s);
% 
%             % Choose the best link
%             if min_val_s <= min_val_h
%                 min_val = min_val_s;
%                 min_ind = min_ind_s;
%                 ind_i   = ind_i_s;
%                 ind_j   = ind_j_s;
%                 ind_lin = 2;
%             else
%                 min_val = min_val_h;
%                 min_ind = min_ind_h;
%                 ind_i   = ind_i_h;
%                 ind_j   = ind_j_h;
%                 ind_lin = 1;
%             end
% 
%             v_val(ind_i,1)      = min_val;
%             v_ind(ind_i,1)      = ind_j;
%             v_ind(ind_i,2)      = ind_lin;
% 
%             Uvh(ind_i,:)        = inf;
%             Uvh(:,ind_j)        = inf;
%             Uvs(ind_i,:)        = inf;
%             Uvs(:,ind_j)        = inf;
% 
%             if min_val < 0
%                 U(ind_i,:)      = inf;
%                 % Set IoT-UAV and UAV-HAPS/LEO decision variables
%                 rho(ind_i,ind_j)    = 1;
%                 if ind_lin==1
%                     beth(ind_i)     = 1;
%                 else
%                     bets(ind_i)     = 1;
%                 end
%             end
%         end
% 
%         Ni = min([I,B]) - sum(beth);     % Number of possible tasks at UAV
% 
%         % Find greedy IoT-UAV minimums
%         for it=1:Ni
%             [min_val,min_ind]   = min(U,[],"all");
%             [ind_i,ind_j]       = ind2sub(size(U),min_ind);
% 
%             uh_val(ind_i,1)      = min_val;
%             uh_ind(ind_i,1)      = ind_j;
% 
%             U(ind_i,:)      = inf;
%             U(:,ind_j)      = inf;
%             if min_val < 0
%                 % Set IoT-UAV decision variables
%                 rho(ind_i,ind_j)    = 1;
%             end
%         end
% 
%         % Update dual variables
%         for i = 1:I
%             deli = bt(i) + ct(i,:)*rho(i,:)' ...
%                 + beth(i)*nth(i) ...
%                 + (bu(i,2)/Ruh)*( di*(beth - bu(:,2)) ) ...
%                 + bets(i)*nts(i) ...
%                 + (bu(i,3)/Rus)*( di*(bets - bu(:,3)) );
%             lam(i) = max(lam(i) + tn*(deli - ti(i)), 0 );
%         end
% 
%         % Obtain 
%         bu(:,1) = sum(rho,2);
%         bu(:,2) = beth;
%         bu(:,3) = bets;
%         Phi =  uhsf(piuloc, puks, rho, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
% 
%         % Save best iteration (if feasible)
%         % tdi = uh_ti(F, rho, bu, Riub, Ruh, Ti);
%         tdi = uhs_ti(F, rho, bu, Riub, Ruh, Rus, Ti, tus);
%         tfeas = max(tdi - ti',0);
%         if( (sum(tfeas) == 0)&( Phi < Phi_min ) )
%             Phi_min     = Phi;
%             beth_min    = beth;
%             bets_min    = bets;
%             bu_min      = bu;
%             rho_min     = rho;
%         end
%         lam_v(id, Ii,:) = lam;
%         Phi_vec = [Phi_vec, Phi];
%         min_vals(id,Ii) = Phi;
% 
%         % Update constants
%             % UAV - HAPS
%         nh  = (ept*di'.*ci'./ti').*( 1./F(:,3) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
%              +(ept*di'./Ruh)*( (1./ti)*bu(:,2) ) ...
%              +(ept*(1./ti')./Ruh)*( di*bu(:,2) );
% 
%         nth = di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) + (1./Ruh)*(di*bu(:,2)) ; 
% 
%             % UAV - LEO
%         ns   = (ept*di'.*ci'./ti').*( 1./F(:,4) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
%              +(ept*di'./Rus)*( (1./ti)*bu(:,3) ) ...
%              +(ept*(1./ti')./Rus)*( di*bu(:,3) ) ...
%              + 2*ept*(1./ti')*tus;
% 
%         nts  = di'.*ci'.*( 1./F(:,4) - 1./F(:,2) ) + (1./Rus)*(di*bu(:,3)) + 2*tus; 
% 
% 
% 
%         % Check for convergence
%         if (sum(lam)<=0)&(bethprev==beth)&(betsprev==bets)&(rhoprev == rho)
%             fprintf("n = %i\t\t Convergence!\t\t Min. val= %.8f\n", Ii, Phi);
%             min_vals(id:end,Ii) = Phi;
%             break
%         end
% 
%         % Check for zig-zagging
% 
% 
%         bethprev = beth;
%         betsprev = bets;
%         rhoprev = rho; 
%     end
% 
%     % plot(Phi_vec)
% 
% 
%     if id == nDual
%         fprintf("No convergence! :(\t\t Highest value for convergence: %i \n", Ii-1);
%         % break;
%     end
% 
% end
% 
% plot(min_vals)

%% 2nd Step: optimal power computation
phs = uh_solve_p(bu(:,2), rho, F, Huh, Riub, Ti, ept, epe, Pnh, Pu, Bh);

% Update constants
puks(1) = phs;
Ruh  = Bh*log2( 1 + ( puks(1).*(max(svd(Huh))^2)/Pnh ) );
nh  = (ept*di'.*ci'./ti').*( 1./F(:,3) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
     +(ept*di'./Ruh)*( (1./ti)*bu(:,2) ) ...
     +(ept*(1./ti')./Ruh)*( di*bu(:,2) );

nth = di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) + (1./Ruh)*(di*bu(:,2)) ; 

%%
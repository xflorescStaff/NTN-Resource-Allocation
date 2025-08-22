%% 
% This script models the third, "easiest" case
% 1 subchannel chosen by every IoT node in the IoT-UAV segment
% UAV-HAPS segment present
% UAV-LRO segment present

%% Single IoT cluster (1 UAV case)
clc, clear, close all

I       = 40;       % Number of IoTs
B       = 20;       % Number of available channels
Mup     = 64;       % Number of antenna elements in UAV square UPA (sqrt(M) X sqrt(M))
Mul     = 64;       % Number of antenna elements in UAV ULA
Mh      = 49;       % Number of antenna elements in HAPS
Ms      = 81;       % Number of antenna elements in LEO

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
Fsu     = 300e9;     % Total computation frequency available at LEO [Hz]

Pi      = 0.1;        % Total power available at IoT device in watts [W]
Pu      = 50;       % Total power available at UAV [W]

auki = 10;          % Penalty function weight

% Positions of nodes
ru = [0,    0,      200]'  ;    % Position of UAV
rh = [200,  0,      20e3]' ;    % Position of HAPS
rs = [0,    200,    500e3]';   	% Position of LEO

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
mti = 3e-1 ;           % Mean around 3s
sti = 1e-1 ;           % Std. dev. of 1s
ti = abs( mti +  sti*randn(1,I) );

Ti = [di; ci; ti];      % Tasks in total

rng('default')

ept = 0.8;
epe = 1 - ept;

kapi = 1e-28;           % Switching capacitance of IoT device i
etau = 1e-4;            % Energy per bit for UAV
                            % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems
                            
e_p = 1e-2;             % Helper variable to avoid divergence


%% Initializations

% Scaling factor por piu powers
Giu = squeeze(sum(abs(Hiu).^2));
% pi_sc = 10*max(Giu(:)/Pnu);
pi_sc = 1;

% Initializations
[piu_i, puk_i, bu_i, rho_i, F_i] = init_new_vars(sys_params, sys_res, pi_sc);
[V, G] = get_rxBF_MRC(piu_i, Hiu, Pnu);
% % Rates
% [V, G] = get_rxBF_MMSENorm(piu_i, Hiu, Pnu);
[gam, ~, ~, ~] = getSINR(G, V, piu_i, Pnu);
Riub_i = Bu*log2( 1 + gam );
% Ruh_i  = Bh*log2( 1 + ( puk_i(1).*(max(svd(Huh))^2)/Pnh ) );
% Rus_i  = Bs*log2( 1 + ( puk_i(2).*(max(svd(Hus))^2)/Pns ) );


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


%% Solution - Local Tx power

piuloc = locp_solve_local_p(F, G, Hiu, Ti, ept, epe, Pnu, Pi, Bu);
piuloc = real(piuloc);

% IoT - UAV
[V, G] = get_rxBF_MRC(piuloc, Hiu, Pnu);
[gam, ~, ~, ~] = getSINR(G, V, piuloc, Pnu);
Riub  = Bu*log2( 1 + gam  );

%% Initialization - UAV-HAPS power

puks = zeros(2,1);

tus = norm(ru - rs)/(3e8);

puks(1) = uh_init_p(Riub, F, Huh, Pu, Pnh, Bh, Ti);
puks(2) = us_init_p(Riub, F, Hus, Pu, Pns, Bs, Ti, tus);
    % puks(2) = puks(1);

if sum(puks) > Pu
    puks = Pu*puks/sum(puks);
end

bu(:,2) = round(rand(I,1));
bu(:,3) = 1 - bu(:,2);

bu(:,2) = 0.5*ones(I,1);
bu(:,3) = 0.5*ones(I,1);


piu
%% Constants

bt = di'.*ci'./F(:,1);
ct = di'.*ci'.*( 1./F(:,2) - 1./F(:,1) ) + di'./Riub;

co = (ept*di'.*ci'./ti').*( 1./F(:,2) - 1./F(:,1) ) + epe*etau*di' - epe*kapi*(F(:,1).^2).*di'.*ci'...
    + (ept*di'./ti').*(1./Riub) + epe*di'.*piuloc./Riub;

% UAV - HAPS
Ruh  = Bh*log2( 1 + ( puks(1).*(max(svd(Huh))^2)/Pnh ) );
bhM = bu(:,2) - bu(:,2)';
dtM = di' ./ ti;

bh  = (ept*di'.*ci'./ti').*( 1./F(:,3) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
     -(1./Ruh)*(ept/2)*sum( bhM.*( dtM + dtM' ), 2 ) ;
bth = di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) -(1./Ruh)*(1/2)*sum( bhM.*di, 2 ) ;

% UAV - LEO
Rus  = Bs*log2( 1 + ( puks(2).*(max(svd(Hus))^2)/Pns ) );
bsM = bu(:,3) - bu(:,3)';

bs  = (ept*di'.*ci'./ti').*( 1./F(:,4) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
     -(1./Rus)*(ept/2)*sum( bsM.*( dtM + dtM' ), 2 ) + 2*(ept./ti')*tus ;
bts = di'.*ci'.*( 1./F(:,4) - 1./F(:,2) ) - (1./Rus)*(1/2)*sum( bsM.*di, 2 ) + 2*tus ;


rhx = 0.5*ones(I,B);
Phi_vec = [];

%% 
% Prepare matrices

Do = 2*dtM + eye(I).*( ones(I)*( dtM + dtM' ) );

%% Optimization loop

itM = 100;      % Maximum number of iterations

cvx_opt_i = 9e9;

% Penalty constants
aukGin = 1e-3;
aukGbe = 1e-3;

for iti = 1:itM

    % cvx_solver mosek
    % cvx_solver sedumi
    cvx_begin quiet

        variables rho(I,B) beth(I,1) bets(I,1)


        F1 = sum(sum( rho.*co ));
        F2 = sum(bh.*beth) + (1./Ruh)*(ept/4)*( beth'*Do*beth );
        F3 = sum(bs.*bets) + (1./Rus)*(ept/4)*( bets'*Do*bets );

        % Penalty function
        aukGin  = aukGin*(1+1e-2);
        aukGbe  = aukGbe*(1+1e-2);
        Gin     = (rhx.^2)     - ( 2*rhx - 1 ).*rho;
        Gbh     = (bu(:,2).^2) - ( 2*bu(:,2)- 1 ).*beth;
        Gbs     = (bu(:,3).^2) - ( 2*bu(:,3)- 1 ).*bets;
        Fg      = aukGin*sum(Gin(:)) + aukGbe*sum(Gbh(:)) + aukGbe*sum(Gbs(:));
        

        minimize F1 + F2 + F3 + Fg


        subject to

            vec(rho) <= 1;
            vec(rho) >= 0;

            sum(rho,1) <=1;
            sum(rho,2) <=1;

            vec(beth) <= 1;
            vec(beth) >= 0;
            vec(beth) <= sum(rho,2);

            vec(bets) <= 1;
            vec(bets) >= 0;
            vec(bets) <= sum(rho,2);

            vec(beth) + vec(bets) <= 1;

            Bm = diag(di);
            for i=1:I
                Mi = zeros(I,I);
                Mi(i,:) = 1;
                Di = Bm + ((2*eye(I) + Mi)*Bm*Mi');

                deli = bt(i) + ct(i,:)*rho(i,:)' ...
                    + beth(i)*bth(i) + (1./Ruh)*(1/4)*( beth'*Di*beth )...
                    + (1./Ruh)*(1/2)*(bhM(:,i)'.*di)*beth...
                    + (1./Ruh)*(1/4)*(bhM(i,:).^2)*di'...
                    + bets(i)*bts(i) + (1./Rus)*(1/4)*( bets'*Di*bets )...
                    + (1./Rus)*(1/2)*(bsM(:,i)'.*di)*bets...
                    + (1./Rus)*(1/4)*(bsM(i,:).^2)*di';

                deli <= ti(i)
            end

    cvx_end
    
    % Logging
    
    err = cvx_opt_i - cvx_optval;
    
    
    
    cvx_opt_i = cvx_optval;
    
    
    % Variables Update

    rhx = max(rho,0);
    % rhx = round(max(rho,0));
    rhx(rhx<1e-8) = 0;
    rhx( (rhx<1.000001)&(rhx>0.999999) ) = 1;

        

    bu(:,2) = max(beth, 0);
    bu(:,3) = max(bets, 0);

    % bu(:,2) = round(max(beth, 0));
    % bu(:,3) = round(max(bets, 0));

    bu( (bu<1.001)&(bu>0.999) ) = 1;
    bu(bu<0.001) = 0;
    puk(1) = puks(1);
    puk(2) = puks(2);
    % Objective value gathering
    Phi =  uhsf(piuloc, puks, rhx, round(bu), F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
    Phi_vec = [Phi_vec, Phi];

    % Constants Update

    % UAV - HAPS
        bhM = bu(:,2) - bu(:,2)';
        
        bh  = (ept*di'.*ci'./ti').*( 1./F(:,3) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
             -(1./Ruh)*(ept/2)*sum( bhM.*( dtM + dtM' ), 2 ) ;
        bth = di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) -(1./Ruh)*(1/2)*sum( bhM.*di, 2 ) ;
        
        % UAV - LEO
        bsM = bu(:,3) - bu(:,3)';
        
        bs  = (ept*di'.*ci'./ti').*( 1./F(:,4) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
             -(1./Rus)*(ept/2)*sum( bsM.*( dtM + dtM' ), 2 ) + 2*(ept./ti')*tus ;
        bts = di'.*ci'.*( 1./F(:,4) - 1./F(:,2) ) - (1./Rus)*(1/2)*sum( bsM.*di, 2 ) + 2*tus ;

    

%     fprintf("Constants updated!\n")

    if err >0
        mono = "↓ Descend";
    else
        mono = "↑ Ascend";
    end
    
    fprintf("CVX end %i \t Status: %s\t\t or_val=%.8f\t\t val=%.8f\t\t %s\n",iti, cvx_status, Phi, cvx_optval, mono)
    
    if err <=1e-10

        Gbhe = (bu(:,2).^2) - ( 2*bu(:,2)- 1 ).*bu(:,2);
        Gbse = (bu(:,3).^2) - ( 2*bu(:,3)- 1 ).*bu(:,3);

        if (abs(sum(Gbhe)) > 0.01)||(abs(sum(Gbse)) > 0.01)
            fprintf("Convergence Reached, but non-binary results... readjusting\n");
            aukGbe = aukGbe*1.5;
            continue;
        end

        fprintf("Convergence Reached!\n");
        break;
    end
    
end
plot(Phi_vec)


%%

% %% 2nd Step: optimal power computation
% phs = uh_solve_p(bu(:,2), rhx, F, Huh, Riub, Ti, ept, epe, Pnh, Pu, Bh);
% 
% % Update constants
% puks(1) = phs;
% puk(1) = puks;
% Ruh  = Bh*log2( 1 + ( puks(1).*(max(svd(Huh))^2)/Pnh ) );
% bh  = (ept*di'.*ci'./ti').*( 1./F(:,3) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
%      -(1./Ruh)*(ept/2)*sum( bhM.*( dtM + dtM' ), 2 ) ;
% bth = di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) -(1./Ruh)*(1/2)*sum( bhM.*di, 2 ) ;
% 
% %% 3rd Step: optimal computation frequency allocation
% 
% % TODO
% 
% 

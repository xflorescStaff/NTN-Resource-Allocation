%% 
% This script models the first, "easiest" case, with only 1 subchannel
% chosen by every IoT node, and only with the IoT-UAV segment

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
Fsu     = 30e9;     % Total computation frequency available at LEO [Hz]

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
% [gam, ~, ~, ~] = getSINR(G, V, piu_i, Pnu);
% Riub_i = Bu*log2( 1 + gam );
% Ruh_i  = Bh*log2( 1 + ( puk_i(1).*(max(svd(Huh))^2)/Pnh ) );
% Rus_i  = Bs*log2( 1 + ( puk_i(2).*(max(svd(Hus))^2)/Pns ) );


piu = piu_i;
puk = puk_i;
bu  = bu_i;
rho = rho_i;
F   = F_i;


% Rates

% [Vz, Gz] = get_rxBFZF(piu, Hiu, Pnu)

%     [gam, sig_s, tot_s, int_s] = getSINR(G, V, piu, Pnu)
%     [gamz, sig_sz, tot_sz, int_sz] = getSINR(Gz, Vz, piu, Pnu)
% [V, G] = get_rxBF_MRC(piu, Hiu, Pnu);

% % Orthogonal channels
% G = G.*eye(I);


% [gam, ~, ~, ~] = getSINR(G, V, piu, Pnu);
% Riub = Bu*log2( 1 + gam );
% Ruh  = Bh*log2( 1 + ( puk(1).*(max(svd(Huh))^2)/Pnh ) );
% Rus  = Bs*log2( 1 + ( puk(2).*(max(svd(Hus))^2)/Pns ) );

%%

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

%% Offloading problem 

% Constants
[V, G] = get_rxBF_MRC(piuloc, Hiu, Pnu);
[gam, ~, ~, ~] = getSINR(G, V, piuloc, Pnu);
Riub  = Bu*log2( 1 + gam  );

bt = di'.*ci'./F(:,1);
at = di'.*ci'.*( 1./F(:,2) - 1./F(:,1) );
ct = at + di'./Riub;

ao = (ept*di'.*ci'./ti').*( 1./F(:,2) - 1./F(:,1) ) + epe*etau*di' - epe*kapi*(F(:,1).^2).*di'.*ci';
co = ao + (ept*di'./ti').*(1./Riub) + epe*di'.*piuloc./Riub;

rhx = 0.5*ones(I,B);

%%
% cvx_solver mosek
cvx_solver sedumi
cvx_begin

    variables rho(I,B)
    
    % Penalty function
    auki = 1e-1;
    Gin = (rhx.^2) - ( 2*rhx - 1 ).*rho;
    Fg = auki*sum(Gin(:));
    Fg = 0;
    
    minimize 0.00001*sum(sum( rho.*co )) + Fg
    

    subject to
    
        vec(rho) <= 1;
        vec(rho) >= 0;
        
        sum(rho,1) <=1;
        sum(rho,2) <=1;
        
        for i=1:I
            bt(i) + ct(i,:)*rho(i,:)' <= ti(i);
        end
        
        
cvx_end

%%
rhx = max(rho,0);
rhx(rhx<1e-8) = 0;
rhx( (rhx<1.000001)&(rhx>0.999999) ) = 1;
sparse(rhx)
%%
figure
hold on
plot(bt, 'b', 'DisplayName', 'Local Computation')
plot(bt + min(ct')' , 'r', 'DisplayName', 'Remote Computation')
plot(ti, 'k', 'DisplayName', 'Maximum Delay')

legend('show')



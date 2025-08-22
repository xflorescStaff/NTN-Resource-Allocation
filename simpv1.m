%%
%% Single IoT cluster (1 UAV case)
clc, clear, close all

I       = 80;       % Number of IoTs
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

Fi      = 0.1e9;    % Total computation frequency available at IoT devices [Hz]
Fu      = 100e9;     % Total computation frequency available at UAV [Hz]
Fhu     = 200e9;     % Total computation frequency available at HAPS [Hz]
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

rng(2024)

    % Sizes
% mTask = 50e6 ;      % Mean around 50 Mb
% sTask = 20e6 ;      % Std. dev. of 20 Mb

mTask = 5e3 ;      % Mean around 5 Kb
sTask = 2e3 ;      % Std. dev. of 2 Kb

di = abs( mTask +  sTask*randn(1,I) );

    % Cycles/bit
ci = 100*ones(1,I);

    % Maximum delay
mti = 10e-3 ;           % Mean around 3s
sti = 1e-3 ;           % Std. dev. of 1s
ti = abs( mti +  sti*randn(1,I) );

Ti = [di; ci; ti];      % Tasks in total

rng('default')

ept = 0.5;
epe = 1 - ept;

kapi = 1e-28;           % Switching capacitance of IoT device i
etau = 1e-4;            % Energy per bit for UAV
                            % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems
                            
e_p = 1e-2;             % Helper variable to avoid divergence

%%

% Scaling factor por piu powers
Giu = squeeze(sum(abs(Hiu).^2));
% pi_sc = 10*max(Giu(:)/Pnu);
pi_sc = 1;

% Initializations
[piu_i, puk_i, bu_i, rho_i, F_i] = init_new_vars(sys_params, sys_res, pi_sc);

% Rates
[V, G] = get_rxBF(piu_i, Hiu, Pnu);
[gam, ~, ~, ~] = getSINR(G, V, piu_i, Pnu);
Riub_i = Bu*log2( 1 + gam );
Ruh_i  = Bh*log2( 1 + ( puk_i(1).*(max(svd(Huh))^2)/Pnh ) );
Rus_i  = Bs*log2( 1 + ( puk_i(2).*(max(svd(Hus))^2)/Pns ) );


piu = piu_i;
puk = puk_i;
bu  = bu_i;
rho = rho_i;
F   = F_i;


% Rates
[V, G] = get_rxBF(piu, Hiu, Pnu);
[gam, ~, ~, ~] = getSINR(G, V, piu, Pnu);
Riub = Bu*log2( 1 + gam );
Ruh  = Bh*log2( 1 + ( puk(1).*(max(svd(Huh))^2)/Pnh ) );
Rus  = Bs*log2( 1 + ( puk(2).*(max(svd(Hus))^2)/Pns ) );

%% Constants

fs_consts  =    get_new_smallconsts(bu, F, epe, ept, kapi, etau, ru, rs, Ti, e_p);
of_consts  =    get_new_ofconsts(piu, puk, bu, rho, Hiu, Riub, Ruh, Rus, epe, Ti, e_p, fs_consts, sys_params);
del_consts =    get_new_delconsts(piu, bu, rho, Hiu, Riub, Ruh, Rus, e_p, fs_consts, sys_params);

% I may need to scale the computation frequencies and corresponding constants (the constants are very small)

% Get the struct fields into variables
fields = fieldnames(fs_consts);
for i = 1:length(fields)
    assignin('caller', fields{i}, fs_consts.(fields{i}));
end

fields = fieldnames(of_consts);
for i = 1:length(fields)
    assignin('caller', fields{i}, of_consts.(fields{i}));
end

fields = fieldnames(del_consts);
for i = 1:length(fields)
    assignin('caller', fields{i}, del_consts.(fields{i}));
end




%% Optimization problem

cvx_solver mosek
% cvx_solver sedumi
cvx_begin
%     variables bx(size(bu_i)) rhx(size(rho)) fx(size(F)) pix(size(piu_i)) pux(size(puk_i))
    variables pix(size(piu_i)) pux(size(puk_i)) fx(size(F))
    variable bx(size(bu_i)) binary
    variable rhx(size(rho)) binary
    expression mterm(I,1)

    Ruhx  = Bh*log( 1 + ( pux(1).*(max(svd(Huh))^2)/Pnh ) )/log(2);
    Rusx  = Bs*log( 1 + ( pux(2).*(max(svd(Hus))^2)/Pns ) )/log(2);
    
    % Fx = sum( om_i2.*fx(:,1).^2 + om_i1.*fx(:,1) - om_iu.*fx(:,2) - om_ih.*fx(:,3) - om_is.*fx(:,4)...
    %     + om_ia.*bx(:,1) + xibh.*bx(:,2) + xibs.*bx(:,3) ...
    %     + sum(chi_p.*pix,2) + sum(chi_o.*rhx,2) ...
    %     + pux(1)*sum(uph_p) - Ruhx*sum(uph_R)   ...
    %     + pux(2)*sum(ups_p) - Rusx*sum(ups_R) );

    % Fx = sum( ...
    %       om_i2.*fx(:,1).^2 + ...
    %     + om_i1.*fx(:,1) ...
    %     - om_iu.*fx(:,2) ...
    %     - om_ih.*fx(:,3) ...
    %     - om_is.*fx(:,4) ...
    %     + om_ia.*bx(:,1) ...
    %     + xibh.*bx(:,2) ...
    %     + xibs.*bx(:,3) ...
    %     + sum(chi_p.*pix,2) ...
    %     + sum(chi_o.*rhx,2) ...
    %     + pux(1)*sum(uph_p) ...
    %     + pux(2)*sum(ups_p) ...
    %     - Ruhx*sum(uph_R) ...
    %     - Rusx*sum(ups_R));
    % 
    % Fx = sum( ...
    %     + om_ia.*bx(:,1) ...
    %     + xibh.*bx(:,2) ...
    %     + xibs.*bx(:,3) ...
    %     + sum(chi_p.*pix,2) ...
    %     + sum(chi_o.*rhx,2) ...
    %     + pux(1)*sum(uph_p) ...
    %     + pux(2)*sum(ups_p) ...
    %     - Ruhx*sum(uph_R) ...
    %     - Rusx*sum(ups_R));
    alp = sum(rhx,2)./( sum(rho,2) + e_p*(1e-5) );

    
    Fx = 0;
    Fx = Fx + sum( om_i2.*fx(:,1).^2 );
    Fx = Fx + sum( om_i1.*fx(:,1) );
    Fx = Fx - sum( om_iu.*fx(:,2) );
    Fx = Fx - sum( om_ih.*fx(:,3) );
    Fx = Fx - sum( om_is.*fx(:,4) );
    
    % Fx = Fx + sum( om_ia.*bx(:,1) );
    Fx = Fx + sum( om_ia.*alp );
    
    Fx = Fx + sum( xibh.*bx(:,2) );
    Fx = Fx + sum( xibs.*bx(:,3) );
    Fx = Fx + sum( sum(chi_p.*pix,2) );
    Fx = Fx + sum( sum(chi_o.*rhx,2) );
    Fx = Fx + sum( pux(1)*sum(uph_p) );
    Fx = Fx + sum( pux(2)*sum(ups_p) );
    Fx = Fx - sum( Ruhx*sum(uph_R) );
    Fx = Fx - sum( Rusx*sum(ups_R) );

    
    

    % Penalty function
%     auki = 1e4;
%     Gin = (bu.^2) - ( 2*bu - 1 ).*bx;
%     G = auki*sum(Gin(:));
%     
    % Sparsity enforcing function
    % S = sum( pix(:)./(piu(:)+e_p*(1e4)) );
    % S = sum( pix(1,:)./(piu(1,:)+e_p) );
    
    Phi = Fx;
    
    minimize Phi
    % minimize 0

    subject to
    
    % for i=1:B
    %     bx(:,1) >= rhx(:,i);
    % end

    sum(pix/pi_sc,2) <= Pi;
    vec(pix) >= 0;
    vec(pix) <= vec(rhx)*Pi;
    
    pux >= 0;
    pux(1) <= sum(bx(:,2))*Pu;          %Mainly to shut down when no task is offloaded
    pux(2) <= sum(bx(:,3))*Pu;
    sum(pux) <= Pu;
    

    
    vec(rhx) <= vec(pix)./(vec(piu) + e_p) + 0.8;
    
    vec(bx) >= 0;
    vec(bx) <= 1;
    
    % bx(:,2) <= bx(:,1);
    % bx(:,3) <= bx(:,1);
    bx(:,2) <= alp + 0.8;
    bx(:,3) <= alp + 0.8;
    
    bx(:,2) + bx(:,3) <= 1;

    
    
    vec(fx) >= 0;
    
    fx(:,1) <= (1-alp)*Fi;
    fx(:,1) <= (1-bx(:,2))*Fi;
    fx(:,1) <= (1-bx(:,3))*Fi;

    fx(:,2) <= alp*Fu;
    fx(:,2) <= (1-bx(:,2))*Fu;
    fx(:,2) <= (1-bx(:,3))*Fu;
    sum(fx(:,2)) <= Fu;
    
    fx(:,3) <= alp*Fhu;
    fx(:,3) <= bx(:,2)*Fhu;
    fx(:,3) <= (1-bx(:,3))*Fhu;
    sum(fx(:,3)) <= Fhu;

    
    fx(:,4) <= alp*Fsu;
    fx(:,4) <= (1-bx(:,2))*Fsu;
    fx(:,4) <= bx(:,3)*Fsu;
    sum(fx(:,4)) <= Fsu;

    
    % Total computation frequency available at LEO [Hz]

        

    % mms = ones(I,I,B).*reshape(pix,[1,size(pix,1),size(pix,2)]);

    % mterm = zeros(I,1);
    for mi=1:I
        mterm(mi) = sum(sum(squeeze(chi_ij_t(mi,:,:)).*pix));
    end
    
    ti = 0;
    ti =  ti    + om_i1.*fx(:,1) ;
    ti =  ti    - om_iu.*fx(:,2) ;  
    ti =  ti    - om_ih.*fx(:,3) ;
    ti =  ti    - om_is.*fx(:,4) ;

    % ti =  ti    + xia_t.*bx(:,1) ;
    ti =  ti    + xia_t.*alp ;
    
    ti =  ti    + xibh_t.*bx(:,2) ;
    ti =  ti    + xibs_t.*bx(:,3) ;
    ti =  ti    + uph_b_t.*(nij*bx(:,2)) ;
    ti =  ti    + ups_b_t.*(nij*bx(:,3));
    ti =  ti    + sum(chi_p_t.*pix,2);
    ti =  ti    + sum(chi_o_t.*rhx,2);
    ti =  ti    + mterm;
    ti =  ti    - Ruhx*sum(uph_R_t) ;
    ti =  ti    - Rusx*sum(ups_R_t) ;
    ti =  ti    + om_i_t;
        
    % ti <= ept;


cvx_end

%% Update for next step

F = full(fx);
piu = full(pix);
puk = full(pux);
bu = full(bx);
rho = full(rhx);

% Rates
[V, G] = get_rxBF(piu, Hiu, Pnu);
[gam, ~, ~, ~] = getSINR(G, V, piu, Pnu);
Riub = Bu*log2( 1 + gam );
Ruh  = Bh*log2( 1 + ( puk(1).*(max(svd(Huh))^2)/Pnh ) );
Rus  = Bs*log2( 1 + ( puk(2).*(max(svd(Hus))^2)/Pns ) );

fs_consts  =    get_new_smallconsts(bu, F, epe, ept, kapi, etau, ru, rs, Ti, e_p);
of_consts  =    get_new_ofconsts(piu, puk, bu, rho, Hiu, Riub, Ruh, Rus, epe, Ti, e_p, fs_consts, sys_params);
del_consts =    get_new_delconsts(piu, bu, rho, Hiu, Riub, Ruh, Rus, e_p, fs_consts, sys_params);

% Get the struct fields into variables
fields = fieldnames(fs_consts);
for i = 1:length(fields)
    assignin('caller', fields{i}, fs_consts.(fields{i}));
end

fields = fieldnames(of_consts);
for i = 1:length(fields)
    assignin('caller', fields{i}, of_consts.(fields{i}));
end

fields = fieldnames(del_consts);
for i = 1:length(fields)
    assignin('caller', fields{i}, del_consts.(fields{i}));
end

fprintf("\nConstants Updated!\n\n");

%%

%%
%% Single IoT cluster (1 UAV case)
clc, clear, close all

I       = 10;       % Number of IoTs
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
Fi      = 0.1e9;    % Total computation frequency available at IoT devices [Hz]
Fu      = 10e9;     % Total computation frequency available at UAV [Hz]
Fhu     = 20e9;     % Total computation frequency available at HAPS [Hz]
Fsu     = 30e9;     % Total computation frequency available at LEO [Hz]

% Fi      = 0.1e8;    % Total computation frequency available at IoT devices [Hz]
% Fu      = 100e9;     % Total computation frequency available at UAV [Hz]
% Fhu     = 200e9;     % Total computation frequency available at HAPS [Hz]
% Fsu     = 300e9;     % Total computation frequency available at LEO [Hz]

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
mti = 10 ;           % Mean around 3s
sti = 1 ;           % Std. dev. of 1s
ti = abs( mti +  sti*randn(1,I) );

Ti = [di; ci; ti];      % Tasks in total

rng('default')

ept = 0.1;
epe = 1 - ept;

kapi = 1e-28;           % Switching capacitance of IoT device i
etau = 1e-4;            % Energy per bit for UAV
                            % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems

%%

% Scaling factor por piu powers
Giu = squeeze(sum(abs(Hiu).^2));
pi_sc = 10*max(Giu(:)/Pnu);
% pi_sc = 1;

% Initializations
[piu_i, puk_i, bu_i, F] = init_vars(sys_params, sys_res, pi_sc);


% Rates

Riub_i = Bu*log2( 1 + ( (piu_i/pi_sc).*Giu/Pnu ) );
Ruh_i  = Bh*log2( 1 + ( puk_i(1).*(max(svd(Huh))^2)/Pnh ) );
Rus_i  = Bs*log2( 1 + ( puk_i(2).*(max(svd(Hus))^2)/Pns ) );

% Objective Function Constants
[chi_p, chi_R, chi_i, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R] = get_it_consts(piu_i/pi_sc, puk_i, bu_i, F, Riub_i, Ruh_i, Rus_i, epe, ept, kapi, etau, ru, rs, Ti);


% yf = funf(piu_i, puk_i, bu_i, Riub, Ruh, Rus, chi_p, chi_R, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R)


piu = piu_i;
puk = puk_i;
bu = bu_i;


% Rates
Riub = Bu*log2( 1 + ( (piu/pi_sc).*Giu/Pnu ) );
Ruh  = Bh*log2( 1 + ( puk(1).*(max(svd(Huh))^2)/Pnh ) );
Rus  = Bs*log2( 1 + ( puk(2).*(max(svd(Hus))^2)/Pns ) );

% Get Constants
[chi_p, chi_R, chi_i, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R] = get_it_consts(piu/pi_sc, puk, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, ru, rs, Ti);
[nei, nij, chi_p_t, chi_R_t, chi_i_t, uph_b_t, uph_bi_t, uph_R_t, ups_b_t, ups_bi_t, ups_R_t] = get_it_delconsts(piu/pi_sc, bu, F, Riub, Ruh, Rus, ept, ru, rs, Ti);

[nei, nbi, niu, nij, mus] = get_fs_consts(epe, ept, kapi, etau, ru, rs, Ti);

% Giu = squeeze(sum(abs(Hiu).^2));

e_p = 1e-10;

%%
% % Scaling factor por piu powers
% Giu = squeeze(sum(abs(Hiu).^2));
% 
% % Initializations
% [piu_i, puk_i, bu_i, F] = init_vars(sys_params, sys_res, 1);
% 
% 
% % Rates
% 
% Riub_i = Bu*log2( 1 + ( (piu_i/pi_sc).*Giu/Pnu ) );
% Ruh_i  = Bh*log2( 1 + ( puk_i(1).*(max(svd(Huh))^2)/Pnh ) );
% Rus_i  = Bs*log2( 1 + ( puk_i(2).*(max(svd(Hus))^2)/Pns ) );
% 
% % Objective Function Constants
% [chi_p, chi_R, chi_i, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R] = get_it_consts(piu_i, puk_i, bu_i, F, Riub_i, Ruh_i, Rus_i, epe, ept, kapi, etau, ru, rs, Ti);
% 
% 
% % yf = funf(piu_i, puk_i, bu_i, Riub, Ruh, Rus, chi_p, chi_R, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R)
% 
% 
% piu = piu_i;
% puk = puk_i;
% bu = bu_i;
% 
% 
% % Rates
% Giu = squeeze(sum(abs(Hiu).^2));
% Riub = Bu*log2( 1 + ( piu.*Giu/Pnu ) );
% Ruh  = Bh*log2( 1 + ( puk(1).*(max(svd(Huh))^2)/Pnh ) );
% Rus  = Bs*log2( 1 + ( puk(2).*(max(svd(Hus))^2)/Pns ) );
% 
% % Get Constants
% [chi_p, chi_R, chi_i, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R] = get_it_consts(piu, puk, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, ru, rs, Ti);
% [nei, nij, chi_p_t, chi_R_t, chi_i_t, uph_b_t, uph_bi_t, uph_R_t, ups_b_t, ups_bi_t, ups_R_t] = get_it_delconsts(piu, bu, F, Riub, Ruh, Rus, ept, ru, rs, Ti);
% 
% [nei, nbi, niu, nij, mus] = get_fs_consts(epe, ept, kapi, etau, ru, rs, Ti);
% 
% Giu = squeeze(sum(abs(Hiu).^2));
% 
% e_p = 1e-10;

% %%
% 
% cvx_solver sedumi
% %
% cvx_begin
%     variables bx(size(bu_i)) pix(size(piu_i)) pux(size(puk_i))
%     % variables bx(size(bu_i)) pix(size(piu_i)) pux(size(puk_i)) Riubx(size(piu_i)) Ruhx(1) Rusx(1)
% 
% 
%     Fx =    chi_p'*( sum(pix,2) ) - chi_R'*( sum(Riubx,2) ) + ...
%             uph_b'*bx(:,1) + pux(1)*sum(uph_p) - Ruhx*sum(uph_R) + ...
%             ups_b'*bx(:,2) + pux(2)*sum(ups_p) - Rusx*sum(ups_R) ;
% 
%     % Penalty function
%     auki = 1e4;
%     Gin = (bu.^2) - ( 2*bu - 1 ).*bx;
%     G = auki*sum(Gin(:));
% 
%     Phi = Fx + G;
% 
%     minimize Phi
% 
%     % minimize 0
% 
% 
% 
%     subject to
% 
%     sum(pix,2) <= Pi;
% 
%     sum( pix./(piu+e_p) ,1) <= Pi;
% 
%     vec(pix) >= 0;
% 
%     sum(pux) <= Pu;
% 
%     pux >= 0;
% 
%     vec(bx) >= 0;
% 
%     vec(bx) <= 1;
% 
%     bx(:,1) <= sum(pix,2)./( sum(piu,2) + e_p);
% 
%     bx(:,2) <= sum(pix,2)./( sum(piu,2) + e_p);
% 
%         pux(1) <= sum(bx(:,1))*Pu;
%         pux(2) <= sum(bx(:,2))*Pu;
% 
%     ti = nei.*( 1./(F(:,1) + e_p) )/ept + ...
%         chi_p_t.*( sum(pix,2) ) - chi_R_t.*( sum(Riubx,2) ) + chi_i_t + ...
%         uph_bi_t.*bx(:,1) + uph_b_t.*( nij*bx(:,1) ) - uph_R_t*Ruhx + ...
%         ups_bi_t.*bx(:,2) + ups_b_t.*( nij*bx(:,2) ) - ups_R_t*Rusx;
% 
%     ti <= 1;
% 
%     % r1 == log(1 + puk(1));
% 
%     % Riubx <= Bu*log( 1 + ( pix.*Giu/Pnu ) )/log(2);
%     % Ruhx  <= Bh*log( 1 + ( pux(1).*(max(svd(Huh))^2)/Pnh ) )/log(2);
%     % Rusx  <= Bs*log( 1 + ( pux(2).*(max(svd(Hus))^2)/Pns ) )/log(2);
% 
% 
% cvx_end

%%

cvx_solver mosek
% cvx_solver sedumi
cvx_begin
    variables bx(size(bu_i)) pix(size(piu_i)) pux(size(puk_i))
    % variables pix(size(piu_i)) pux(size(puk_i)) 
    % variable bx(size(bu_i)) binary

    % Riubx = Bu*log( 1 + ( pix.*Giu/Pnu ) )/log(2);
    Riubx = Bu*log( 1 + ( (pix/pi_sc).*Giu/Pnu ) )/log(2);
    Ruhx  = Bh*log( 1 + ( pux(1).*(max(svd(Huh))^2)/Pnh ) )/log(2);
    Rusx  = Bs*log( 1 + ( pux(2).*(max(svd(Hus))^2)/Pns ) )/log(2);


    Fx =    chi_p'*( sum(pix/pi_sc,2) ) - chi_R'*( sum(Riubx,2) ) + ...
            uph_b'*bx(:,1) + pux(1)*sum(uph_p) - Ruhx*sum(uph_R) + ...
            ups_b'*bx(:,2) + pux(2)*sum(ups_p) - Rusx*sum(ups_R) ;

    % Penalty function
    auki = 1e4;
    Gin = (bu.^2) - ( 2*bu - 1 ).*bx;
    G = auki*sum(Gin(:));
    
    % Sparsity enforcing function
    % S = sum( pix(:)./(piu(:)+e_p*(1e4)) );
    % S = sum( pix(1,:)./(piu(1,:)+e_p) );
    
    Phi = Fx + G;

    % Phi = Fx + S;

    % Phi = Fx ;

    minimize Phi

    % minimize 0



    subject to

    % sum(pix,2) <= Pi;

    sum(pix/pi_sc,2) <= Pi;

%     sum( pix./(piu+e_p) ,1) <= 1;

    vec(pix) >= 1e-12;

    sum(pux) <= Pu;

    pux >= 0;

    vec(bx) >= 0;
    % 
    vec(bx) <= 1;

    bx(:,1) <= sum(pix,2)./( sum(piu,2) + e_p) + 0.5;
    % 
    bx(:,2) <= sum(pix,2)./( sum(piu,2) + e_p) + 0.5;

    bx(:,1) + bx(:,2) <= 1;

        pux(1) <= sum(bx(:,1))*Pu;
        pux(2) <= sum(bx(:,2))*Pu;

    ti = nei.*( 1./(F(:,1) + e_p) )/ept + ...
        chi_p_t.*( sum(pix/pi_sc,2) ) - chi_R_t.*( sum(Riubx,2) ) + chi_i_t + ...
        uph_bi_t.*bx(:,1) + uph_b_t.*( nij*bx(:,1) ) - uph_R_t*Ruhx + ...
        ups_bi_t.*bx(:,2) + ups_b_t.*( nij*bx(:,2) ) - ups_R_t*Rusx;
% chi_p_t.*( sum(pix,2) ) - chi_R_t.*( sum(Riubx,2) ) + chi_i_t + ...

    ti <= 1;


cvx_end




%%

piu = max(pix,0);
puk = max(pux,0);
bu = max(bx,0);

%%

% Rates
Giu = squeeze(sum(abs(Hiu).^2));
Riub = Bu*log2( 1 + ( (piu/pi_sc).*Giu/Pnu ) );
Ruh  = Bh*log2( 1 + ( puk(1).*(max(svd(Huh))^2)/Pnh ) );
Rus  = Bs*log2( 1 + ( puk(2).*(max(svd(Hus))^2)/Pns ) );

% Get Constants
[chi_p, chi_R, chi_i, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R] = get_it_consts(piu/pi_sc, puk, bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, ru, rs, Ti);
[~, ~, chi_p_t, chi_R_t, chi_i_t, uph_b_t, uph_bi_t, uph_R_t, ups_b_t, ups_bi_t, ups_R_t] = get_it_delconsts(piu/pi_sc, bu, F, Riub, Ruh, Rus, ept, ru, rs, Ti);
[nei, nbi, niu, nij, mus] = get_fs_consts(epe, ept, kapi, etau, ru, rs, Ti);
% e_p = 1e-10;

y13 = f13(piu/pi_sc, bu, F, Riub, Ruh, Rus, nei, nij, chi_p_t, chi_R_t, chi_i_t, uph_bi_t, uph_b_t, uph_R_t, ups_bi_t, ups_b_t, ups_R_t, e_p, ept);
y13r = f13r(piu/pi_sc, bu, F, Riub, Ruh, Rus, nei, nij, mus, e_p, ept, Ti);
yf = funf(piu/pi_sc, puk, bu, Riub, Ruh, Rus, chi_p, chi_R, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R);
yr = funr(piu/pi_sc, puk, bu, F, Riub, Ruh, Rus, nei, nbi, niu, nij, mus, e_p, epe, Ti);

figure
hold on
plot(y13)
plot(y13r)
% plot(y13, DisplayName, 'Conv.')
% plot(y13r, DisplayName, 'True')
legend show

fprintf('Error in objective function: \t\t Absolute= %.5f \t\t Relative= %.5f \n', yr - yf, (yr - yf)/yr  )

%%
% Optimization loop

% for i=1:10
    % Rates
    Giu = squeeze(sum(abs(Hiu).^2));
    Riub = Bu*log2( 1 + ( piu_i.*Giu/Pnu ) );
    Ruh  = Bh*log2( 1 + ( puk_i(1).*(max(svd(Huh))^2)/Pnh ) );
    Rus  = Bs*log2( 1 + ( puk_i(2).*(max(svd(Hus))^2)/Pns ) );

    % Objective Function Constants
    [chi_p, chi_R, chi_i, uph_b, uph_p, uph_R, ups_b, ups_p, ups_R] = get_it_consts(piu_i, puk_i, bu_i, F, Riub, Ruh, Rus, epe, ept, kapi, etau, ru, rs, Ti);

    % Delay Constraint Constants
    [nei, chi_p_t, chi_R_t, chi_i_t, uph_b_t, uph_bi_t, uph_R_t, ups_b_t, ups_bi_t, ups_R_t] = get_it_delconsts(piu_i, bu_i, F, Riub, Ruh, Rus, ept, ru, rs, Ti);
    
    % Optimization problem
    
    cvx_begin
        variables bx(size(bu_i)) pix(size(piu_i)) pux(size(puk_i)) piux(1)
        
        % Objective function
            % Rates
            Riubx = log( 1 + ( pix.*Giu/Pnu ) )/log(2);
            Ruhx  = Bh*log( 1 + ( pux(1).*(max(svd(Huh))^2)/Pnh ) )/log(2);
            Rusx  = Bs*log( 1 + ( pux(2).*(max(svd(Hus))^2)/Pns ) )/log(2);
        
        yf =    chi_p'*( sum(pix,2) ) - chi_R'*( sum(Riubx,2) ) + ...
            uph_b'*bu(:,1) + puk(1)*sum(uph_p) - Ruhx*sum(uph_R) + ...
            ups_b'*bu(:,2) + puk(2)*sum(ups_p) - Rusx*sum(ups_R) ;
%         Phi_iu = 0;
        
        % Penalty function
        % auki = 10;
        % Gin = (bu_i.^2) - ( 2*bu_i - 1 ).*bx;
        % G = auki*sum(Gin(:));
        
        % Phi = (-sum(sum(Riubx)) - Ruhx - Rusx - G)/1000000;
        Phi = sum(sum(Riubx));
        % Phi = -Riubx1;
        % Phi = -Ruhx - Rusx - G;
        
        maximize Phi
        
        subject to
        
        vec(pix) >= 0;
        % vec(pux) >= 0;
        % piux>= 0;

        vec(pix) <= 10;
        sum(sum(pix)) <=100;
        % pux <= 10;
        % piux <= 10;
        % sum(pux) <= 10;
%         
%         pix >= 1;
%         pux >= 1;
       
    cvx_end
    
% end
    % --------------------------------------------------------------

    cvx_solver sedumi

    cvx_begin
        variables pix(size(piu_i))
        
        Riubx = Bu*log( 1 + ( pix.*Giu/Pnu ) )/log(2);

        Phi = -(1/max([Bu,Bh,Bs]))*sum(sum(Riubx));
        
        minimize Phi
        
        subject to
        
        vec(pix) >= 0;

        % vec(pix) <= 10;
        sum(vec(pix)) <=10000;
       
    cvx_end
    
    pix2 = zeros(size(pix));
    pix2(Giu == max(Giu(:))) = 10000;

    Riubx2 = Bu*log( 1 + ( pix2.*Giu/Pnu ) )/log(2);

    -sum(sum(Riubx))
    -sum(sum(Riubx2))
    
    % --------------------------------------------------------------

    cvx_solver sedumi
    cvx_begin
        variables bx(size(bu_i)) pux(size(puk_i))
        
        % Objective function
            % Rates
            Ruhx  = Bh*log( 1 + ( pux(1).*(max(svd(Huh))^2)/Pnh ) )/log(2);
            Rusx  = Bs*log( 1 + ( pux(2).*(max(svd(Hus))^2)/Pns ) )/log(2);
        
        Phi = -Ruhx - Rusx;
        
        minimize Phi
        
        subject to
        
        pux >= 0;

        sum(pux) <= 10;
       
    cvx_end

% plot(di)
% histogram(di)
% 
% nhis = 1e6;
% mhis = 100e6;
% shis = 40e6;
% x = mhis + shis*randn(1,nhis);
% y = abs(x);
% histogram(y);





% % Visualize beamsteering vectors
% ax = figure;
% for i = 1:I
%     hold off
%     ax = plot3DPatternSystem(A(:,i), sqrt(Mup), ru', ri(:,i)', ri, ax);
%     hold on
%     plot3(ri(1,i), ri(2,i), ri(3,i), 'bo')
%     xlim([ 1.1*min(ri(1,:)), 1.1*max(ri(1,:)) ])
%     ylim([ 1.1*min(ri(2,:)), 1.1*max(ri(2,:)) ])
%     zlim([ 0, ru(3) ])
%     pause(0.1)
% end







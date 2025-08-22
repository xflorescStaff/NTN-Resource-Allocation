clc, clear, close all

%%
B       = 17;       % Number of available channels      % A 20 MHz LTE channel for 1.4 MHz LTE-M IoT channels
Mul     = 16;        % Number of antenna elements in UAV ULA (Now UPA)
Mup     = 256;       % Number of antenna elements in UAV square UPA (sqrt(M) X sqrt(M))
Mh      = 256;       % Number of antenna elements in HAPS
Ms      = 484;      % Number of antenna elements in LEO

% It      = varargin{2};


U       = 16;        % Number of UAVs
It      = B*U;

    rng(2025)
I_v     = spreadInteger(It, U);

% Carrier frequencies
fiu     = 2.1e9;
fua     = 28e9;

% Carrier wavelengths
liu     = 3e8/fiu;
lua     = 3e8/fua;
Dua     = lua;

% Bandwidths
Bu = 1.4e6;     % Bandwidth per Iot-UAV subchannel [Hz]
Bh = 100e6;     % Bandwidth per UAV-HAPS  subchannel [Hz]
Bs = 200e6;     % Bandwidth per UAV-LEO   subchannel [Hz]

% Available resources at nodes
Fi      = 64e6;    % Total computation frequency available at IoT devices [Hz]             % THIS IS THE DEFINITTIVE FACTOR!
Fu      = 1e9;     % Total computation frequency available at UAV [Hz]
Fhu     = 10e9;     % Total computation frequency available at HAPS [Hz]
Fsu     = 2e9;    % Total computation frequency available at LEO [Hz]

Pi      = 0.5;          % Total power available at IoT device in watts [W] (200 mW minimum according to TR 38.811)
Pu      = 3;            % Total power available at UAV [W]

auki = 10;              % Penalty function weight

% Positions of nodes

rh = [0,    0,      20e3]' ;    % Position of HAPS
rs = [0,    0,    500e3]';   	% Position of LEO

%%

% The positions of the UAVs are fixed in a formation like a QAM
% constellation

d_max   = 100e3;    % Ground extension of UAVs
d_z     = 200;

% Possible U values (squares) : [9, 16, 25, 36, 49, 64]

Nud         = sqrt(U);
ux_vec      = linspace(-d_max, d_max, Nud);
uy_vec      = linspace(-d_max, d_max, Nud);

[Ux, Uy]    = meshgrid(ux_vec, uy_vec);
Uz          = d_z*ones( size(Ux(:)) );

ru_v = [ Ux(:)'; Uy(:)'; Uz(:)' ];          % UAV positions

%%
% clc
% fprintf('LEO ----------------------\n');
% gHs = getAntPat_Horn(Dua, lua, rs, ru_v);
% gCs = getAntPat_Cos(1, rs, ru_v);
% fprintf("Horn: \t\t")
% fprintf("%.4f\t", gHs.^2)
% fprintf("\n")
% fprintf("Cosine: \t")
% fprintf("%.4f\t", gCs.^2)
% fprintf("\n")
% 
% fprintf('HAPS ---------------------\n');
% gHh = getAntPat_Horn(Dua, lua, rh, ru_v);
% gCh = getAntPat_Cos(2, rh, ru_v);
% fprintf("Horn: \t\t")
% fprintf("%.4f\t", gHh.^2)
% fprintf("\n")
% fprintf("Cosine: \t")
% fprintf("%.4f\t", gCh.^2)
% fprintf("\n")

%%

tus_v = sqrt(sum((ru_v - rs).^2))/(3e8);      % One way UAV-LEO delay

% Noise
N0          = -174;                             % Noise dBm per Hz
Pnu_dBm      = pow2db(db2pow(N0)*Bu);           % IoT-UAV noise power in dBm
Pnu          = db2pow(Pnu_dBm)*(1e-3);          % IoT-UAV noise power in W
Pnh_dBm      = pow2db(db2pow(N0)*Bh);           % UAV-HAPS noise power in dBm
Pnh          = db2pow(Pnh_dBm)*(1e-3);          % UAV-HAPS noise power in W
Pns_dBm      = pow2db(db2pow(N0)*Bs);           % UAV-LEO noise power in dBm
Pns          = db2pow(Pns_dBm)*(1e-3);          % UAV-LEO noise power in W


Pn_dB       = -109 - 30;        % Noise power in dBW
Pn          = db2pow(Pn_dB);    % Noise power [W]

ri_c = cell(U,1);
A_c = cell(U,1);
Hiu_c = cell(U,1);
Auh_c = cell(U,1);
Huh_c = cell(U,1);
Aus_c = cell(U,1);
Hus_c = cell(U,1);
sys_params_c = cell(U,1);
Ti_c  = cell(U,1);

%%
gs_ap = getAntPat_Horn(Dua, lua, rs, ru_v);
gh_ap = getAntPat_Cos(2, rh, ru_v);
for ic=1:U
    ri_c{ic}        = ( (d_max/(sqrt(U)-1))/4 ) *randn(3,I_v(ic)) + ru_v(:,ic);
    ri_c{ic}(3,:)   = 0;
    
    % Compute IoT (omni) - UAV (UPA) beamsteering vectors
    A_c{ic} = get_as_UPA(ru_v(:,ic), ri_c{ic}, Mul);

    % Computing IoT-UAV Rice channels
    Hiu_c{ic} = get_hiu(ru_v(:,ic), ri_c{ic}, A_c{ic}, fiu, B);          % ALERT! I'm using 

    % Compute UAV-HAPS channels
    Auh_c{ic} = get_as_UH(ru_v(:,ic), rh, Mup, Mh);
    Huh_c{ic} = get_H_UH_AP( ru_v(:,ic), rh, lua, Auh_c{ic}, gh_ap(ic));
    
    % Compute UAV-LEO channels
    Aus_c{ic} = get_as_UH(ru_v(:,ic), rs, Mup, Ms);
    Hus_c{ic} = get_H_UH_AP( ru_v(:,ic), rs, lua, Aus_c{ic}, gs_ap(ic));

    sys_params_c{ic} = struct( ...
            'I',    I_v(ic), ...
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
        % Task size (bits)
    mTask_o = 200e3  ;     % Lower limit of task size (200 Kb)
    mTask_f = 1000e3 ;     % Higher limit of task size (1000 Kb)    
    di = (mTask_f - mTask_o)*rand(1,I_v(ic)) + mTask_o;

    % % Task generation
    %     % Task size (bits)
    % mTask_o = 20e3  ;     % Lower limit of task size (20 Kb)
    % mTask_f = 100e3 ;     % Higher limit of task size (100 Kb)    
    % di = (mTask_f - mTask_o)*rand(1,I_v(ic)) + mTask_o;

        % Cycles/bit
    cTask_o = 5;
    cTask_f = 25;
    ci = (cTask_f - cTask_o)*rand(1,I_v(ic)) + cTask_o;

        % Maximum delay
    % mti = 3e1 ;           % Mean around 30s
    % sti = 1e1 ;           % Std. dev. of 10s
    % ti = abs( mti +  sti*randn(1,I_v(ic)) );

    tTask_o = 10;
    tTask_f = 10;
    ti = (tTask_f - tTask_o)*rand(1,I_v(ic)) + tTask_o;
    
    Ti_c{ic} = [di; ci; ti];      % Tasks in total
end





sys_res_all = struct(...
            'U',    U, ...
            'Fi',   Fi, ...
            'Fu',   Fu, ...
            'Fhu',  Fhu, ...
            'Fsu',  Fsu, ...
            'Pi',   Pi, ...
            'Pu',   Pu, ...
            'Pnu',  Pnu,...
            'Pnh',  Pnh,...
            'Pns',  Pns,...
            'Bu',   Bu,...
            'B',    B);

ept = 0.5;

% if nargin>=5
%     ept = varargin{5};
% else
%     ept = 0.999;
% end


epe = 1 - ept;

kapi = 1e-28;           % Switching capacitance of IoT device i
                            % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems
etau = 1e-4;            % Energy per bit for UAV
                            % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems
                            
e_p = 1e-2;             % Helper variable to avoid divergence


% Get all variable names in the current workspace
vars = who;

% Initialize an empty struct
all_params = struct();

% Loop over each variable and add it to the struct
for i = 1:length(vars)
    var_name = vars{i};
    all_params.(var_name) = eval(var_name);  % Use eval to get the value of the variable
end

rng('default')

%%
figure
hold on
for ic=1:U
    % ri_c{ic} = ( (d_max/(sqrt(U)-1))/4 ) *randn(3,I_v(ic)) + ru_v(:,ic);
    plot3( ri_c{ic}(1,:), ri_c{ic}(2,:), zeros(size(ri_c{ic}(2,:))), 'rx' )
    plot3(ru_v(1,ic), ru_v(2,ic), ru_v(3,ic), 'bo');
end


norm_uh = zeros(1,U);
norm_us = zeros(1,U);
for ic=1:U
    norm_uh(ic) = norm(Huh_c{ic});
    norm_us(ic) = norm(Hus_c{ic});
end

figure
hold on
plot(norm_uh)
plot(norm_us)

%% Visualization of delay tolerance 


% Total number of IoT users: It
% Total computing resources if divided per all IoT users

fii_1 = Fi;
fiu_1 = Fu/round(It/U);
fih_1 = Fhu/It;
fis_1 = Fsu/It;

figure
plot([fii_1, fiu_1, fih_1, fis_1])

fii_1 = Fi;
fiu_1 = Fu/round(It/U);
fih_1 = Fhu/round(It/U);
fis_1 = Fsu/round(It/U);

hold on
plot([fii_1, fiu_1, fih_1, fis_1])

%% Some function testing
clc, clear, close all
all_params = init_problem_NUAV_v2();
structUnrol(all_params);

figure
hold on
for ic=1:U
    % ri_c{ic} = ( (d_max/(sqrt(U)-1))/4 ) *randn(3,I_v(ic)) + ru_v(:,ic);
    plot3( ri_c{ic}(1,:), ri_c{ic}(2,:), zeros(size(ri_c{ic}(2,:))), 'rx' )
    plot3(ru_v(1,ic), ru_v(2,ic), ru_v(3,ic), 'bo');
end

norm_uh = zeros(1,U);
norm_us = zeros(1,U);
for ic=1:U
    norm_uh(ic) = norm(Huh_c{ic});
    norm_us(ic) = norm(Hus_c{ic});
end

norm_iuall = zeros(U, It/U, B);
for uc=1:U
    for ic=1:It/U
        for bc=1:B
            norm_iuall(uc,ic,bc) = norm( Hiu_c{uc}(:,ic,bc) );
        end
    end
end

norm_iu = mean(norm_iuall, [2,3])';

figure
hold on
plot(norm_uh)
plot(norm_us)
plot(norm_iu)
legend('UAV-HAPS','UAV-LEO', 'IoT-UAV (Av.)')
% legend('UAV-HAPS','UAV-LEO')
legend('Location','Best')
title('Channel norm')
grid on

figure
semilogy(norm_uh.^2)
hold on
semilogy(norm_us.^2)
semilogy(norm_iu.^2)
legend('UAV-HAPS','UAV-LEO', 'IoT-UAV (Av.)')
% legend('UAV-HAPS','UAV-LEO')
legend('Location','Best')
title('Channel gain')
grid on

figure
semilogy(norm_uh.^2 ./Pns)
hold on
semilogy(norm_us.^2 ./Pnh)
semilogy(norm_iu.^2 ./Pnu)
legend('UAV-HAPS','UAV-LEO', 'IoT-UAV (Av.)')
legend('Location','Best')
title('Channel gain / Noise power')
grid on

Riu_p = Bu*log2( 1 + 0.1*norm_iu.^2 ./Pnu );
Ruh_p = Bh*log2( 1 +     norm_uh.^2 ./Pnh );
Rus_p = Bs*log2( 1 +     norm_us.^2 ./Pns );


figure
semilogy(Ruh_p/1e6)
hold on
semilogy(Rus_p/1e6)
semilogy(Riu_p/1e6)
legend('UAV-HAPS','UAV-LEO', 'IoT-UAV (Av.)')
legend('Location','Best')
title('Rate [Mbps] (Pi = 100mW, P = 1 W)')
grid on

pi_t = 0.1;

EEiu_p = log2( 1 + pi_t*norm_iu.^2 ./Pnu );
EEuh_p = log2( 1 +     norm_uh.^2 ./Pnh );
EEus_p = log2( 1 +     norm_us.^2 ./Pns );


figure
semilogy(EEuh_p)
hold on
semilogy(EEus_p)
semilogy(EEiu_p)
legend('UAV-HAPS','UAV-LEO', 'IoT-UAV (Av.)')
legend('Location','Best')
title('Spectral Efficiency [bps/Hz] (Pi = 100mW, P = 1 W)')
grid on

% Computation resource initialization comparison

fii_1 = Fi;
fiu_1 = Fu/round(It/U);
fih_1 = Fhu/It;
fis_1 = Fsu/It;

fii_2 = Fi;
fiu_2 = Fu/round(It/U);
fih_2 = Fhu/round(It/U);
fis_2 = Fsu/round(It/U);

fii_3 = Fi;
fiu_3 = Fu;
fih_3 = Fhu;
fis_3 = Fsu;

figure
semilogy([fii_1, fiu_1, fih_1, fis_1]/1e6, '-*')
hold on
semilogy([fii_2, fiu_2, fih_2, fis_2]/1e6, '-*')
semilogy([fii_3, fiu_3, fih_3, fis_3]/1e6, '-*')
set(gca,'xtick',[1:4],'xticklabel',["IoT Resources", "UAV Resources", "HAPS Resources", "UAV Resources"])
ylabel('Available computing resources per task [MHz]')
legend('Over all IoTs','Over all UAVs', 'All available')
legend('Location','Best')
title('Resources per IoT node (initialized)')
grid on


%% Delay and Energy comparisons
close all
% I want to know how the delays are compared, which includes also the
% propagation delay

di_vec = [1e3, 10e3, 100e3, 1e6, 10e6, 100e6];      % Payload size

figure
tiledlayout('flow')
for di_p = di_vec
    
    tii_p = ones(1,U)*                  di_p./fii_2;
    % tii_p = ones(1,U)*                  di_p./(240e6);
    tiu_p = di_p./Riu_p               + di_p./fiu_2;
    tih_p = di_p./Riu_p + di_p./Ruh_p + di_p./fih_2;
    tis_p = di_p./Riu_p + di_p./Rus_p + di_p./fis_2 + tus_v;
    
    % figure
    nexttile
    hold on
    plot(tii_p)
    plot(tiu_p)
    plot(tih_p)
    plot(tis_p)
    title(['di = ' num2str(di_p/1000), ' Kb'])
    legend('At IoT','At UAV','At HAPS','At LEO')
    grid on
    % pause()
end

% Energy consumption
figure
tiledlayout('flow')
for di_p = di_vec
    
    % tii_p = ones(1,U)*                            (kapi*1e5)*di_p.*(fii_2*2)^2;
    eii_p = ones(1,U)*                            (kapi)*di_p.*(240e6)^2;
    % tiu_p = 0.1*(di_p./Riu_p)                   + etau*di_p;
    eiu_p = pi_t*(di_p./Riu_p)                   + (1e-9)*di_p;
    eih_p = pi_t*(di_p./Riu_p) ;
    eis_p = pi_t*(di_p./Riu_p) ;
    
    % figure
    nexttile
    hold on
    plot(eii_p)
    plot(eiu_p)
    plot(eih_p)
    plot(eis_p)
    title(['di = ' num2str(di_p/1000), ' Kb'])
    legend('At IoT','At UAV','At HAPS','At LEO')
    grid on
    % pause()
end

% eii =                         kapi*di'.*ci'.*(F(:,1).^2);
% eiu = bu(:,1).*(   etau*di' - kapi*di'.*ci'.*(F(:,1).^2) + di'.*pix.*Riub_inv );
% eih = bu(:,2).*( - etau*di'                              + di'.*puks(1)*Ruh_inv );
% eis = bu(:,3).*( - etau*di'                              + di'.*puks(2)*Rus_inv );

% The thing is the fol, 



%% Delay and Energy comparisons (with priority weights)
close all
% I want to know how the delays are compared, which includes also the
% propagation delay

omi_vec = [1, 1e2, 1e3, 1e4, 1e5, 1e6];

di_p = 10e3;                % Payload size

figure
tiledlayout('flow')
for omi_i = omi_vec
    
    tii_p = omi_i*(ones(1,U)*                  di_p./fii_2);
    % tii_p = ones(1,U)*                  di_p./(240e6);
    tiu_p = di_p./Riu_p               + omu*(di_p./fiu_2);
    tih_p = di_p./Riu_p + di_p./Ruh_p + omh*(di_p./fih_2);
    tis_p = di_p./Riu_p + di_p./Rus_p + oms*(di_p./fis_2) + tus_v;
    
    % figure
    nexttile
    hold on
    plot(tii_p)
    plot(tiu_p)
    plot(tih_p)
    plot(tis_p)
    title(['omi = ' num2str(omi_i)])
    legend('At IoT','At UAV','At HAPS','At LEO')
    grid on
    % pause()
end

% Energy consumption
figure
tiledlayout('flow')
for omi_i = omi_vec
    
    
    
    % tiu_p = 0.1*(di_p./Riu_p)                   + etau*di_p;
    % eiu_p = omi*( pi_t*(di_p./Riu_p)                   + (1e-9)*di_p );

    % eii_p = omi*( ones(1,U)*                            (kapi)*di_p.*(240e6)^2 );
    eii_p = omi_i*( ones(1,U)*                             (kapi)*di_p.*(fii_2)^2 );
    eiu_p = omu*( pi_t*(di_p./Riu_p)                   + (etau)*di_p );
    eih_p = omh*( pi_t*(di_p./Riu_p) );
    eis_p = oms*( pi_t*(di_p./Riu_p) );
    
    % figure
    nexttile
    hold on
    plot(eii_p)
    plot(eiu_p)
    plot(eih_p)
    plot(eis_p)
    title(['omi = ' num2str(omi_i)])
    legend('At IoT','At UAV','At HAPS','At LEO')
    grid on
    % pause()
end



%% A2G calculations 
% Model for a and b from "Optimal LAP Altitude for Maximum Coverage"
% Parameters from ""Optimal LAP Altitude for Maximum Coverage"" or from ITU-R P.1410
clc, clear, close all

ca = [9.34e-1, 1.97e-2, -1.24e-4, 2.73e-7 ;
      2.3e-1, 2.44e-3, -3.34e-6, 0;
      -2.25e-3, 6.58e-6, 0, 0
      1.86e-5, 0, 0, 0]';

cb = [1.17e0, -5.79e-3, 1.73e-5, -2e-8 ;
      -7.56e-2, 1.81e-4, -2.02e-7, 0;
      1.98e-3, -1.65e-6, 0, 0
      -1.78e-5, 0, 0, 0]';


alp = [0.1, 0.3, 0.5, 0.5];
bet = [750, 500, 300, 300];
gam = [8, 15, 20, 50];

k = 2;

k_vec = 1:4;
a_vec = zeros(1,4);
b_vec = zeros(1,4);

for k=k_vec

    a = 0;
    for j=1:4
        for i=1:4-j + 1 
            % ca(i,j)
            a = a + ca(i,j)*( (alp(k)*bet(k) )^(i-1))*(gam(k)^(j-1));
        end
    end
    a_vec(k) = a;

    b = 0;
    for j=1:4
        for i=1:4-j + 1
            % cb(i,j)
            b = b + cb(i,j)*((alp(k)*bet(k))^(i-1))*(gam(k)^(j-1));
        end
    end
    b_vec(k) = b;
end

ang = linspace(0,90,1000);

figure
hold on
for k=1:4
    a = a_vec(k);
    b = b_vec(k);
    p = 1./( 1 + a*exp( -b*(ang - a) ) );
    
    plot(ang, p)

end

a_vec
b_vec


%%
close all
x = linspace(1e-6, 1e-5, 1000);

fx = x - kapi*(fii_2^2)*Bu*   log2( 1 + x*mean(norm_iu.^2) ./Pnu );

plot(x, fx)



%% Test of Computation Resource Partitions
clc, clear, close all
rng('default')

def_pars        = { 25, 17*25, {64e6, 1e9, 10e9, 1e9}, 1, {1e3,   1,   1,   1}, {10e3, 100e3}, {5, 25}, {1, 1},  80e3, 200 };
all_params      = init_problem_NUAV_v2(def_pars{:});

structUnrol(all_params);

% UAV Computation Resource Partitioning
[Fhu_vec_1, Fsu_vec_1, ~, ~] =  part_F(sys_res_all, sys_params_c, Ti_c, 1); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform, 4: no partition)
[Fhu_vec_2, Fsu_vec_2, ~, ~] =  part_F(sys_res_all, sys_params_c, Ti_c, 2); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform, 4: no partition)
[Fhu_vec_3, Fsu_vec_3, ~, ~] =  part_F(sys_res_all, sys_params_c, Ti_c, 3); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform, 4: no partition)
[Fhu_vec_4, Fsu_vec_4, ~, ~] =  part_F(sys_res_all, sys_params_c, Ti_c, 4); % Last variable is type of partitioning (1: optimality-based, 2: total cycles-based, 3: uniform, 4: no partition)


figure
hold on
plot(ones(1,U)*Fi,'k-', 'DisplayName','IoT', 'LineWidth',1.5)
plot(ones(1,U)*Fu,'k-.', 'DisplayName','UAV', 'LineWidth',1.5)
plot(Fhu_vec_1, 'r-', 'DisplayName', 'HAPS (Opt)')
plot(Fsu_vec_1, 'r-.', 'DisplayName', 'LEO (Opt)')
plot(Fhu_vec_2, 'b-', 'DisplayName', 'HAPS (Cycles)')
plot(Fsu_vec_2, 'b-.', 'DisplayName', 'LEO (Cycles)')
plot(Fhu_vec_3, 'm-', 'DisplayName', 'HAPS (Unif)')
plot(Fsu_vec_3, 'm-.', 'DisplayName', 'LEO (Unif)')
plot(Fhu_vec_4, 'g-', 'DisplayName', 'HAPS (All)')
plot(Fsu_vec_4, 'g-.', 'DisplayName', 'LEO (All)')
legend('show')


%%
clc, clear, close all
et = 0:0.0001:1;
ep = 1 - et;

fmini = all_params.di(1)*all_params.ci(1)./all_params.ti(1);
fmaxi = all_params.Fi;
foi = (et./(2*ep*all_params.ti(1)*all_params.kapi)).^(1/3);

plot(et,foi)
hold on
yline(fmini)
yline(fmaxi)

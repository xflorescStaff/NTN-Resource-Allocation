%%
clc, clear, close all

x =0:1e-5:10;

f1 = log2(1 + x);
f2 = (1/log(2))*(x./(1+x));

figure
hold on
plot(x,f1, '-.')
plot(x,f2, '-.')

%%
clc, clear, close all

x =0:1e-5:10;

f1 = x./log2(1 + x);

plot(x,f1)

%%
clc, clear, close all
di = 10e6;

di_dB = linspace(10,100,80);
di = db2pow(di_dB);

ci = 100;
ti = 30;

kapi = 1e-27;
etau = 1e-9;

fi = (di*ci/ti).^2 * kapi *ci;

plot(di, fi)

%% 
clc, clear, close all
di = 10e6;
ci = 100;
ti = 30;

kapi = 1e-27;
etau = 1e-9;

f1 = (di*ci/ti).^2 * kapi *ci;

gam_dB = linspace(10,100,80);
gam = db2pow(gam_dB);

Bu = 1.4e6;
Bu = 1.4e9;

f2 = (di./ti).*(1./gam).*( 2.^( (1/Bu)*(di/ti) ) - 1);

fi = f1 - f2;

semilogx(gam,fi)



%% 
clc, clear, close all

figure
yline(0)
hold on

for di = [1e2, 1e3, 1e4, 1e5, 1e6, 1e7]

    % di = 10e6;
    ci = 100;
    ti = 30;
    
    kapi = 1e-27;
    etau = 1e-9;
    
    f1 = (di*ci/ti).^2 * kapi *ci;
    
    gam = 1e4;
    
    Bu_dB = linspace(60,200,1e3);
    Bu = db2pow(Bu_dB);
    
    
    f2 = (di./ti).*(1./gam).*( 2.^( (1./Bu)*(di/ti) ) - 1);
    
    fi = f1 - f2;
    
    semilogx(Bu,fi, '-o', 'DisplayName',['di = ', num2str(di)])

end
set(gca, 'XScale', 'log')
legend('show')
xlabel('Bu')



%% 
clc, clear, close all

figure
yline(0)
hold on

for gam = [1e0, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7]

    di = 10e6;
    ci = 100;
    ti = 30;
    
    kapi = 1e-27;
    etau = 1e-9;
    
    f1 = (di*ci/ti).^2 * kapi *ci;
    
    % gam = 1e4;
    
    Bu_dB = linspace(60,200,1e3);
    Bu = db2pow(Bu_dB);
    
    
    f2 = (di./ti).*(1./gam).*( 2.^( (1./Bu)*(di/ti) ) - 1);
    
    fi = f1 - f2;
    
    semilogx(Bu,fi, '-o', 'DisplayName',['gam = ', num2str(gam)])

end
set(gca, 'XScale', 'log')
legend('show')
xlabel('Bu')


%% 
clc, clear, close all

figure
yline(0)
hold on

    di = 10e6;
    % ci = 100;
    ti = 30;
    
    kapi = 1e-27;
    etau = 1e-9;
    

    gam = 1e4;

    Bu = 1.4e6;
    
    ci_dB = linspace(0,200,1e3);
    ci = db2pow(ci_dB);


    f1 = ((di*ci/ti).^2) .* kapi .*ci;
    
    
    
    
    f2 = (di./ti).*(1./gam).*( 2.^( (1./Bu)*(di/ti) ) - 1);
    
    fi = f1 - f2;
    
    semilogx(ci,fi, '-')

set(gca, 'XScale', 'log')
% legend('show')
xlabel('ci')


%% 
clc, clear, close all

figure
yline(0)
hold on

for ti = [1, 10, 100, 1000, 10000]

    di = 10e6;
    % ci = 100;
    % ti = 30;

    gam = 1e2;
    
    Bu = 1.4e6;

    ci_dB = linspace(0,80,1e3);
    ci = db2pow(ci_dB);
    
    kapi = 1e-27;
    etau = 1e-9;
    
    f1 = (di*ci./ti).^2 * kapi .*ci;
    
    

    
    
    f2 = (di./ti).*(1./gam).*( 2.^( (1./Bu)*(di./ti) ) - 1);
    
    fi = f1 - f2;
    
    semilogx(ci,fi, '-o', 'DisplayName',['ti = ', num2str(ti)])
    ti

end
set(gca, 'XScale', 'log')
legend('show')
xlabel('ci')


%% 
clc, clear, close all

figure
yline(0)
hold on

    di = 10e6;
    % ci = 100;
    ti = 30;
    
    kapi = 1e-27;
    etau = 1e-9;
    

    gam = 1e4;
    gam = 2e6;

    Bu = 200e6;
    Bu = 1.4e6;
    
    ci_dB = linspace(0,20,1e3);
    ci = db2pow(ci_dB);


    f1 = ((di*ci/ti).^2) .* kapi .*ci;
    
    % f2 = (di./ti).*(1./gam).*( 2.^( (1./Bu)*(di/ti) ) - 1 );
    f2 = (ti./di).*(1./gam).*( 2.^( (1./Bu)*(di/ti) ) - 1 );
    
    fi = f1 - f2;
    
    semilogx(ci,fi, '-')

set(gca, 'XScale', 'log')
% legend('show')
xlabel('ci')

%% 
clc, clear, close all

figure
hold on

    di      = 10e6;
    ti      = 30;
    
    kapi    = 1e-27;
    gam     = 2e6;
    Bu      = 1.4e6;

    % ci_dB   = linspace(0,20,1e3);
    % ci      = db2pow(ci_dB);
    ci = 0.01:0.001:30;

    f1 = ((di*ci/ti).^2) .* kapi .*ci;
    f2 = (ti./di).*(1./gam).*( 2.^( (1./Bu)*(di/ti) ) - 1 );
    
    fi = f1 - f2;

   [vx, ix] = min(abs(fi));

plot(ci,f1, '-', 'DisplayName', 'Computation', 'Color', 'blue', 'LineWidth', 2)
yline(f2, '-', 'DisplayName', 'Transmission', 'Color', 'red', 'LineWidth', 2)
xline( ci(ix), '-', 'DisplayName', ['Threshold = ', num2str(ci(ix))], 'Color', 'k', 'LineWidth', 2 )
grid on
% set(gca, 'XScale', 'log')
legend('show')
xlabel('ci')

%% UAV Power Init tests

%%
gams = (max(svd(Hus))^2)/Pns;
gamh = (max(svd(Huh))^2)/Pnh;

gam1 = (gamh*Bh)/(gams*Bs);
gam2 = (gams*Bs)/(gamh*Bh);


ph1 = Pu/(gam1+1);
ps1 = Pu - ph1;

ps2 = Pu/(gam2+1);
ph2 = Pu - ps2;


phs = Pu - ps;

psh = Pu - ph;


Ruh1 = Bh*log2( 1 + gamh*ph1);
Rus1 = Bs*log2( 1 + gams*ps1);

Ruh2 = Bh*log2( 1 + gamh*ph2);
Rus2 = Bs*log2( 1 + gams*ps2);

if abs(Ruh1 - Rus1) < abs(Ruh2 - Rus2)
    puh = ph1;
    pus = ps1;
else
    puh = ph2;
    pus = ps2;
end

puh
pus

%%
gams = (max(svd(Hus))^2)/Pns;
gamh = (max(svd(Huh))^2)/Pnh;
di = Ti(1,:);

b = sum(di)/(2*tus);

pmin = 0;
pmax = Pu;

for n=1:20

    p = (pmin+pmax)/2;
    Ruh = Bh*log2( 1 + gamh*p );
    Rus = Bs*log2( 1 + gams*(Pu - p) );

    f1 = 1/Ruh;
    f2 = 1/Rus + 1/b;
    % f2 = 1/Rus;
    
    if f1 < f2
        pmax = p;
    else
        pmin = p;
    end

end

puh = p
pus = Pu - p

%%
fi = 64e6;
di = 10e6;
ci = 100;

ti = di.*ci./fi

%% tests for cosine HAPS pattern


x_v = -80000:50:80000;
y_v = -80000:50:80000;

[X,Y] = meshgrid(x_v, y_v);
Z = 120*ones(size(X));

ru_v = [X(:), Y(:), Z(:)]';

gh_ap = getAntPat_Cos(2, rh, ru_v);

plot(gh_ap)


R = reshape(gh_ap, size(X));

surf(X,Y,R,'EdgeColor','none')
set(gca, 'ZScale', 'log')

%%
U = 16;
Nud = sqrt(U);

d_max_v = linspace(1e2, 500e3, 100);

Nd = size(d_max_v,2);

gh_vec = zeros(U,Nd);
gs_vec = zeros(U,Nd);

for idm = 1:Nd
    fprintf('idm = %d / %d \n', idm, Nd);
    d_max = d_max_v(idm);
    ux_vec      = linspace(-d_max, d_max, Nud);     
    uy_vec      = linspace(-d_max, d_max, Nud);     
    
    [Ux, Uy]    = meshgrid(ux_vec, uy_vec);         % Grid of UAVs
    Uz          = d_z*ones( size(Ux(:)) );
    
    ru_v = [ Ux(:)'; Uy(:)'; Uz(:)' ];              % UAV positions
    
    gs_ap = getAntPat_Horn(Dua, lua, rs, ru_v);
    gh_ap = getAntPat_Cos(2, rh, ru_v);
    for ic=1:U
        % Compute UAV-HAPS channels
        Auh_c = get_as_UH(ru_v(:,ic), rh, Mup, Mh);
        Huh_c = get_H_UH_AP( ru_v(:,ic), rh, lua, Auh_c, gh_ap(ic));

        gh_vec(ic,idm) = (max(svd(Huh_c))^2);
        
        % Compute UAV-LEO channels
        Aus_c = get_as_UH(ru_v(:,ic), rs, Mup, Ms);
        Hus_c = get_H_UH_AP( ru_v(:,ic), rs, lua, Aus_c, gs_ap(ic));

        gs_vec(ic,idm) = (max(svd(Hus_c))^2);
    end

end


%%
figure
hold on
plot(d_max_v, gh_vec', '--', 'LineWidth',2)
plot(d_max_v, gs_vec', '-' , 'LineWidth',2)
plot(NaN, NaN, 'k-', 'DisplayName', 'UAV-LEO')
plot(NaN, NaN, '--', 'DisplayName', 'UAV-HAPS')
set(gca, 'YScale', 'log')
xlabel('d_{max}')
ylabel('Channel Gain')
grid on

figure
hold on
plot(d_max_v, gh_vec'/Pnh, '--', 'LineWidth',2)
plot(d_max_v, gs_vec'/Pns, '-' , 'LineWidth',2)
plot(NaN, NaN, 'k-', 'DisplayName', 'UAV-LEO')
plot(NaN, NaN, '--', 'DisplayName', 'UAV-HAPS')
set(gca, 'YScale', 'log')
xlabel('d_{max}')
ylabel('Channel Gain / Noise')
grid on
% legend('show')


%%

%% IoT Maximum Distances - Delay
clc, clear, close all
rng('default')

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 1;

lab = 'cent_res_d-max';
fil = 'new_et_vfx00';
% fil = 'nu_uav0_ee_vfx00';

name_disp = 'Maximum Ground Span';
lege_disp = '$d_{\mathrm{max}}$';
unit_disp = 'm';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

% yVar = linspace(1e2, 1000e3, 40);
% yVar = linspace(1e2, 500e3, 10);
yVar = [1e2, 1.5e5, 4e5];
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 0, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  yVar(iVar), 120, 1 };

    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        buss = sum(cat(1,opti_vars_v.bu{:}));
        fprintf('\nDelay = %3f\t To HAPS: %d \t To LEO: %d\n', sum(cat(1,eval_vars_v.delay_c{end}{:})), buss(2), buss(3));
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

% save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");


%%
%%
%% Task Density - ci - Energy
clc, clear, close all
rng('default')

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 0;

lab = 'cent_res_C-task';
fil = 'nu_uav0_ee_vfx00';
fil = 'new_ee_vfx00';
fil = 'new_ee_vfx01';

name_disp = 'Task Density';
lege_disp = '$c_{i}$';
unit_disp = 'cycles/bit';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

% yVar = 1:20;
yVar = 1:0.1:20;
yVar = 1:1:100;
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

% opal = [5 10 15 25];   % Indicator of options considered
opal = [5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

% for iVar = 1:nVar
for iVar = nVar:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {yVar(iVar), yVar(iVar)}, {30, 30},  80e3, 120, 1 };
    

    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

% save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");
%%
%% IoT Resources - F-IoT - Energy
clc, clear, close all
rng('default')

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
et_var = 0;

lab = 'cent_res_F-iot';
fil = 'new_ee_vfx00';

name_disp = 'IoT Computing Resources';
lege_disp = '$f_{\mathrm{IoT}}$';
unit_disp = 'Hz';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(30,120,40);
% yVar_dB = linspace(30,120,10);
yVar = 10.^(yVar_dB/10);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

% for iVar = 1:nVar
for iVar = 20:20
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    % def_pars        = { 16, 14*16, {yVar(iVar), 1e9, 10e9, 1e9}, 1, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    def_pars        = { 16, 14*16, {yVar(iVar), 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        % all_params_case                 = all_params_v{ optc( opal(n_) ) };                 % Dictated by the ex. delay mods
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

% save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");


%% Priority - e_{t}
clc, clear, close all
rng('default')

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;

lab = 'cent_res_R-rat';
fil = 'new_ea_vfx00';
fil = 'new_ea_vfx01T_00';
% fil = 'nu_uav01_ea_vfx00';

name_disp = 'Priority';
lege_disp = '$\varepsilon_{\tau}$';
unit_disp = ' ';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(-50,-30,80);
yVar_dB = linspace(-80,00,80);
yVar = 10.^(yVar_dB/10);
nVar = size(yVar,2);

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 44:45
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, yVar(iVar), {1,   1,   1,   1}, {10e6, 10e6}, {100, 100}, {30, 30},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

% save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");
%%

ept_v_dB = linspace(-50,-30,80);
ept_v = 10.^(ept_v_dB/10);
Nv = size(ept_v,2);

tot_bu = zeros(Nv,3);

for i=1:Nv
    ept = ept_v(i);
    epe = 1-ept;
    
    [bu_min, rho_min, F_min, Phi_eac_vec, ti_eac_vec, ei_eac_vec] = greedy_solve_cent_robust(piuloc_v, puks_v, Riub_v, Ruh_v, ...
                                                     Rus_v, B, F_v, Fu, Fhu, Fsu, I_v, ept, epe, etau, kapi, tus_v, Ti_c, all_params, alc_all);
    
    tot_bu(i,:) = sum(cat(1,bu_min{:}));
end

% %%
%% TESTING - Task Size - di - Delay
clc, clear, close all
rng('default')

global deltF;
deltF = 0;

global etu                          % 0 -> no energy considered at UAV; 1 -> energy considered at UAV
etu = 0;
% et_var = 1e-8;
et_var = 0;

lab = 'new_res_S-task';
fil_pre = '_nodes_';
fil_mid = 'et';
fil_pos = '_nonfair_';
fil_ver = 'vfx00_TEST2';
fil = [fil_pre, fil_mid, fil_pos, fil_ver];

name_disp = 'Task Size';
lege_disp = '$d_{i}$';
unit_disp = 'bits';

% Check if the folder exists, and if not, create it
if ~exist(['./results/',lab], 'dir')
    mkdir(['./results/',lab]);
end

global debug_
debug_ = 0;

yVar_dB = linspace(10,90,40);
yVar = 10.^(yVar_dB/10);

nVar = size(yVar,2);

% %%

[inds_struct, strs_struct] = prep_Modes();
structUnrol(inds_struct);
structUnrol(strs_struct);

opal = [5 30 35 40 25];   % Indicator of options considered

N_ = size(opal,2);

del_all_V_all       = cell(N_,1);
ene_all_V_all       = cell(N_,1);
phi_all_V_all       = cell(N_,1);
buu_all_V_all       = cell(N_,1);
tic_all_V_all       = cell(N_,1);

del_all_V_all(:)    = {cell(nVar,1)};
ene_all_V_all(:)    = {cell(nVar,1)};
phi_all_V_all(:)    = {cell(nVar,1)};
buu_all_V_all(:)    = {cell(nVar,1)};
tic_all_V_all(:)    = {cell(nVar,1)};

del_V_all       = cell(N_,1);
ene_V_all       = cell(N_,1);
phi_V_all       = cell(N_,1);

for n_ = 1:N_
    if opts(opal(n_)) == 0
        del_V_all(n_)  = {cell(nVar,1)};
        ene_V_all(n_)  = {cell(nVar,1)};
        phi_V_all(n_)  = {cell(nVar,1)};
    else
        del_V_all(n_)  = {zeros(1,nVar)};
        ene_V_all(n_)  = {zeros(1,nVar)};
        phi_V_all(n_)  = {zeros(1,nVar)};
    end
end

del_op_all     = cell(nVar,1);

fprintf('***%s***\n\n', name_disp);

for iVar = 1:nVar
% for iVar = nVar-5:nVar
    fprintf('#%02d\t =>\t %s = %10.2e %s\n', iVar, lege_disp, yVar(iVar),unit_disp);
    
    def_pars        = { 16, 14*16, {64e6, 1e9, 10e9, 1e9}, et_var, {1,   1,   1,   1}, {yVar(iVar), yVar(iVar)}, {100, 100}, {3600, 3600},  80e3, 120, 1 };
    
    all_params      = init_problem_NUAV_v3(def_pars{:});
    [del_op_all{iVar}.t_op, del_op_all{iVar}.i_op, del_op_all{iVar}.top_all, del_op_all{iVar}.nop_all, del_op_all{iVar}.t_op_v ] = get_t_op(all_params);
    all_params_v    = adjust_delay_M(all_params, del_op_all{iVar}, opal, inds_struct);
    
    for n_ = 1:N_
    % for n_ = 5
        fprintf('\t %s (%s) - %s...', str_cases{strc(opal(n_))},str_adapt{mods(opal(n_))+1} , str_modes{strm(opal(n_))});
        all_params_case                 = all_params_v{ n_ };                 % Dictated by the ex. delay mods
        all_params_case                 = adapt_params(all_params_case, strc(opal(n_)) );
        all_params_case.alg_adaptive    = mods( opal( n_ ) );

        [eval_vars_v, opti_vars_v, all_params_all]      = solve_all_modes(all_params_case, opts(opal(n_))) ;
        
        % sum(cat(1,eval_vars_v.energ_c{end}{:}))

        [del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}]    = save_vars_modes(  ...
                                del_V_all{n_}, ene_V_all{n_}, phi_V_all{n_}, ...
                                del_all_V_all{n_}, ene_all_V_all{n_}, phi_all_V_all{n_}, buu_all_V_all{n_}, tic_all_V_all{n_}, ...
                                eval_vars_v, opti_vars_v, all_params_case, iVar, opts(opal(n_)));

        fprintf(' %s\n', str_done{strm(opal(n_))})
    end
end

allVars = who;
excludeVars = { 'all_params', 'all_params_all', 'all_params_v', 'all_params_case'};
varsToSave = setdiff(allVars, excludeVars);

save(['./results/', lab, '/', lab,fil, '.mat'], varsToSave{:})
msgbox("Computation Done!");
%%
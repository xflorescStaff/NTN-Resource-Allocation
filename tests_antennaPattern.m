%%
clc, clear, close all

nNum = 1000;

s = linspace(-pi/2,pi/2,nNum);

u = pi*8.*(sin(s));

f = besselj(1,u)./(2*u) + 36*besselj(3,u)./(u.^3);

figure
hold on
plot(s,f.^2)
% plot(s,f)
yline(0.5)


% h_v

% hpbw_rad = (sum(f.^2 > 0.5)/nNum)*pi;
hpbw_rad = (sum(f > 0.5)/nNum)*pi;

nH = 10000;
h_v = linspace(0,500e3,nH);

% h = 20e3;
% th = 0.11;
d_v = 2*h_v*tan(hpbw_rad/2);

figure
hold on
plot(h_v, d_v)
xline(100)
xline(20e3)
xline(500e3)


%% 3GPP TR 38.811 SAT pattern test (Reflector antenna with circular pattern)
clc, clear, close all

f       = 30e9;
c       = 3e8;
lam     = c/f;
k       = 2*pi*f/c;
a       = 10*lam;

ang_v   = linspace(-pi/2,pi/2,1000);

f = 4*abs( besselj(1,k*a*ang_v)./(k*a*ang_v) ).^2;
f_dB = 10*log10(f);

figure
plot(ang_v*180/pi,f)

figure
semilogy(ang_v*180/pi,f)

figure
plot(ang_v*180/pi,f_dB)

%% 3GPP TR 38.901 BS pattern test for HAPS (Rectangular planar array)
clc, clear, close all

the3 = 65;
phi3 = 65;
slav = 30;
amax = 30;

th_v = linspace(0, 180, 1000);
ph_v = linspace(-180, 180, 1000);

Ath = -min( 12*( (th_v - 90)/the3 ).^2, slav );
Aph = -min( 12*( ph_v/the3 ).^2, slav );

[X,Y] = meshgrid(Ath, Aph);

A = -min( -( X + Y ), amax );

% plot(ph_v, Aph)

figure
surf(th_v, ph_v, A)
daspect([1 1 0.01])
shading interp





%%
%% Bessel-based adjustable function
clc, clear, close all

nNum = 10000;

s_a = linspace(-pi/2,pi/2,nNum);    % Angles


a_vec = 0.01:0.1:10;
a_vec = 1;

a_N = size(a_vec,2);

figure
for i = 1:a_N
    % a = 1.5;                            % Taper
    a = a_vec(i);                            % Taper
    
    s = s_a*a;
    
    u = pi*8.*(sin(s));
    f = besselj(1,u)./(2*u) + 36*besselj(3,u)./(u.^3);
    
    hpbw = min(s_a( (f.^2 < 0.5) & (s_a > 0) ));
    
    
    % hold on
    plot(s_a*180/pi,f.^2)
    hold on
    yline(0.5)
    if ~isempty(hpbw)
        xline(hpbw*180/pi)
        xline(-hpbw*180/pi)
    end    
    hold off
    xlim([min(s_a*180/pi), max(s_a*180/pi)])
    title(['i = ', num2str(a), '  HPBW = ', num2str(2*hpbw*180/pi), ' deg'])
    pause(0.1)

    

    % pause()
end


%% Antenna Pattern according to
% A Spectrum- and Power-Efficient EHF Mobile Satellite System to be Integrated with Terrestrial Cellular Systems 
% Matches previous

clc, clear, close all


nNum = 10000;
s_a = linspace(-pi/2,pi/2,nNum);    % Angles
s = s_a;
u = pi*8.*(sin(s));
p = 2;
T = 9/10;

f0 = (p+1)*(1-T)/( (p+1)*(1-T) + T );
f1 = 2*besselj(1,u)./u;
f2 = (2^(p+1))*factorial(p)*( T/(1-T) )*( besselj(p+1,u)./(u.^(p+1)) );

f = f0.*( f1 + f2 );

hpbw = min(s_a( (f.^2 < 0.5) & (s_a > 0) ));


% hold on
plot(s_a*180/pi,f.^2)
hold on
yline(0.5)
if ~isempty(hpbw)
    xline(hpbw*180/pi)
    xline(-hpbw*180/pi)
end    
hold off
xlim([min(s_a*180/pi), max(s_a*180/pi)])
title(['  HPBW = ', num2str(2*hpbw*180/pi), ' deg'])


%% Antenna Pattern tests according to
% A Spectrum- and Power-Efficient EHF Mobile Satellite System to be Integrated with Terrestrial Cellular Systems 

clc, clear, close all


nNum = 10000;
s_a = linspace(-pi/2,pi/2,nNum);    % Angles
s = s_a;
u = pi*4.*(sin(s));
p = 2;
T = 9/10;

f0 = (p+1)*(1-T)/( (p+1)*(1-T) + T );
f1 = 2*besselj(1,u)./u;
f2 = (2^(p+1))*factorial(p)*( T/(1-T) )*( besselj(p+1,u)./(u.^(p+1)) );

f = f0.*( f1 + f2 );

hpbw = min(s_a( (f.^2 < 0.5) & (s_a > 0) ));


% hold on
plot(s_a*180/pi,f.^2)
hold on
yline(0.5)
if ~isempty(hpbw)
    xline(hpbw*180/pi)
    xline(-hpbw*180/pi)
end    
hold off
xlim([min(s_a*180/pi), max(s_a*180/pi)])
title(['  HPBW = ', num2str(2*hpbw*180/pi), ' deg'])


%% Test of function with ground nodes
clc, clear, close all

all_params = init_problem_NUAV();
structUnrol(all_params);

Nx = 100;
Ny = 100;

xo = -1e5;
xf =  1e5;
yo = -1e5;
yf =  1e5;

x_vo = linspace(xo, xf, Nx);
y_vo = linspace(yo, yf, Ny);

[X,Y] = meshgrid(x_vo, y_vo);

r_rem = [X(:), Y(:), zeros(length(X(:)),1)]';


g = getAntPat(15*liu, liu, rs, r_rem);


G = reshape(g, [Nx,Ny]);

surf(X,Y,G.^2)

%% Cosine pattern 2D
clc, clear, close all

N = 1000;
s = linspace(-pi/2 , pi/2 , N);
s_deg = s*180/pi;

figure
hold on
for n=1:5
    f = cos(s).^n;
    plot(s_deg,f, 'DisplayName',['n = ', num2str(n)])
end
xlim([-90, 90])
legend('show')


figure
hold on
for n=1:5
    f = cos(s).^n;
    plot(s_deg,f.^2, 'DisplayName',['n = ', num2str(n)])
end
xlim([-90, 90])
legend('show')


%% Cosine pattern 3D
clc, clear, close all

N = 100;
s_el = linspace(-pi/2 , pi/2 , N);
s_az = linspace(-pi/2 , pi/2 , N);

[E, A] = meshgrid(s_el, s_az);

n_el = 2;
n_az = 2;

F = (cos(E).^n_el).*(cos(A).^n_az);
F = cos(E).^n_el;

% R = 1;

X = F.*sin(E).*cos(A);
Y = F.*sin(E).*sin(A);
Z = F.*cos(E);

surf(X,Y,Z, 'edgecolor','none')
axis equal

%% Cosine Pattern on Ground
clc, clear, close all

ru = [0, 0, 500];

N = 1000;
x_vec = linspace(-500, 500, N);
y_vec = linspace(-500, 500, N);

[X, Y] = meshgrid(x_vec, y_vec);

R = [X(:), Y(:), zeros(length(X(:)),1)];

r_r = R - ru;

rot = [-1 0 0; 0 1 0; 0 0 -1];

r_rot= r_r*rot;

d = sqrt( sum( r_rot.^2 ,2) );

t_el = acos(r_rot(:,3)./d);
t_az = sign(r_rot(:,2)).*acos(r_rot(:,1)./sqrt( r_rot(:,1).^2 + r_rot(:,2).^2 ) );

% f = (cos(t_el-pi/4).^2).*(cos(t_az).^2);
f = (cos(t_el).^2);

F = reshape(f, [N,N]);

surf(X,Y,F, 'edgecolor','none')


%% Cosine Pattern on Ground (simplified)
clc, clear, close all

r_loc = [0, 0, 500]';

N = 1000;
x_vec = linspace(-500, 500, N);
y_vec = linspace(-500, 500, N);

[X, Y] = meshgrid(x_vec, y_vec);

r_rem = [X(:), Y(:), zeros(length(X(:)),1)]';

dij = sqrt( sum( ( r_loc    - r_rem   ).^2 ) ) ;
zij =  abs( r_loc(3) - r_rem(3,:));
s   = acos(zij./dij);

% r_r = R - ru;
% 
% rot = [-1 0 0; 0 1 0; 0 0 -1];
% 
% r_rot= r_r*rot;
% 
% d = sqrt( sum( r_rot.^2 ,2) );
% 
% t_el = acos(r_rot(:,3)./d);
% t_az = sign(r_rot(:,2)).*acos(r_rot(:,1)./sqrt( r_rot(:,1).^2 + r_rot(:,2).^2 ) );

% f = (cos(t_el-pi/4).^2).*(cos(t_az).^2);
f = (cos(s).^2);

F = reshape(f, [N,N]);

surf(X,Y,F, 'edgecolor','none')





%%
% 
% s_deg = s*180/pi;
% 
% figure
% hold on
% for n=1:5
%     f = cos(s).^n;
%     plot(s_deg,f, 'DisplayName',['n = ', num2str(n)])
% end
% xlim([-90, 90])
% legend('show')
% 
% 
% figure
% hold on
% for n=1:5
%     f = cos(s).^n;
%     plot(s_deg,f.^2, 'DisplayName',['n = ', num2str(n)])
% end
% xlim([-90, 90])
% legend('show')





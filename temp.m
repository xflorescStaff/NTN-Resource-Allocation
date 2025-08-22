clc, clear, close all

p = 0:0.001:5;

a = 2*5;
b = 4*5;

f = a*p - b*sqrt(p);

plot(p,f)

%%
clc, clear, close all

p = 0:0.00000001:1;

a = 1e10;
b = 110;
d = 1e10;

R = log2( 1 + d*p);



f = b*1./R + a*p./R;

plot(p,f)

%%
clc, clear, close all
p = 0:0.01:10;

a = 1000;
b = 110;
d = 5000;

x = 1 + d*p;



f1= log(x);
f2 = (d*b/a -1)./x + 1;

figure
hold on
plot(p,f1)
plot(p,f2)


%%
clc, clear, close all
p = 0:0.01:10;

a = 10;
b = 50;
d = 10;

z = d*b/a;

y1 = 1;
y2 = z;

for i=1:50
    fprintf("y1 = %.2f \t\t y2 = %.2f \n", y1, y2);
    y1 = (z-1)*exp(-y1) + 1;
    y2 = (z-1)*exp(-y2) + 1;
end

%%
clc, clear, close all

a = 1000;
b = 50;
d = 10;

z = d*b/a;

x = 10;

for i = 1:50
    fprintf("i= %d \t x = %.8f \t\t p = %.8f\n",i, x, (x-1)/d);
%     x = exp( (z-1)/x + 1 );
    x = (z - 1 )/(log(x) - 1);

end


%%
clc, clear, close all

a = 10;
b = 110;
d = 1e10;

z = d*b/a;

x = 100;

for i = 1:50
    fprintf("i= %d \t x = %.12f \n",i, x);
%     x = exp( (z-1)/x + 1 );
%     x = (z*1)/(log(x) - 1);
    x = ((z - 1)/(log( 1 + d*x ) - 1) - 1)/d;
    x = max(x, 0);
end

%%
clc, clear, close all
y = 0:0.0001:1;

a = 10;
b = 5;

f = (a*y + b)./(1-y);

plot(y,f)

%%
clc, clear, close all

x = 0.001:0.000001:10;

a = 10;
b = 110;
d = 1e10;
z = d*b/a;


f = ((z*1)./(log( 1 + d*x ) - 1) - 1)/d;

plot(x,f)

xo = 1;

for i = 1:50
    fprintf("i= %d \t x = %.12f \n",i, xo);
%     x = exp( (z-1)/x + 1 );
%     x = (z*1)/(log(x) - 1);
    xo = ((z - 1)/(log( 1 + d*xo ) - 1) - 1)/d;
    xo = max(xo, 0);
end

xline(xo)

%%
clc, clear, close all

x = -5:0.001:5;

f = x - x.^2;

plot(x,f)

%%
clc, clear, close all

p = 0:0.000001:1;

a = 110;
b = 110;
d = 1e10;

R = 10*log2( 1 + d*p);



f = b*1./R + a*p./R;

plot(p,f)

z = d*b/a;
xo = 1;

for i = 1:50
    fprintf("i= %d \t x = %.12f \n",i, xo);
%     x = exp( (z-1)/x + 1 );
%     x = (z*1)/(log(x) - 1);
    xo = ((z - 1)/(log( 1 + d*xo ) - 1) - 1)/d;
    xo = max(xo, 0);
end

xline(xo)

%%
clc, clear, close all

po = 0;
dp = 1e-8;
pf = 4e-5;

p = po:dp:pf;

a = 110;
b = 110;
c = 1e6;
d = 1e4;
e = 100;

R = c*log2( 1 + d*p);



f = a*1./R + b*p./R + e*p;


pi = 1;
nit = 100;

pi_vec = zeros(nit,1);

for it = 1:nit

    Nm_num = log(1+d*pi).*( 1 + (c*e/(b*log(2)))*log(1+d*pi) ) - ( (d*a/b - 1) ./ (1 + d*pi) ) - 1;
    Nm_den = (d./(1 + d*pi)).*( ( (d*a/b + d*pi) ./ (1 + d*pi) ) + (2*c*e/(b*log(2)))*log(1 + d*pi) );
    Nm = Nm_num./Nm_den;
    
    pis = max(pi - Nm, 0);

    pi_vec(it) = pis;
    pi = pis

end

figure
hold on
grid on
plot(p,f)
xline(pis)


%% Newton Method For UAV-HAPS/LEO
clc, clear, close all

po = 0;
dp = 1e-8;
pf = 4e-5;

p = po:dp:pf;

a = 110;
b = 110;
c = 1e6;
d = 1e4;
e_vec = 0:0.1:1000;
% e = 100;

R = c*log2( 1 + d*p);
nit = 100;
pi_vec = zeros(nit,size(e_vec,2));

for ie=1:size(e_vec,2)
    e = e_vec(ie);

    f = a*1./R + b*p./R + e*p;
    
    pi = 1;
    
    
    for it = 1:nit
    
        Nm_num = log(1+d*pi).*( 1 + (c*e/(b*log(2)))*log(1+d*pi) ) - ( (d*a/b - 1) ./ (1 + d*pi) ) - 1;
        Nm_den = (d./(1 + d*pi)).*( ( (d*a/b + d*pi) ./ (1 + d*pi) ) + (2*c*e/(b*log(2)))*log(1 + d*pi) );
        Nm = Nm_num./Nm_den;
        
        pis = max(pi - Nm, 0);
    
        pi_vec(it,ie) = pis;
        pi = pis;
    
    end

end

semilogy(e_vec,pi_vec(end,:))

% figure
% hold on
% grid on
% plot(p,f)
% xline(pis)

%% Newton Method For UAV-HAPS/LEO alternative (epsilon_E can be zero)
clc, clear, close all

po = 0;
dp = 1e-8;
pf = 4e-5;

p = po:dp:pf;

a = 110;
b = 110;
c = 1e6;
d = 1e4;
e = 100;

R = c*log2( 1 + d*p);



f = a*1./R + b*p./R + e*p;


pi = 1;
nit = 100;

pi_vec = zeros(nit,1);

for it = 1:nit
    
    Nm_num = -d*( (a + b*pi) / (1 + d*pi) )*log(2) + log(1 + d*pi)*( b*log(2) + c*e*log(1 + d*pi) );
    Nm_den = ((d) / (1 + d*pi ))*( d*((a+b*pi)/(1+d*pi))*log(2) + 2*c*e*log(1+d*pi) );

    % Nm_num = log(1+d*pi).*( 1 + (c*e/(b*log(2)))*log(1+d*pi) ) - ( (d*a/b - 1) ./ (1 + d*pi) ) - 1;
    % Nm_den = (d./(1 + d*pi)).*( ( (d*a/b + d*pi) ./ (1 + d*pi) ) + (2*c*e/(b*log(2)))*log(1 + d*pi) );
    Nm = Nm_num./Nm_den;
    
    pis = max(pi - Nm, 0);

    pi_vec(it) = pis;
    pi = pis

end

figure
hold on
grid on
plot(p,f)
xline(pis)


%%

clc, clear ,close all

x = 0:1e-4:100;


f1 = log2(1 + x);
f2 = log2(x);
f3 = x/log(2);


figure
hold on
plot(x,f1)
plot(x,f2)
plot(x,f3)

%%
clc, clear, close all


Fi = 100;
I = 10;
a = abs(5*randn(I,1));

cvx_begin
    variable f(I,1)
    fun = sum(a./f);
    minimize fun
    
    subject to

        sum(f) <= Fi;
        vec(f) >= 0;


cvx_end
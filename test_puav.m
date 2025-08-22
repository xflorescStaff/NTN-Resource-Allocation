clc, clear, close all;

global xa

Pu = 30;
p = 0:1e-4:30;
q = Pu - p;


gamh = 1e2;
gams = 1e4;

f = ( (1+gamh*p)./(1+gams*q) ).*( ( log(1+gamh*p)./log(1+gams*q) ).^2);

semilogy(p,f)
xlabel('p')

exist('xa','var')
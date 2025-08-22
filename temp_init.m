

%% Init rho

iRbp = randperm(I);
iRbi = iRbp(1:B);

rhx = zeros(I,B);
for i=1:B
    rhx( iRbi(i),i ) = 1;
end


%% Init decision variables
NoI = randi(B);

NoH = max(NoI, B-NoI);
NoS = B - NoH;

iRp = randperm(B);
iRh = iRp(1:NoH);
iRi = iRbi(iRh);

bx = bu;

bx(:,2) = 0;
bx(:,3) = 1;

bx(iRi,2) = 1;
bx(iRi,3) = 0;

bx = bx.*sum(rhx,2);

%%
rho     = rhx;
beth    = bx(:,2);
bets    = bx(:,3);

%%
cpu_bit =   120; % cycles/bit
cpu_sec =   8e9; % cycles/second

%%

t1 = cputime;
x = zeros(1,1e5);
for i=1:1e5
    x(i) = i + i;
end
t2 = cputime;

t2-t1

%% By UAV
clc, clear, close all

folderPath = './results/res_U';
folderPath = './results/new_res_U';
folderPath = './results/new2_res_U';


files = dir(folderPath);
files = files(~ismember({files.name}, {'.', '..'}));

Phi_sum = zeros(length(files),1);
var_all = zeros(length(files),1);

delay_all   = cell(length(files),1);
energ_all   = cell(length(files),1);
Ti_all      = cell(length(files),1);


for i = 1:length(files)
    f_load = load([folderPath, '/',files(i).name], 'Phi_vec', 'U');
    var_all(i) = f_load.U;
    Phi_sum(i) = sum(f_load.Phi_vec);
        disp(['File: ', files(i).name]);
    f_load_2 = load([folderPath, '/',files(i).name], 'energ_c', 'delay_c', 'Ti_c');
    delay_all{i} = f_load_2.delay_c;
    energ_all{i} = f_load_2.energ_c;
    Ti_all{i}    = f_load_2.Ti_c;
end


delay_sum = zeros(length(files),1);
relde_sum = zeros(length(files),1);
energ_sum = zeros(length(files),1);

for i = 1:length(files)
    delay_each = [];
    energ_each = [];
    di_each = [];
    ti_each = [];
    ci_each = [];
    for j=1:size(delay_all{i},1)
        delay_each  = [delay_each; delay_all{i}{j}];
        energ_each  = [energ_each; energ_all{i}{j}];
        di_each     = [di_each; Ti_all{i}{j}(1,:)'];
        ci_each     = [ci_each; Ti_all{i}{j}(2,:)'];
        ti_each     = [ti_each; Ti_all{i}{j}(3,:)'];
    end
    delay_sum(i) = sum(delay_each);
    relde_sum(i) = sum(delay_each./ti_each);
    energ_sum(i) = sum(energ_each);
end


[var_sort,var_ind] = sort(var_all);

plot(var_sort, Phi_sum(var_ind))

figure
hold on
plot(var_sort,delay_sum(var_ind))
plot(var_sort,energ_sum(var_ind))
plot(var_sort,relde_sum(var_ind))


plot(var_all, Phi_sum, 'o')


%% By Nodes
clc, clear, close all

folderPath = './results/res_I';
folderPath = './results/new_res_I';
folderPath = './results/new_res_I_lowtasks';
folderPath = './results/new2_res_I';


files = dir(folderPath);
files = files(~ismember({files.name}, {'.', '..'}));

Phi_sum = zeros(length(files),1);
var_all = zeros(length(files),1);

delay_all   = cell(length(files),1);
energ_all   = cell(length(files),1);
Ti_all      = cell(length(files),1);


for i = 1:length(files)
    f_load = load([folderPath, '/',files(i).name], 'Phi_vec', 'It');
    var_all(i) = f_load.It;
    Phi_sum(i) = sum(f_load.Phi_vec);
        disp(['File: ', files(i).name]);

    f_load_2 = load([folderPath, '/',files(i).name], 'energ_c', 'delay_c', 'Ti_c');
    delay_all{i} = f_load_2.delay_c;
    energ_all{i} = f_load_2.energ_c;
    Ti_all{i}    = f_load_2.Ti_c;
end

delay_sum = zeros(length(files),1);
relde_sum = zeros(length(files),1);
energ_sum = zeros(length(files),1);

for i = 1:length(files)
    delay_each = [];
    energ_each = [];
    di_each = [];
    ti_each = [];
    ci_each = [];
    for j=1:size(delay_all{i},1)
        delay_each  = [delay_each; delay_all{i}{j}];
        energ_each  = [energ_each; energ_all{i}{j}];
        di_each     = [di_each; Ti_all{i}{j}(1,:)'];
        ci_each     = [ci_each; Ti_all{i}{j}(2,:)'];
        ti_each     = [ti_each; Ti_all{i}{j}(3,:)'];
    end
    delay_sum(i) = sum(delay_each);
    relde_sum(i) = sum(delay_each./ti_each);
    energ_sum(i) = sum(energ_each);
end


[var_sort,var_ind] = sort(var_all);

plot(var_sort, Phi_sum(var_ind))

figure
hold on
plot(var_sort,delay_sum(var_ind))
plot(var_sort,energ_sum(var_ind))
plot(var_sort,relde_sum(var_ind))


%% By HAPS computation
clc, clear, close all

folderPath = './results/res_Fh_v1';
folderPath = './results/new_res_Fh';
folderPath = './results/new2_res_Fh';
folderPath = './results/new2_res_Fh_v2';
folderPath = './results/new2_res_Fh_v3';
folderPath = './results/new2_res_Fh_v4';


files = dir(folderPath);
files = files(~ismember({files.name}, {'.', '..'}));

varN = 'Fhu';

Phi_sum = zeros(length(files),1);
var_all = zeros(length(files),1);

delay_all   = cell(length(files),1);
energ_all   = cell(length(files),1);
Ti_all      = cell(length(files),1);

for i = 1:length(files)
    f_load = load([folderPath, '/',files(i).name], 'Phi_vec', varN);
    var_all(i) = f_load.Fhu;
    Phi_sum(i) = sum(f_load.Phi_vec);

    f_load_2 = load([folderPath, '/',files(i).name], 'energ_c', 'delay_c', 'Ti_c');
    delay_all{i} = f_load_2.delay_c;
    energ_all{i} = f_load_2.energ_c;
    Ti_all{i}    = f_load_2.Ti_c;

        disp(['File: ', files(i).name]);
end

delay_sum = zeros(length(files),1);
relde_sum = zeros(length(files),1);
energ_sum = zeros(length(files),1);

for i = 1:length(files)
    delay_each = [];
    energ_each = [];
    di_each = [];
    ti_each = [];
    ci_each = [];
    for j=1:size(delay_all{i},1)
        delay_each  = [delay_each; delay_all{i}{j}];
        energ_each  = [energ_each; energ_all{i}{j}];
        di_each     = [di_each; Ti_all{i}{j}(1,:)'];
        ci_each     = [ci_each; Ti_all{i}{j}(2,:)'];
        ti_each     = [ti_each; Ti_all{i}{j}(3,:)'];
    end
    delay_sum(i) = sum(delay_each);
    relde_sum(i) = sum(delay_each./ti_each);
    energ_sum(i) = sum(energ_each);
end


[var_sort,var_ind] = sort(var_all);

plot(var_sort, Phi_sum(var_ind))

figure
hold on
plot(var_sort,delay_sum(var_ind))
plot(var_sort,energ_sum(var_ind))
plot(var_sort,relde_sum(var_ind))


%% By LEO computation
clc, clear, close all

folderPath = './results/new_res_Fs';
folderPath = './results/new2_res_Fs';
folderPath = './results/new2_res_Fs_v2';

files = dir(folderPath);
files = files(~ismember({files.name}, {'.', '..'}));

varN = 'Fsu';

Phi_sum = zeros(length(files),1);
var_all = zeros(length(files),1);

delay_all   = cell(length(files),1);
energ_all   = cell(length(files),1);
Ti_all      = cell(length(files),1);


for i = 1:length(files)
    f_load = load([folderPath, '/',files(i).name], 'Phi_vec', varN);
    var_all(i) = f_load.Fsu;
    Phi_sum(i) = sum(f_load.Phi_vec);
        disp(['File: ', files(i).name]);

    f_load_2 = load([folderPath, '/',files(i).name], 'energ_c', 'delay_c', 'Ti_c');
    delay_all{i} = f_load_2.delay_c;
    energ_all{i} = f_load_2.energ_c;
    Ti_all{i}    = f_load_2.Ti_c;

end

delay_sum = zeros(length(files),1);
relde_sum = zeros(length(files),1);
energ_sum = zeros(length(files),1);

for i = 1:length(files)
    delay_each = [];
    energ_each = [];
    di_each = [];
    ti_each = [];
    ci_each = [];
    for j=1:size(delay_all{i},1)
        delay_each  = [delay_each; delay_all{i}{j}];
        energ_each  = [energ_each; energ_all{i}{j}];
        di_each     = [di_each; Ti_all{i}{j}(1,:)'];
        ci_each     = [ci_each; Ti_all{i}{j}(2,:)'];
        ti_each     = [ti_each; Ti_all{i}{j}(3,:)'];
    end
    delay_sum(i) = sum(delay_each);
    relde_sum(i) = sum(delay_each./ti_each);
    energ_sum(i) = sum(energ_each);
end


[var_sort,var_ind] = sort(var_all);

plot(var_sort, Phi_sum(var_ind))

figure
hold on
plot(var_sort,delay_sum(var_ind))
plot(var_sort,energ_sum(var_ind))
plot(var_sort,relde_sum(var_ind))



%% By HAPS and LEO computation
clc, clear, close all

folderPath = './results/res_Fh_Fs';
folderPath = './results/new_res_Fh_Fs';
folderPath = './results/new_res_Fh_Fs_lowtasks';
folderPath = './results/new_res_Fh_Fs_lowtasks_v2';
folderPath = './results/new_res_Fh_Fs_lowtasks_v3';
folderPath = './results/new_res_Fh_Fs_lowtasks_v4';
folderPath = './results/new2_res_Fh_Fs_v3';



files = dir(folderPath);
files = files(~ismember({files.name}, {'.', '..'}));

varN1 = 'Fhu';
varN2 = 'Fsu';

Phi_sum = zeros(length(files),1);
var_all = zeros(length(files),2);

delay_all   = cell(length(files),1);
energ_all   = cell(length(files),1);
Ti_all      = cell(length(files),1);


for i = 1:length(files)
    f_load = load([folderPath, '/',files(i).name], 'Phi_vec', varN1, varN2);
    var_all(i,1) = f_load.Fhu;
    var_all(i,2) = f_load.Fsu;
    Phi_sum(i) = sum(f_load.Phi_vec);

    fprintf("i: %i/%i \t File: %s\n",i,length(files) , files(i).name)

    f_load_2 = load([folderPath, '/',files(i).name], 'energ_c', 'delay_c', 'Ti_c');
    delay_all{i} = f_load_2.delay_c;
    energ_all{i} = f_load_2.energ_c;
    Ti_all{i}    = f_load_2.Ti_c;


        % disp(['File: ', files(i).name]);
end
pause()
load([folderPath, '/',files(i-1).name]);
% [var_sort,var_ind] = sort(var_all);
% 
% plot(var_sort, Phi_sum(var_ind))

delay_sum = zeros(length(files),1);
relde_sum = zeros(length(files),1);
energ_sum = zeros(length(files),1);

for i = 1:length(files)
    delay_each = [];
    energ_each = [];
    di_each = [];
    ti_each = [];
    ci_each = [];
    for j=1:size(delay_all{i},1)
        delay_each  = [delay_each; delay_all{i}{j}];
        energ_each  = [energ_each; energ_all{i}{j}];
        di_each     = [di_each; Ti_all{i}{j}(1,:)'];
        ci_each     = [ci_each; Ti_all{i}{j}(2,:)'];
        ti_each     = [ti_each; Ti_all{i}{j}(3,:)'];
    end
    delay_sum(i) = sum(delay_each);
    energ_sum(i) = sum(energ_each);
    relde_sum(i) = sum(delay_each./ti_each);
    
end

save([folderPath, '/res_all.mat'])

%%
clc, clear, close all
folderPath = './results/res_Fh_Fs';
folderPath = './results/new_res_Fh_Fs';
folderPath = './results/new_res_Fh_Fs_lowtasks';
folderPath = './results/new_res_Fh_Fs_lowtasks_v2';
folderPath = './results/new_res_Fh_Fs_lowtasks_v3';
folderPath = './results/new_res_Fh_Fs_lowtasks_v4';
% folderPath = './results/new2_res_Fh_Fs_v2';
folderPath = './results/new2_res_Fh_Fs_v3';

load([folderPath, '/res_all.mat'])

% x1Var_v = 1e9:1e8:10e9;
% x2Var_v = 5e8:1e7:3e9;

x1Len = size(x1Var_v,1);
x2Len = size(x2Var_v,1);

Phi_vec     = zeros(x1Len,x2Len);
delay_vec   = zeros(x1Len,x2Len);
energ_vec   = zeros(x1Len,x2Len);
relde_vec   = zeros(x1Len,x2Len);


for i=1:size(Phi_sum,1)
    i1 = find(x1Var_v == var_all(i,1));
    i2 = find(x2Var_v == var_all(i,2));
    Phi_vec(i1,i2) = Phi_sum(i);

    delay_vec(i1,i2) = delay_sum(i);
    energ_vec(i1,i2) = energ_sum(i);
    relde_vec(i1,i2) = relde_sum(i);
end

figure
plot(x1Var_v, Phi_vec)
xlabel('Fhu')

figure
plot(x2Var_v, Phi_vec')
xlabel('Fsu')

figure
surf(x1Var_v, x2Var_v, Phi_vec)
xlabel('Fhu')
ylabel('Fsu')

figure
surf(x1Var_v, x2Var_v, delay_vec)
xlabel('Fhu')
ylabel('Fsu')

figure
surf(x1Var_v, x2Var_v, energ_vec)
xlabel('Fhu')
ylabel('Fsu')

figure
surf(x1Var_v, x2Var_v, relde_vec)
xlabel('Fhu')
ylabel('Fsu')

%% By HAPS and LEO computation v2/v3
clc, clear, close all

folderPath = './results/res_Fh_Fs_v3';
folderPath = './results/new2_res_Fh_Fs_v3';
files = dir(folderPath);
files = files(~ismember({files.name}, {'.', '..'}));

varN1 = 'Fhu';
varN2 = 'Fsu';

Phi_sum = zeros(length(files),1);
var_all = zeros(length(files),2);
Phi_all_v = cell(length(files));

delay_all   = cell(length(files),1);
energ_all   = cell(length(files),1);
Ti_all      = cell(length(files),1);


for i = 1:length(files)
    f_load = load([folderPath, '/',files(i).name], 'Phi_vec', varN1, varN2, 'Phi_all');
    var_all(i,1) = f_load.Fhu;
    var_all(i,2) = f_load.Fsu;
    Phi_sum(i) = sum(f_load.Phi_vec);
    
    Phi_all_v{i} = f_load.Phi_all;

    fprintf("i: %i/%i \t File: %s\n",i,length(files) , files(i).name)

        % disp(['File: ', files(i).name]);
end
load([folderPath, '/',files(i).name]);
% [var_sort,var_ind] = sort(var_all);
% 
% plot(var_sort, Phi_sum(var_ind))

save([folderPath, '/res_all.mat'])


%%
clc, clear, close all
folderPath = './results/res_Fh_Fs_v3';
folderPath = './results/new2_res_Fh_Fs_v3';
load([folderPath, '/res_all.mat'])

% x1Var_v = 1e9:1e8:10e9;
% x2Var_v = 5e8:1e7:3e9;

x1Len = size(x1Var_v,1);
x2Len = size(x2Var_v,1);

Phi_vec = zeros(x1Len,x2Len);

for i=1:size(Phi_sum,1)
    i1 = find(x1Var_v == var_all(i,1));
    i2 = find(x2Var_v == var_all(i,2));
    Phi_vec(i1,i2) = Phi_sum(i);
end

figure
plot(x1Var_v, Phi_vec)
xlabel('Fhu')

figure
plot(x2Var_v, Phi_vec')
xlabel('Fsu')

figure
plot(x2Var_v, Phi_vec(1,:)')
xlabel('Fsu')



%% By ept
clc, clear, close all

folderPath = './results/res_ept';
folderPath = './results/new_res_ept';
folderPath = './results/new_res_ept_lowtasks';
folderPath = './results/new2_res_ept';
% lab = 'new2_res_ept';

files = dir(folderPath);
files = files(~ismember({files.name}, {'.', '..'}));

varN = 'ept';

Phi_sum = zeros(length(files),1);
var_all = zeros(length(files),1);

delay_all   = cell(length(files),1);
energ_all   = cell(length(files),1);
Ti_all      = cell(length(files),1);


for i = 1:length(files)
    f_load = load([folderPath, '/',files(i).name], 'Phi_vec', varN);
    var_all(i) = f_load.ept;
    Phi_sum(i) = sum(f_load.Phi_vec);
        disp(['File: ', files(i).name]);
end

delay_sum = zeros(length(files),1);
relde_sum = zeros(length(files),1);
energ_sum = zeros(length(files),1);

for i = 1:length(files)
    delay_each = [];
    energ_each = [];
    di_each = [];
    ti_each = [];
    ci_each = [];
    for j=1:size(delay_all{i},1)
        delay_each  = [delay_each; delay_all{i}{j}];
        energ_each  = [energ_each; energ_all{i}{j}];
        di_each     = [di_each; Ti_all{i}{j}(1,:)'];
        ci_each     = [ci_each; Ti_all{i}{j}(2,:)'];
        ti_each     = [ti_each; Ti_all{i}{j}(3,:)'];
    end
    delay_sum(i) = sum(delay_each);
    relde_sum(i) = sum(delay_each./ti_each);
    energ_sum(i) = sum(energ_each);
end


[var_sort,var_ind] = sort(var_all);

plot(var_sort, Phi_sum(var_ind))

figure
hold on
plot(var_sort,delay_sum(var_ind))
plot(var_sort,energ_sum(var_ind))
plot(var_sort,relde_sum(var_ind))


%% Reduce size of files

%% By HAPS and LEO computation v2/v3
clc, clear, close all

folderPath = './results/res_Fh_Fs_v3';
folderPath = './results/res_Fh_Fs';
files = dir(folderPath);
files = files(~ismember({files.name}, {'.', '..'}));

varN1 = 'Fhu';
varN2 = 'Fsu';

Phi_sum = zeros(length(files),1);
var_all = zeros(length(files),2);
Phi_all_v = cell(length(files));

for i = 1:length(files)
    clearvars -except folderPath files varN1 varN2 Phi_sum var_all Phi_all_v i
    load([folderPath, '/',files(i).name]);

    % List all variables in the workspace
    allVars = who;
    
    % Specify the variables you want to exclude
    excludeVars = {'folderPath', 'files', 'varN1', 'varN2', 'Phi_sum', 'var_all', 'Phi_all_v', 'i',...
                   'allVars', 'Phi_all_v', 'all_params', 'Hiu_c', 'Aus_c', 'Hus_c', 'Auh_c', 'Huh_c', 'A_c'};
    
    % Create a logical index for the variables to exclude
    varsToSave = setdiff(allVars, excludeVars);
    
    save([folderPath, '/',files(i).name], varsToSave{:})

    fprintf("i: %i/%i \t File: %s\n",i,length(files) , files(i).name)

        % disp(['File: ', files(i).name]);
end
% load([folderPath, '/',files(i).name]);
% [var_sort,var_ind] = sort(var_all);
% 
% plot(var_sort, Phi_sum(var_ind))

% save([folderPath, '/res_all.mat'])
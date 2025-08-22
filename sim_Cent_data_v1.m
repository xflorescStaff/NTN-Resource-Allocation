%%

%% Centralized and De-centralized
clc, clear, close all

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
% fil = '_v0';
% fil = '_v1';
fil = '_v7';
load(['./results/', lab, '/', lab,fil '.mat'])



U = size(buu_all_V_cent{iVar},1);
Iu = size( buu_all_V_cent{iVar}{1},1 );
Ns = Iu*U + 5;

off_tot = zeros(nVar,4);
off_all = zeros(Iu, 3, U, nVar);     % Assume same UEs per UAV

off_tot_inda = zeros(nVar,4);
off_all_inda = zeros(Iu, 3, U, nVar);     % Assume same UEs per UAV

for iVar = 1:nVar
    c2mat = cell2mat(buu_all_V_cent{iVar});
    off_tot(iVar,1:3) = sum(c2mat);
    off_tot(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
    for u = 1:U
        off_all(:,:,u,iVar) = buu_all_V_cent{iVar}{u};
    end
    
    for u=1:U
        buu_all_V_inda{iVar}(u) = buu_all_V_inda{iVar}{u};
    end
    c2mat = cell2mat(buu_all_V_inda{iVar});
    off_tot_inda(iVar,1:3) = sum(c2mat);
    off_tot_inda(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
    for u = 1:U
        off_all_inda(:,:,u,iVar) = buu_all_V_inda{iVar}{u};
    end

end

del_tot = zeros(nVar,1);        
del_all = zeros(Iu, U, Ns, nVar);

del_tot_inda = zeros(nVar,1);        
del_all_inda = zeros(Iu, U, Ns, nVar);
for iVar = 1:nVar
    tempMat1    = del_all_V_cent{iVar};
    for u=1:U
        for k=1:size(del_all_V_cent{iVar},2)
            del_all(:,u,k, iVar) = tempMat1{k}{u};
        end
        for j = k+1:Ns                                        % Fill the last elements with last
            del_all(:,u,j, iVar) = del_all(:,u,k, iVar);
        end
        % if sum(del_all(:,u,:, iVar),'all') == 0
        %     fprintf('ERR\n')
        % end
    end
    tempMat2    = tempMat1{length(del_all_V_cent{iVar})};    % From last iteration
    del_tot(iVar) = sum(cell2mat(tempMat2));
    


    t1 = del_all_V_inda{iVar};
    s1 = 0;
    for u=1:U
        if size(t1{u},2) > s1
            s1 = size(t1{u},2);
        end
    end
    t2 = cell(U,1);
    for u=1:U
        t2{u} = t1{u};
        if size(t1{u},2) < s1
            for i = (size(t1{u},2)+1):s1
                t2{u}{i} = t1{u}{size(t1{u},2)};
            end
        end
    end
    tempMat1 = cell(1,size(t2{1},2));
    t3 = cat(1,t2{:});
    for i=1:size(t3,2)
        tempMat1{i} = t3(:,i);
    end
    for u=1:U
        for k=1:size(t3,2)
            del_all_inda(:,u,k, iVar) = cell2mat(tempMat1{k}{u});
        end
        for j = k+1:Ns                                        % Fill the last elements with last
            del_all_inda(:,u,j, iVar) = del_all_inda(:,u,k, iVar);
        end
    end
    tempMat2    = tempMat1{size(t3,2)};    % From last iteration
    del_tot_inda(iVar) = sum(cell2mat([tempMat2{:}]'));

end

ene_tot = zeros(nVar,1);        
ene_all = zeros(Iu, U, Ns, nVar);

ene_tot_inda = zeros(nVar,1);        
ene_all_inda = zeros(Iu, U, Ns, nVar);
for iVar = 1:nVar
    tempMat1    = ene_all_V_cent{iVar};
    for u=1:U
        for k=1:size(ene_all_V_cent{iVar},2)
            ene_all(:,u,k, iVar) = tempMat1{k}{u};
        end
        for j = k+1:Ns                                        % Fill the last elements with last
            ene_all(:,u,j, iVar) = ene_all(:,u,k, iVar);
        end
    end
    tempMat2    = tempMat1{length(ene_all_V_cent{iVar})};    % From last iteration
    ene_tot(iVar) = sum(cell2mat(tempMat2));


    t1 = ene_all_V_inda{iVar};
    s1 = 0;
    for u=1:U
        if size(t1{u},2) > s1
            s1 = size(t1{u},2);
        end
    end
    t2 = cell(U,1);
    for u=1:U
        t2{u} = t1{u};
        if size(t1{u},2) < s1
            for i = (size(t1{u},2)+1):s1
                t2{u}{i} = t1{u}{size(t1{u},2)};
            end
        end
    end
    tempMat1 = cell(1,size(t2{1},2));
    t3 = cat(1,t2{:});
    for i=1:size(t3,2)
        tempMat1{i} = t3(:,i);
    end
    for u=1:U
        for k=1:size(t3,2)
            ene_all_inda(:,u,k, iVar) = cell2mat(tempMat1{k}{u});
        end
        for j = k+1:Ns                                        % Fill the last elements with last
            ene_all_inda(:,u,j, iVar) = del_all_inda(:,u,k, iVar);
        end
    end
    tempMat2    = tempMat1{size(t3,2)};    % From last iteration
    ene_tot_inda(iVar) = sum(cell2mat([tempMat2{:}]'));
end



phi_tot = zeros(nVar,1);        
phi_all = zeros(U, Ns, nVar);
phi_sel = zeros(U, 5, nVar);

phi_tot_inda = zeros(nVar,1);        
phi_all_inda = zeros(U, Ns, nVar);
phi_sel_inda = zeros(U, 5, nVar);
for iVar = 1:nVar
    tempMat1    = phi_all_V_cent{iVar};
    
    phi_sel(:,[1,3,4,5],iVar) = [tempMat1{[1,3,4,5]}];
    phi_sel(:,2,iVar) = tempMat1{2}(:,end);

    phi_all(:,1:size(cell2mat(tempMat1),2),iVar) = cell2mat(tempMat1);
    for j = (size(cell2mat(tempMat1),2)+1):(Ns)
        phi_all(:,j,iVar) = phi_all(:,j-1,iVar);
    end

    phi_tot(iVar) = sum( phi_sel(:,end,iVar));

    

    % tempMat1    = phi_all_V_inda{iVar};
    tempMat2    = {};
    t1    = phi_all_V_inda{iVar};


    s1 = 0;
    for u=1:U
        if size(t1{u}{2},2) > s1
            s1 = size(t1{u}{2},2);
        end
    end
    t2 = cell(U,1);
    for u=1:U
        t2{u} = t1{u};
        if size(t1{u}{2},2) < s1
            for i = (size(t1{u}{2},2)+1):s1
                t2{u}{2}(i) = t1{u}{2}(size(t1{u}{2},2));
            end
        end
    end


    t3 = cat(1,t2{:});
    for i=1:size(t3,2)
        t4 = t3(:,i);
        tempMat2{i} = cat(1,t4{:});
    end

    phi_sel_inda(:,[1,3,4,5],iVar)  = [tempMat2{[1,3,4,5]}];
    phi_sel_inda(:,2,iVar)          = tempMat2{2}(:,end);

    phi_all_inda(:,1:size(cell2mat(tempMat2),2),iVar) = cell2mat(tempMat2);
    for j = (size(cell2mat(tempMat2),2)+1):(Ns)
        phi_all_inda(:,j,iVar) = phi_all_inda(:,j-1,iVar);
    end

    phi_tot_inda(iVar) = sum( phi_sel_inda(:,end,iVar));

end


buu_all         = zeros(Iu, 3, U, nVar);
buu_all_inda    = zeros(Iu, 3, U, nVar);
for iVar = 1:nVar
    tempMat1    = buu_all_V_cent{iVar};
    for u=1:U
        buu_all(:,:,u,iVar) = tempMat1{u};
    end

    tempMat1    = buu_all_V_inda{iVar};
    for u=1:U
        buu_all_inda(:,:,u,iVar) = tempMat1{u};
    end
end

tic_all         = zeros(Iu,3,U,nVar);
tic_all_inda    = zeros(Iu,3,U,nVar);
for iVar = 1:nVar
    tempMat1    = tic_all_V_cent{iVar};
    for u=1:U
        tic_all(:,:,u,iVar) = tempMat1{u}';
    end

    tempMat1    = tic_all_V_inda{iVar};
    for u=1:U
        tic_all_inda(:,:,u,iVar) = tempMat1{u}';
    end
end


clear buu_all_V_cent phi_all_V_cent ene_all_V_cent del_all_V_cent Phi_all tempMat1 tempMat2

save(['./results/', lab, '/', lab,fil '_res.mat'])


%% 5 Modes
clc, clear, close all

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';

% lab = 'cent_res_N-iot';
% lab = 'cent_res_N-uav';

fil = '_tot_s0';

load(['./results/', lab, '/', lab,fil '.mat'])

fprintf('Concatenating data for "%s"...\n', name_disp);

U  = size( buu_all_V_all{3}{1}   ,1);
Iu = size( buu_all_V_all{3}{1}{1},1);
Ns = Iu*U + 5;

fprintf('\tConcatenating data for offloading... ');
off_tot_v = cell(5,1);
off_all_v = cell(5,1);
off_tot_v(:) = {zeros(nVar,4)};
off_all_v(:) = {zeros(Iu, 3, U, nVar)};
for iVar = 1:nVar
    for k=3:5
        c2mat = cell2mat(buu_all_V_all{k}{iVar});
        off_tot_v{k}(iVar,1:3) = sum(c2mat);
        off_tot_v{k}(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
        for u = 1:U
            off_all_v{k}(:,:,u,iVar) = buu_all_V_all{k}{iVar}{u};
        end
    end

    for k=1:2
        for u=1:U
            buu_all_V_all{k}{iVar}(u) = buu_all_V_all{k}{iVar}{u};
        end
        c2mat = cell2mat(buu_all_V_all{k}{iVar});
        off_tot_v{k}(iVar,1:3) = sum(c2mat);
        off_tot_v{k}(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
        for u = 1:U
            off_all_v{k}(:,:,u,iVar) = buu_all_V_all{k}{iVar}{u};
        end
    end 
end
fprintf(' done!\n');

fprintf('\tConcatenating data for delay... ');
del_tot_v = cell(5,1);
del_all_v = cell(5,1);
del_tot_v(:) = {zeros(nVar,1)};
del_all_v(:) = {zeros(Iu, U, Ns, nVar)};
for iVar = 1:nVar
    for k=3:5
        tempMat1    = del_all_V_all{k}{iVar};
        for u=1:U
            for n=1:size(del_all_V_all{k}{iVar},2)
                del_all_v{k}(:,u,n, iVar) = tempMat1{n}{u};
            end
            for j = n+1:Ns                                        % Fill the last elements with last
                del_all_v{k}(:,u,j, iVar) = del_all_v{k}(:,u,n, iVar);
            end
        end
        tempMat2    = tempMat1{length(del_all_V_all{k}{iVar})};    % From last iteration
        del_tot_v{k}(iVar) = sum(cell2mat(tempMat2));
    end

    for k=1:2
        t1 = del_all_V_all{k}{iVar};
        s1 = 0;
        for u=1:U
            if size(t1{u},2) > s1
                s1 = size(t1{u},2);
            end
        end
        t2 = cell(U,1);
        for u=1:U
            t2{u} = t1{u};
            if size(t1{u},2) < s1
                for i = (size(t1{u},2)+1):s1
                    t2{u}{i} = t1{u}{size(t1{u},2)};
                end
            end
        end
        tempMat1 = cell(1,size(t2{1},2));
        t3 = cat(1,t2{:});
        for i=1:size(t3,2)
            tempMat1{i} = t3(:,i);
        end
        for u=1:U
            for n=1:size(t3,2)
                del_all_v{k}(:,u,n, iVar) = cell2mat(tempMat1{n}{u});
            end
            for j = n+1:Ns                                        % Fill the last elements with last
                del_all_v{k}(:,u,j, iVar) = del_all_v{k}(:,u,n, iVar);
            end
        end
        tempMat2    = tempMat1{size(t3,2)};    % From last iteration
        del_tot_v{k}(iVar) = sum(cell2mat([tempMat2{:}]'));
    end
end
fprintf(' done!\n');

fprintf('\tConcatenating data for energy... ');
ene_tot_v = cell(5,1);
ene_all_v = cell(5,1);
ene_tot_v(:) = {zeros(nVar,1)};
ene_all_v(:) = {zeros(Iu, U, Ns, nVar)};
for iVar = 1:nVar
    for k=3:5
        tempMat1    = ene_all_V_all{k}{iVar};
        for u=1:U
            for n=1:size(ene_all_V_all{k}{iVar},2)
                ene_all_v{k}(:,u,n, iVar) = tempMat1{n}{u};
            end
            for j = n+1:Ns                                        % Fill the last elements with last
                ene_all_v{k}(:,u,j, iVar) = ene_all_v{k}(:,u,n, iVar);
            end
        end
        tempMat2    = tempMat1{length(ene_all_V_all{k}{iVar})};    % From last iteration
        ene_tot_v{k}(iVar) = sum(cell2mat(tempMat2));
    end

    for k=1:2
        t1 = ene_all_V_all{k}{iVar};
        s1 = 0;
        for u=1:U
            if size(t1{u},2) > s1
                s1 = size(t1{u},2);
            end
        end
        t2 = cell(U,1);
        for u=1:U
            t2{u} = t1{u};
            if size(t1{u},2) < s1
                for i = (size(t1{u},2)+1):s1
                    t2{u}{i} = t1{u}{size(t1{u},2)};
                end
            end
        end
        tempMat1 = cell(1,size(t2{1},2));
        t3 = cat(1,t2{:});
        for i=1:size(t3,2)
            tempMat1{i} = t3(:,i);
        end
        for u=1:U
            for n=1:size(t3,2)
                ene_all_v{k}(:,u,n, iVar) = cell2mat(tempMat1{n}{u});
            end
            for j = n+1:Ns                                        % Fill the last elements with last
                ene_all_v{k}(:,u,j, iVar) = ene_all_v{k}(:,u,n, iVar);
            end
        end
        tempMat2    = tempMat1{size(t3,2)};    % From last iteration
        ene_tot_v{k}(iVar) = sum(cell2mat([tempMat2{:}]'));
    end
end
fprintf(' done!\n');

fprintf('\tConcatenating data for Phi... ');
phi_tot_v = cell(5,1);
phi_all_v = cell(5,1);
phi_sel_v = cell(5,1);
phi_tot_v(:) = {zeros(nVar,1)};
phi_all_v(:) = {zeros(U, Ns, nVar)};
phi_sel_v(:) = {zeros(U, 5, nVar)};
for iVar = 1:nVar
    for k=3:5
        tempMat1    = phi_all_V_all{k}{iVar};

        phi_sel_v{k}(:,[1,3,4,5],iVar) = [tempMat1{[1,3,4,5]}];
        phi_sel_v{k}(:,2,iVar) = tempMat1{2}(:,end);
    
        phi_all_v{k}(:,1:size(cell2mat(tempMat1),2),iVar) = cell2mat(tempMat1);
        for j = (size(cell2mat(tempMat1),2)+1):(Ns)
            phi_all_v{k}(:,j,iVar) = phi_all_v{k}(:,j-1,iVar);
        end
    
        phi_tot_v{k}(iVar) = sum( phi_sel_v{k}(:,end,iVar));

    end



    for k=1:2
        % tempMat1    = phi_all_V_inda{iVar};
        tempMat2    = {};
        t1    = phi_all_V_all{k}{iVar};
        s1 = 0;
        for u=1:U
            if size(t1{u}{2},2) > s1
                s1 = size(t1{u}{2},2);
            end
        end
        t2 = cell(U,1);
        for u=1:U
            t2{u} = t1{u};
            if size(t1{u}{2},2) < s1
                for i = (size(t1{u}{2},2)+1):s1
                    t2{u}{2}(i) = t1{u}{2}(size(t1{u}{2},2));
                end
            end
        end
        t3 = cat(1,t2{:});
        for i=1:size(t3,2)
            t4 = t3(:,i);
            tempMat2{i} = cat(1,t4{:});
        end
    
        phi_sel_v{k}(:,[1,3,4,5],iVar)  = [tempMat2{[1,3,4,5]}];
        phi_sel_v{k}(:,2,iVar)          = tempMat2{2}(:,end);
    
        phi_all_v{k}(:,1:size(cell2mat(tempMat2),2),iVar) = cell2mat(tempMat2);
        for j = (size(cell2mat(tempMat2),2)+1):(Ns)
            phi_all_v{k}(:,j,iVar) = phi_all_v{k}(:,j-1,iVar);
        end
        phi_tot_v{k}(iVar) = sum( phi_sel_v{k}(:,end,iVar));
    end
end
fprintf(' done!\n');

fprintf('\tConcatenating data for offloading vector... ');
buu_all_v = cell(5,1);
buu_all_v(:) = {zeros(Iu, 3, U, nVar)};
for iVar = 1:nVar
    for k=1:5
        tempMat1    = buu_all_V_all{k}{iVar};
        for u=1:U
            buu_all{k}(:,:,u,iVar) = tempMat1{u};
        end
    end
end
fprintf(' done!\n');

fprintf('\tConcatenating data for task max delay... ');
tic_all_v       = cell(5,1);
tic_all_v(:)    = {zeros(Iu, 3, U, nVar)};
for iVar = 1:nVar
    for k=1:5
        tempMat1    = tic_all_V_all{k}{iVar};
        for u=1:U
            tic_all_v{k}(:,:,u,iVar) = tempMat1{u}';
        end
    end
end
fprintf(' done!\n');


clear buu_all_V_all phi_all_V_all ene_all_V_all del_all_V_all phi_all_V_all Phi_all tempMat1 tempMat2

save(['./results/', lab, '/', lab,fil '_res.mat'])
fprintf('All Done :) !\n');




%% 5 Modes - Compact (Non varying U or I)
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';

% lab = 'cent_res_N-iot';
% lab = 'cent_res_N-uav';

fil = '_tot_s2';


lab = 'cent_res_F-iot';
% lab = 'cent_res_F-uav';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-leo';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_S-task';
% fil = '_tot_s_unfair0';
% fil = '_tot_s_unfair3c5';

fil = 'ep_tot_s_unfair3c5m2';
fil = 'et_lnf_v00';
fil = 'et_lnf_s_v00';
fil = 'ee_lnf_s_v00';

load(['./results/', lab, '/', lab,fil '.mat'])

fprintf('Concatenating data for "%s"...\n', name_disp);

U  = def_pars{1};
Iu = def_pars{2}/def_pars{1};
Ns = Iu*U + 5;

fprintf('\tConcatenating data for offloading vector... ');
buu_all_v = cell(5,1);
buu_all_v(:) = {zeros(Iu, 3, U, nVar)};
for iVar = 1:nVar
    for k=1:N_
        tempMat1    = buu_all_V_all{k}{iVar};
        for u=1:U
            buu_all{k}(:,:,u,iVar) = tempMat1{u};
        end
    end
end
fprintf(' done!\n');

fprintf('\tConcatenating data for task max delay... ');
tic_all_v       = cell(5,1);
tic_all_v(:)    = {zeros(Iu, 3, U, nVar)};
for iVar = 1:nVar
    for k=1:N_
        tempMat1    = tic_all_V_all{k}{iVar};
        for u=1:U
            tic_all_v{k}(:,:,u,iVar) = tempMat1{u}';
        end
    end
end
fprintf(' done!\n');


fprintf('\tConcatenating data for offloading... ');
off_tot_v = cell(N_,1);
off_all_v = cell(N_,1);
off_tot_v(:) = {zeros(nVar,4)};
off_all_v(:) = {zeros(Iu, 3, U, nVar)};
for iVar = 1:nVar
    for k=1:N_
        if opts(opal(k))==0             % Independent Resources
            for u=1:U
                buu_all_V_all{k}{iVar}(u) = buu_all_V_all{k}{iVar}{u};
            end
            c2mat = cell2mat(buu_all_V_all{k}{iVar});
            off_tot_v{k}(iVar,1:3) = sum(c2mat);
            off_tot_v{k}(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
            for u = 1:U
                off_all_v{k}(:,:,u,iVar) = buu_all_V_all{k}{iVar}{u};
            end
        elseif opts(opal(k))==1         % Centralized
            c2mat = cell2mat(buu_all_V_all{k}{iVar});
            off_tot_v{k}(iVar,1:3) = sum(c2mat);
            off_tot_v{k}(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
            for u = 1:U
                off_all_v{k}(:,:,u,iVar) = buu_all_V_all{k}{iVar}{u};
            end
        else
            fprintf('Invalid!\n')
        end
    end
end
fprintf(' done!\n');


fprintf('\tConcatenating data for delay... ');
del_tot_v = cell(5,1);
del_all_v = cell(5,1);
del_tot_v(:) = {zeros(nVar,1)};
del_all_v(:) = {zeros(Iu, U, Ns, nVar)};
for iVar = 1:nVar
    for k=1:N_
        % da  = del_op_all{iVar}.t_op_v{ strc(opal(k)) }(strm(opal(k)));          % Algorithm execution delay (per task)
        if opts(opal(k))==0             % Independent Resources
            t1 = del_all_V_all{k}{iVar};
            s1 = 0;
            for u=1:U                   % Find largest number of iterations
                if size(t1{u},2) > s1
                    s1 = size(t1{u},2);
                end
            end
            t2 = cell(U,1);
            for u=1:U                   % Extend all iterations to the largest
                t2{u} = t1{u};
                if size(t1{u},2) < s1
                    for i = (size(t1{u},2)+1):s1
                        t2{u}{i} = t1{u}{size(t1{u},2)};
                    end
                end
            end
            tempMat1 = cell(1,size(t2{1},2));
            t3 = cat(1,t2{:});
            for i=1:size(t3,2)
                tempMat1{i} = t3(:,i);
            end

            for u=1:U
                for n=1:size(t3,2)
                    % del_all_v{k}(:,u,n, iVar) = cell2mat(tempMat1{n}{u}) + da;
                    del_all_v{k}(:,u,n, iVar) = cell2mat(tempMat1{n}{u});
                end
                for j = n+1:Ns                                        % Fill the last elements with last
                    del_all_v{k}(:,u,j, iVar) = del_all_v{k}(:,u,n, iVar);
                end
            end
            tempMat2    = tempMat1{size(t3,2)};    % From last iteration
            del_tot_v{k}(iVar) = sum(cell2mat([tempMat2{:}]'));
            % del_tot_v{k}(iVar) = sum(cell2mat([tempMat2{:}]') + da );

        elseif opts(opal(k))==1         % Centralized
            tempMat1    = del_all_V_all{k}{iVar};
            for u=1:U
                for n=1:size(del_all_V_all{k}{iVar},2)
                    % del_all_v{k}(:,u,n, iVar) = tempMat1{n}{u} + da;
                    del_all_v{k}(:,u,n, iVar) = tempMat1{n}{u};
                end
                for j = n+1:Ns                                        % Fill the last elements with last
                    del_all_v{k}(:,u,j, iVar) = del_all_v{k}(:,u,n, iVar);
                end
            end
            tempMat2    = tempMat1{length(del_all_V_all{k}{iVar})};    % From last iteration
            del_tot_v{k}(iVar) = sum(cell2mat(tempMat2));
            % del_tot_v{k}(iVar) = sum(cell2mat(tempMat2) + da );
        else
            fprintf('Invalid!\n')
        end
    end
end
fprintf(' done!\n');


fprintf('\tConcatenating data for energy... ');
ene_tot_v = cell(5,1);
ene_all_v = cell(5,1);
ene_tot_v(:) = {zeros(nVar,1)};
ene_all_v(:) = {zeros(Iu, U, Ns, nVar)};
for iVar = 1:nVar
    for k=1:N_
        if opts(opal(k))==0             % Independent Resources
            t1 = ene_all_V_all{k}{iVar};
            s1 = 0;
            for u=1:U
                if size(t1{u},2) > s1
                    s1 = size(t1{u},2);
                end
            end
            t2 = cell(U,1);
            for u=1:U
                t2{u} = t1{u};
                if size(t1{u},2) < s1
                    for i = (size(t1{u},2)+1):s1
                        t2{u}{i} = t1{u}{size(t1{u},2)};
                    end
                end
            end
            tempMat1 = cell(1,size(t2{1},2));
            t3 = cat(1,t2{:});
            for i=1:size(t3,2)
                tempMat1{i} = t3(:,i);
            end
            for u=1:U
                for n=1:size(t3,2)
                    ene_all_v{k}(:,u,n, iVar) = cell2mat(tempMat1{n}{u});
                end
                for j = n+1:Ns                                        % Fill the last elements with last
                    ene_all_v{k}(:,u,j, iVar) = ene_all_v{k}(:,u,n, iVar);
                end
            end
            tempMat2    = tempMat1{size(t3,2)};    % From last iteration
            ene_tot_v{k}(iVar) = sum(cell2mat([tempMat2{:}]'));
        elseif opts(opal(k))==1         % Centralized
            tempMat1    = ene_all_V_all{k}{iVar};
            for u=1:U
                for n=1:size(ene_all_V_all{k}{iVar},2)
                    ene_all_v{k}(:,u,n, iVar) = tempMat1{n}{u};
                end
                for j = n+1:Ns                                        % Fill the last elements with last
                    ene_all_v{k}(:,u,j, iVar) = ene_all_v{k}(:,u,n, iVar);
                end
            end
            tempMat2    = tempMat1{length(ene_all_V_all{k}{iVar})};    % From last iteration
            ene_tot_v{k}(iVar) = sum(cell2mat(tempMat2));
        else
            fprintf('Invalid!\n')
        end
    end
end
fprintf(' done!\n');

fprintf('\tConcatenating data for Phi... ');
phi_tot_v = cell(5,1);
phi_all_v = cell(5,1);
phi_sel_v = cell(5,1);
phi_tot_v(:) = {zeros(nVar,1)};
phi_all_v(:) = {zeros(U, Ns, nVar)};
phi_sel_v(:) = {zeros(U, 5, nVar)};
for iVar = 1:nVar
    % da  = del_op_all{iVar}.t_op_v{ strc(opal(k)) }(strm(opal(k)));          % Algorithm execution delay (per task)
    for k=1:N_
        if opts(opal(k))==0             % Independent Resources
            tempMat2    = {};
            t1    = phi_all_V_all{k}{iVar};
            s1 = 0;
            for u=1:U
                if size(t1{u}{2},2) > s1
                    s1 = size(t1{u}{2},2);
                end
            end
            t2 = cell(U,1);
            for u=1:U
                t2{u} = t1{u};
                if size(t1{u}{2},2) < s1
                    for i = (size(t1{u}{2},2)+1):s1
                        t2{u}{2}(i) = t1{u}{2}(size(t1{u}{2},2));
                    end
                end
            end
            t3 = cat(1,t2{:});
            for i=1:size(t3,2)
                t4 = t3(:,i);
                tempMat2{i} = cat(1,t4{:});
            end
        
            % phi_sel_v{k}(:,[1,3,4,5],iVar)  = [tempMat2{[1,3,4,5]}] + Iu*da;
            % phi_sel_v{k}(:,2,iVar)          = tempMat2{2}(:,end) + Iu*da;
            % 
            % phi_all_v{k}(:,1:size(cell2mat(tempMat2),2),iVar) = cell2mat(tempMat2)  + Iu*da;

            phi_sel_v{k}(:,[1,3,4,5],iVar)  = [tempMat2{[1,3,4,5]}];
            phi_sel_v{k}(:,2,iVar)          = tempMat2{2}(:,end);
        
            phi_all_v{k}(:,1:size(cell2mat(tempMat2),2),iVar) = cell2mat(tempMat2);

            for j = (size(cell2mat(tempMat2),2)+1):(Ns)
                phi_all_v{k}(:,j,iVar) = phi_all_v{k}(:,j-1,iVar);
            end
            phi_tot_v{k}(iVar) = sum( phi_sel_v{k}(:,end,iVar));
        elseif opts(opal(k))==1         % Centralized
            tempMat1    = phi_all_V_all{k}{iVar};

            phi_sel_v{k}(:,[1,3,4,5],iVar) = [tempMat1{[1,3,4,5]}];
            phi_sel_v{k}(:,2,iVar) = tempMat1{2}(:,end);
        
            phi_all_v{k}(:,1:size(cell2mat(tempMat1),2),iVar) = cell2mat(tempMat1);
            for j = (size(cell2mat(tempMat1),2)+1):(Ns)
                phi_all_v{k}(:,j,iVar) = phi_all_v{k}(:,j-1,iVar);
            end
        
            phi_tot_v{k}(iVar) = sum( phi_sel_v{k}(:,end,iVar));
        else
            fprintf('Invalid!\n')
        end
    end
end
fprintf(' done!\n');

    



clear buu_all_V_all phi_all_V_all ene_all_V_all del_all_V_all phi_all_V_all Phi_all tempMat1 tempMat2
fprintf('Storing data... ');
save(['./results/', lab, '/', lab,fil '_res.mat'])
fprintf(' done!\n');
fprintf('All Done :) !\n');




%%
%% 5 Modes - Compact New (Non varying U or I)
clc, clear, close all

% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-UAV';
% lab = 'cent_res_F-haps';
% lab = 'cent_res_F-LEO';
% lab = 'cent_res_F-dmax';
% lab = 'cent_res_F-tmax';
% lab = 'cent_res_S-task';
% lab = 'cent_res_C-task';
% lab = 'cent_res_R-rat';
% lab = 'cent_res_T-res';

% lab = 'cent_res_F-iot';
% fil = 'z_et_v01_t2';

% lab = 'cent_res_C-task';
% fil = 'z_et_v05';
% fil = 'z_et_v06';
% fil = 'z_et_v07';
% fil = 'z_et_v08';
% fil = 'z_et_v09';


% lab = 'cent_res_C-task';
% lab = 'cent_res_S-task';
% lab = 'cent_res_F-iot';
% lab = 'cent_res_F-UAV';
% lab = 'cent_res_T-res';
% lab = 'cent_res_R-rat';
% fil = 'z_et_vf00';
% fil = 'z_et_vf01';
% fil = 'z_ee_vf00';
% fil = 'z_ee_vf01';
% fil = 'z_ee_vf02';
% fil = 'z_ee_vf03';
% fil = 'z_ee_vf04';
% fil = 'z_ea_vf00';

% lab = 'cent_res_N-iot';
% lab = 'cent_res_N-uav';



% fil = 'lom_ep_v00';
% fil = 'lom_ep_v00b';
% fil = 'lom_ep_v00cnf';
% fil = 'lom_ep_v00d';
% fil = 'lom_ep_v00dh';

% fil = 'z_et_v00';
% fil = 'z_et_v01_t2'; 
% fil = 'z_et_v02'; 
% fil = 'z_et_v03'; 
% fil = 'z_ee_v00';
% fil = 'z_ea_v02';
% fil = 'z_ea_v00UF';

% fil = 'z_ea_v06';
% fil = 'z_ea_v07';
% fil = 'z_ea_v08';

% lab = 'cent_res_R-rat';
% fil = 'nu_ea_vf00';







% lab = 'cent_res_C-task';
% fil = 'nu_uav1_et_vf00';
% % 
% lab = 'cent_res_C-task';
% fil = 'nu_uav1_ee_vf00';
% % 
% lab = 'cent_res_S-task';
% fil = 'nu_uav1_et_vf00';
% % 
% lab = 'cent_res_S-task';
% fil = 'nu_uav1_ee_vf00';
% % 
% lab = 'cent_res_F-iot';
% fil = 'nu_uav1_et_vf00';
% % 
% lab = 'cent_res_F-iot';
% fil = 'nu_uav1_ee_vf00';
% % 
% lab = 'cent_res_F-UAV';
% fil = 'nu_uav1_et_vf00';
% % 
% lab = 'cent_res_F-UAV';
% fil = 'nu_uav1_ee_vf00';
% % 
% lab = 'cent_res_T-res';
% fil = 'nu_uav1_et_vf00';
% % 
% lab = 'cent_res_R-rat';
% fil = 'nu_uav1_ea_vf00';
% % 
% lab = 'cent_res_d-max';
% fil = 'nu_uav1_et_vf00';
% % 
% lab = 'cent_res_d-max';
% fil = 'nu_uav1_ee_vf00';

% lab = 'cent_res_C-task';
% fil = 'nu_uav0_et_vf00';
% fil = 'nu_uav0_ee_vf00';
% fil = 'nu_uav0_e01_vf00';
% fil = 'nu_uav0_e000001_vf00';
% fil = 'nu_uav0_e1e-8_vf00';
% fil = 'nu_uav0_ee_vf01';
% fil = 'nu_uav0_ee_vf02';
% fil = 'nu_uav0_ee_vf03';

% lab = 'cent_res_R-rat';
% fil = 'nu_uav0_ea_vf00';
% fil = 'nu_uav01_ea_vf00';




% lab = 'cent_res_C-task';
% fil = 'nu_uav0_ee-8_vf03';
% fil = 'nu_uav0_ee-6_vf03';
% fil = 'nu_uav0_ee-4_vf03';
% fil = 'nu_uav0_ee-2_vf03';
% fil = 'nu_uav0_ee-0_vf03';
% 
% lab = 'cent_res_C-task';
% fil = 'nu_uav0_et_vfx00';
% % 
% lab = 'cent_res_C-task';
% fil = 'nu_uav0_ee_vfx00';
% % 
% lab = 'cent_res_C-task';
% fil = 'nu_uav0_ex_vfx00';
% % 
% lab = 'cent_res_S-task';
% fil = 'nu_uav0_et_vfx00';
% % 
% lab = 'cent_res_S-task';
% fil = 'nu_uav0_ee_vfx00';
% % 
% lab = 'cent_res_S-task';
% fil = 'nu_uav0_ex_vfx00';
% % 
% lab = 'cent_res_F-iot';
% fil = 'nu_uav0_et_vfx00';
% % 
% lab = 'cent_res_F-iot';
% fil = 'nu_uav0_ee_vfx00';
% % 
% lab = 'cent_res_F-iot';
% fil = 'nu_uav0_ex_vfx00';
% % 
% lab = 'cent_res_F-UAV';
% fil = 'nu_uav0_et_vfx00';
% % 
% lab = 'cent_res_F-UAV';
% fil = 'nu_uav0_ee_vfx00';
% % 
% lab = 'cent_res_F-UAV';
% fil = 'nu_uav0_ex_vfx00';
% % 
% lab = 'cent_res_T-res';
% fil = 'nu_uav0_et_vfx00';
% % 
% lab = 'cent_res_R-rat';
% fil = 'nu_uav0_ea_vfx00';
% % 
% lab = 'cent_res_d-max';
% fil = 'nu_uav0_et_vfx00';
% % 
% lab = 'cent_res_d-max';
% fil = 'nu_uav0_ee_vfx00';
% % 
% lab = 'cent_res_d-max';
% fil = 'nu_uav0_ex_vfx00';






lab = 'cent_res_C-task';
fil = 'new_et_vfx00';
fil = 'new_et_vfx01';
fil = 'new_et_vfx02';
fil = 'new_et_vfx03';
fil = 'new_et_vfx04';

% lab = 'cent_res_C-task';
% fil = 'new_ee_vfx00';
% fil = 'new_ee_vfx01';
% fil = 'new_ee_vfx02';

% % 
% lab = 'cent_res_C-task';
% fil = 'new_ex_vfx00';
% fil = 'new_ex_vfx01';
% % 
% lab = 'cent_res_S-task';
% fil = 'new_et_vfx00';
% % 
% lab = 'cent_res_S-task';
% fil = 'new_ee_vfx00';
% fil = 'new_ee_vfx01';
% % 
% lab = 'cent_res_S-task';
% fil = 'new_ex_vfx00';
% % 
% lab = 'cent_res_F-iot';
% fil = 'new_et_vfx00';
% % 
% lab = 'cent_res_F-iot';
% fil = 'new_ee_vfx00';
% fil = 'new_ee_vfx01';
% fil = 'new_ee_vfx02';
% % 
% lab = 'cent_res_F-iot';
% fil = 'new_ex_vfx00';
% 
% lab = 'cent_res_F-UAV';
% fil = 'new_et_vfx00';
% 
% lab = 'cent_res_F-UAV';
% fil = 'new_ee_vfx00';
% 
% lab = 'cent_res_F-UAV';
% fil = 'new_ex_vfx00';
% 
% lab = 'cent_res_T-res';
% fil = 'new_et_vfx00';
% fil = 'new_et_vfx01';
% fil = 'new_et_vfx02';
% fil = 'new_et_vfx03';



% 
lab = 'cent_res_R-rat';
% fil = 'new_ea_vfx00';
fil = 'new_ea_vfx01';
fil = 'new_ea_vfx01T_00';
fil = 'new_ea_vfx02';
fil = 'new_ea_vfx04';
fil = 'new_ea_vfx04';
fil = 'new_ea_vfx05';
% 
% lab = 'cent_res_d-max';
% fil = 'new_et_vfx00';
% 
% lab = 'cent_res_d-max';
% fil = 'new_ee_vfx00';
% 
% lab = 'cent_res_d-max';
% fil = 'new_ex_vfx00';
% 
% lab = 'cent_res_d-max';
% fil = 'new_ex_vfx00';
% 
% lab = 'cent_res_d-max';
% fil = 'new_et_vfx00';



%% 5 Modes - Compact New (Non varying U or I)
clc, clear, close all



lab = 'cent_res_C-task';
fil = 'pres_et_deltf0_vfx00';
fil = 'pres_et_deltf4_vfx00';

% lab = 'cent_res_C-task';
% fil = 'new_ee_vfx02';
% % 
% lab = 'cent_res_C-task';
% fil = 'new_ex_vfx01';

% 
% lab = 'cent_res_S-task';
% fil = 'new_et_vfx00';
% 
% lab = 'cent_res_S-task';
% fil = 'new_ee_vfx01';
% 
% lab = 'cent_res_S-task';
% fil = 'new_ex_vfx00';
% 
% lab = 'cent_res_F-iot';
% fil = 'new_et_vfx00';
% 
% lab = 'cent_res_F-iot';
% fil = 'new_ee_vfx02';
% 
% lab = 'cent_res_F-iot';
% fil = 'new_ex_vfx00';
% 
% lab = 'cent_res_F-UAV';
% fil = 'new_et_vfx00';
% 
% lab = 'cent_res_F-UAV';
% fil = 'new_ee_vfx00';
% 
% lab = 'cent_res_F-UAV';
% fil = 'new_ex_vfx00';
% 
% lab = 'cent_res_T-res';
% fil = 'new_et_vfx03';
% 
% lab = 'cent_res_R-rat';
% fil = 'new_ea_vfx00';
% fil = 'new_ea_vfx05';
% 
% lab = 'cent_res_d-max';
% fil = 'new_et_vfx01';
% 
% lab = 'cent_res_d-max';
% fil = 'new_ee_vfx00';
% 
% lab = 'cent_res_d-max';
% fil = 'new_ex_vfx00';


lab = 'cent_res_C-task';
fil = 'pres_et_deltf0_vfx00';
% 
lab = 'cent_res_C-task';
fil = 'pres_ee_deltf0_vfx00';
% 
lab = 'cent_res_C-task';
fil = 'pres_ee_deltf0_vfx00';
% 
lab = 'cent_res_S-task';
fil = 'pres_et_deltf0_vfx00';
% 
lab = 'cent_res_S-task';
fil = 'pres_et_deltf0_vfx00';
% 
lab = 'cent_res_S-task';
fil = 'pres_et_deltf0_vfx00';
% 
lab = 'cent_res_F-iot';
fil = 'pres_et_deltf0_vfx00';
% 
lab = 'cent_res_F-iot';
fil = 'pres_et_deltf0_vfx00';
% 
lab = 'cent_res_F-UAV';
fil = 'pres_et_deltf0_vfx00';
% 
% lab = 'cent_res_F-UAV';
% fil = 'pres_et_deltf0_vfx00';
% 
% lab = 'cent_res_F-UAV';
% fil = 'pres_et_deltf0_vfx00';
% 
% lab = 'cent_res_T-res';
% fil = 'pres_et_deltf0_vfx00';
% 
% lab = 'cent_res_R-rat';
% fil = 'pres_et_deltf0_vfx00';
% 
% lab = 'cent_res_d-max';
% fil = 'pres_et_deltf0_vfx00';
% 
% lab = 'cent_res_d-max';
% fil = 'pres_et_deltf0_vfx00';
% 
% lab = 'cent_res_d-max';
% fil = 'pres_et_deltf0_vfx00';






% lab = 'cent_res_C-task';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% % lab = 'cent_res_C-task';
% % fil = 'pres_ee_deltf0_vfx00';
% % fil = 'pres_ee_deltf0_vfx01';

% % lab = 'cent_res_C-task';
% % fil = 'pres_ex_deltf0_vfx00';
% % fil = 'pres_ex_deltf0_vfx01';


% lab = 'cent_res_S-task';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% % lab = 'cent_res_S-task';
% % fil = 'pres_ee_deltf0_vfx00';
% % fil = 'pres_ee_deltf0_vfx01';

% % lab = 'cent_res_S-task';
% % fil = 'pres_ex_deltf0_vfx00';
% % fil = 'pres_ex_deltf0_vfx01';



% lab = 'cent_res_F-iot';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% % lab = 'cent_res_F-iot';
% % fil = 'pres_ee_deltf0_vfx00';
% % fil = 'pres_ee_deltf0_vfx01';

% % lab = 'cent_res_F-iot';
% % fil = 'pres_ex_deltf0_vfx00';
% % fil = 'pres_ex_deltf0_vfx01';



% lab = 'cent_res_F-UAV';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% % lab = 'cent_res_F-UAV';
% % fil = 'pres_ee_deltf0_vfx00';
% % fil = 'pres_ee_deltf0_vfx01';

% % lab = 'cent_res_F-UAV';
% % fil = 'pres_ex_deltf0_vfx00';
% % fil = 'pres_ex_deltf0_vfx01';


% lab = 'cent_res_T-res';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% lab = 'cent_res_R-rat';
% fil = 'pres_ea_deltf0_vfx00';
% fil = 'pres_ea_deltf0_vfx01';

% lab = 'cent_res_d-max';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% % lab = 'cent_res_d-max';
% % fil = 'pres_ee_deltf0_vfx00';
% % fil = 'pres_ee_deltf0_vfx01';

% % lab = 'cent_res_d-max';
% % fil = 'pres_ex_deltf0_vfx00';
% % fil = 'pres_ex_deltf0_vfx01';

load(['./results/', lab, '/', lab,fil '.mat'])

fprintf('Concatenating data for "%s"...\n', name_disp);

U  = def_pars{1};
Iu = def_pars{2}/def_pars{1};
Ns = Iu*U + 10;

fprintf('\tConcatenating data for offloading vector... ');
buu_all_v = cell(N_,1);
buu_all_v(:) = {zeros(Iu, 3, U, nVar)};
for iVar = 1:nVar
    for k=1:N_
        tempMat1    = buu_all_V_all{k}{iVar};
        for u=1:U
            buu_all{k}(:,:,u,iVar) = tempMat1{u};
        end
    end
end
fprintf(' done!\n');

fprintf('\tConcatenating data for task max delay... ');
tic_all_v       = cell(N_,1);
tic_all_v(:)    = {zeros(Iu, 3, U, nVar)};
for iVar = 1:nVar
    for k=1:N_
        tempMat1    = tic_all_V_all{k}{iVar};
        for u=1:U
            tic_all_v{k}(:,:,u,iVar) = tempMat1{u}';
        end
    end
end
fprintf(' done!\n');

fprintf('\tConcatenating data for offloading... ');
off_tot_v = cell(N_,1);
off_all_v = cell(N_,1);
off_tot_v(:) = {zeros(nVar,4)};
off_all_v(:) = {zeros(Iu, 3, U, nVar)};
for iVar = 1:nVar
    for k=1:N_
        if opts(opal(k))==0             % Independent Resources
            for u=1:U
                buu_all_V_all{k}{iVar}(u) = buu_all_V_all{k}{iVar}{u};
            end
            c2mat = cell2mat(buu_all_V_all{k}{iVar});
            off_tot_v{k}(iVar,1:3) = sum(c2mat);
            off_tot_v{k}(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
            for u = 1:U
                off_all_v{k}(:,:,u,iVar) = buu_all_V_all{k}{iVar}{u};
            end
        elseif opts(opal(k))==1         % Centralized
            c2mat = cell2mat(buu_all_V_all{k}{iVar});
            off_tot_v{k}(iVar,1:3) = sum(c2mat);
            off_tot_v{k}(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
            for u = 1:U
                off_all_v{k}(:,:,u,iVar) = buu_all_V_all{k}{iVar}{u};
            end
        else
            fprintf('Invalid!\n')
        end
    end
end
fprintf(' done!\n');


fprintf('\tConcatenating data for delay... ');
del_tot_v = cell(N_,1);
del_all_v = cell(N_,1);
del_tot_v(:) = {zeros(nVar,1)};
del_all_v(:) = {zeros(Iu, U, Ns, nVar)};
for iVar = 1:nVar
    for k=1:N_
        % da  = del_op_all{iVar}.t_op_v{ strc(opal(k)) }(strm(opal(k)));          % Algorithm execution delay (per task)
        if opts(opal(k))==0             % Independent Resources
            t1 = del_all_V_all{k}{iVar};
            s1 = 0;
            for u=1:U                   % Find largest number of iterations
                if size(t1{u},2) > s1
                    s1 = size(t1{u},2);
                end
            end
            t2 = cell(U,1);
            for u=1:U                   % Extend all iterations to the largest
                t2{u} = t1{u};
                if size(t1{u},2) < s1
                    for i = (size(t1{u},2)+1):s1
                        t2{u}{i} = t1{u}{size(t1{u},2)};
                    end
                end
            end
            tempMat1 = cell(1,size(t2{1},2));
            t3 = cat(1,t2{:});
            for i=1:size(t3,2)
                tempMat1{i} = t3(:,i);
            end

            for u=1:U
                for n=1:size(t3,2)
                    % del_all_v{k}(:,u,n, iVar) = cell2mat(tempMat1{n}{u}) + da;
                    del_all_v{k}(:,u,n, iVar) = cell2mat(tempMat1{n}{u});
                end
                for j = n+1:Ns                                        % Fill the last elements with last
                    del_all_v{k}(:,u,j, iVar) = del_all_v{k}(:,u,n, iVar);
                end
            end
            tempMat2    = tempMat1{size(t3,2)};    % From last iteration
            del_tot_v{k}(iVar) = sum(cell2mat([tempMat2{:}]'));
            % del_tot_v{k}(iVar) = sum(cell2mat([tempMat2{:}]') + da );

        elseif opts(opal(k))==1         % Centralized
            tempMat1    = del_all_V_all{k}{iVar};
            for u=1:U
                for n=1:size(del_all_V_all{k}{iVar},2)
                    % del_all_v{k}(:,u,n, iVar) = tempMat1{n}{u} + da;
                    del_all_v{k}(:,u,n, iVar) = tempMat1{n}{u};
                end
                for j = n+1:Ns                                        % Fill the last elements with last
                    del_all_v{k}(:,u,j, iVar) = del_all_v{k}(:,u,n, iVar);
                end
            end
            tempMat2    = tempMat1{length(del_all_V_all{k}{iVar})};    % From last iteration
            del_tot_v{k}(iVar) = sum(cell2mat(tempMat2));
            % del_tot_v{k}(iVar) = sum(cell2mat(tempMat2) + da );
        else
            fprintf('Invalid!\n')
        end
    end
end
fprintf(' done!\n');


fprintf('\tConcatenating data for energy... ');
ene_tot_v = cell(N_,1);
ene_all_v = cell(N_,1);
ene_tot_v(:) = {zeros(nVar,1)};
ene_all_v(:) = {zeros(Iu, U, Ns, nVar)};
for iVar = 1:nVar
    for k=1:N_
        if opts(opal(k))==0             % Independent Resources
            t1 = ene_all_V_all{k}{iVar};
            s1 = 0;
            for u=1:U
                if size(t1{u},2) > s1
                    s1 = size(t1{u},2);
                end
            end
            t2 = cell(U,1);
            for u=1:U
                t2{u} = t1{u};
                if size(t1{u},2) < s1
                    for i = (size(t1{u},2)+1):s1
                        t2{u}{i} = t1{u}{size(t1{u},2)};
                    end
                end
            end
            tempMat1 = cell(1,size(t2{1},2));
            t3 = cat(1,t2{:});
            for i=1:size(t3,2)
                tempMat1{i} = t3(:,i);
            end
            for u=1:U
                for n=1:size(t3,2)
                    ene_all_v{k}(:,u,n, iVar) = cell2mat(tempMat1{n}{u});
                end
                for j = n+1:Ns                                        % Fill the last elements with last
                    ene_all_v{k}(:,u,j, iVar) = ene_all_v{k}(:,u,n, iVar);
                end
            end
            tempMat2    = tempMat1{size(t3,2)};    % From last iteration
            ene_tot_v{k}(iVar) = sum(cell2mat([tempMat2{:}]'));
        elseif opts(opal(k))==1         % Centralized
            tempMat1    = ene_all_V_all{k}{iVar};
            for u=1:U
                for n=1:size(ene_all_V_all{k}{iVar},2)
                    ene_all_v{k}(:,u,n, iVar) = tempMat1{n}{u};
                end
                for j = n+1:Ns                                        % Fill the last elements with last
                    ene_all_v{k}(:,u,j, iVar) = ene_all_v{k}(:,u,n, iVar);
                end
            end
            tempMat2    = tempMat1{length(ene_all_V_all{k}{iVar})};    % From last iteration
            ene_tot_v{k}(iVar) = sum(cell2mat(tempMat2));
        else
            fprintf('Invalid!\n')
        end
    end
end
fprintf(' done!\n');

fprintf('\tConcatenating data for Phi... ');
phi_tot_v = cell(N_,1);
phi_all_v = cell(N_,1);
phi_sel_v = cell(N_,1);
phi_tot_v(:) = {zeros(nVar,1)};
phi_all_v(:) = {zeros(U, Ns, nVar)};
phi_sel_v(:) = {zeros(U, 5, nVar)};
for iVar = 1:nVar
    % da  = del_op_all{iVar}.t_op_v{ strc(opal(k)) }(strm(opal(k)));          % Algorithm execution delay (per task)
    for k=1:N_
        if opts(opal(k))==0             % Independent Resources
            tempMat2    = {};
            t1    = phi_all_V_all{k}{iVar};
            s1 = 0;
            for u=1:U
                if size(t1{u}{2},2) > s1
                    s1 = size(t1{u}{2},2);
                end
            end
            t2 = cell(U,1);
            for u=1:U
                t2{u} = t1{u};
                if size(t1{u}{2},2) < s1
                    for i = (size(t1{u}{2},2)+1):s1
                        t2{u}{2}(i) = t1{u}{2}(size(t1{u}{2},2));
                    end
                end
            end
            t3 = cat(1,t2{:});
            for i=1:size(t3,2)
                t4 = t3(:,i);
                tempMat2{i} = cat(1,t4{:});
            end
        
            % phi_sel_v{k}(:,[1,3,4,5],iVar)  = [tempMat2{[1,3,4,5]}] + Iu*da;
            % phi_sel_v{k}(:,2,iVar)          = tempMat2{2}(:,end) + Iu*da;
            % 
            % phi_all_v{k}(:,1:size(cell2mat(tempMat2),2),iVar) = cell2mat(tempMat2)  + Iu*da;

            phi_sel_v{k}(:,[1,3,4,5],iVar)  = [tempMat2{[1,3,4,5]}];
            phi_sel_v{k}(:,2,iVar)          = tempMat2{2}(:,end);
        
            phi_all_v{k}(:,1:size(cell2mat(tempMat2),2),iVar) = cell2mat(tempMat2);

            for j = (size(cell2mat(tempMat2),2)+1):(Ns)
                phi_all_v{k}(:,j,iVar) = phi_all_v{k}(:,j-1,iVar);
            end
            phi_tot_v{k}(iVar) = sum( phi_sel_v{k}(:,end,iVar));
        elseif opts(opal(k))==1         % Centralized
            tempMat1    = phi_all_V_all{k}{iVar};

            phi_sel_v{k}(:,[1,3,4,5],iVar) = [tempMat1{[1,3,4,5]}];
            phi_sel_v{k}(:,2,iVar) = tempMat1{2}(:,end);
        
            phi_all_v{k}(:,1:size(cell2mat(tempMat1),2),iVar) = cell2mat(tempMat1);
            for j = (size(cell2mat(tempMat1),2)+1):(Ns)
                phi_all_v{k}(:,j,iVar) = phi_all_v{k}(:,j-1,iVar);
            end
        
            phi_tot_v{k}(iVar) = sum( phi_sel_v{k}(:,end,iVar));
        else
            fprintf('Invalid!\n')
        end
    end
end
fprintf(' done!\n');

    



clear buu_all_V_all phi_all_V_all ene_all_V_all del_all_V_all phi_all_V_all Phi_all tempMat1 tempMat2
fprintf('Storing data... ');
save(['./results/', lab, '/', lab,fil '_res.mat'])
fprintf(' done!\n');
fprintf('All Done :) !\n');

%% Considering function for automated multiple run
clc, clear, close all

% lab_v  = {  'cent_res_C-task','cent_res_C-task','cent_res_C-task',...
%             'cent_res_S-task','cent_res_S-task','cent_res_S-task',...
%             'cent_res_F-iot','cent_res_F-iot','cent_res_F-iot',...
%             'cent_res_F-UAV','cent_res_F-UAV','cent_res_F-UAV',...
%             'cent_res_T-res', ...
%             'cent_res_R-rat', ...
%             'cent_res_d-max','cent_res_d-max','cent_res_d-max'
%            };
% 
% fil_v   = { 'pres_et_deltf0_vfx04', 'pres_ee_deltf0_vfx04', 'pres_ex_deltf0_vfx04',...
%             'pres_et_deltf0_vfx04', 'pres_ee_deltf0_vfx04', 'pres_ex_deltf0_vfx04',...
%             'pres_et_deltf0_vfx04', 'pres_ee_deltf0_vfx04', 'pres_ex_deltf0_vfx04',...
%             'pres_et_deltf0_vfx04', 'pres_ee_deltf0_vfx04', 'pres_ex_deltf0_vfx04',...
%             'pres_et_deltf0_vfx04',...
%             'pres_ea_deltf0_vfx04',...
%             'pres_et_deltf0_vfx04', 'pres_ee_deltf0_vfx04', 'pres_ex_deltf0_vfx04'
%             };

lab_v  = {  'new_res_C-task', 'new_res_C-task', 'new_res_C-task',...
            'new_res_S-task', 'new_res_S-task', 'new_res_S-task',...
            'new_res_ti-task','new_res_ti-task','new_res_ti-task',...
            'new_res_F-iot','new_res_F-iot','new_res_F-iot',...
            'new_res_F-UAV','new_res_F-UAV','new_res_F-UAV',...
            'new_res_R-rat', ...
            'new_res_d-max','new_res_d-max','new_res_d-max'
           };

% % fil_v   = { 'pres_et_deltf0_vfx04', 'pres_ee_deltf0_vfx04', 'pres_ex_deltf0_vfx04',...
% %             'pres_et_deltf0_vfx04', 'pres_ee_deltf0_vfx04', 'pres_ex_deltf0_vfx04',...
% %             'pres_et_deltf0_vfx04', 'pres_ee_deltf0_vfx04', 'pres_ex_deltf0_vfx04',...
% %             'pres_et_deltf0_vfx04', 'pres_ee_deltf0_vfx04', 'pres_ex_deltf0_vfx04',...
% %             'pres_et_deltf0_vfx04',...
% %             'pres_ea_deltf0_vfx04',...
% %             'pres_et_deltf0_vfx04', 'pres_ee_deltf0_vfx04', 'pres_ex_deltf0_vfx04'
% %             };

fil_v   = { '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00',...
            '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00',...
            '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00',...
            '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00',...
            '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00',...
            '_nodes_ea_fair_vfx00',...
            '_nodes_et_fair_vfx00', '_nodes_ee_fair_vfx00', '_nodes_ex_fair_vfx00'
            };

% fil_v   = { '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00',...
%             '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00',...
%             '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00',...
%             '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00',...
%             '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00',...
%             '_nodes_ea_nonfair_vfx00',...
%             '_nodes_et_nonfair_vfx00', '_nodes_ee_nonfair_vfx00', '_nodes_ex_nonfair_vfx00'
%             };

% fil_v   = { '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00',...
%             '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00',...
%             '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00',...
%             '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00',...
%             '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00',...
%             '_dists_ea_vfx00',...
%             '_dists_et_vfx00', '_dists_ee_vfx00', '_dists_ex_vfx00'
%             };


% lab_v  = {  'cent_res_C-task'};
% fil_v   = { 'pres_et_deltf0_vfx04'};
% 
% lab_v  = {  'cent_res_C-task'};
% fil_v   = { 'pres_ee_deltf0_vfx05'};

% lab_v  = {  'cent_res_C-task'};
% fil_v   = { 'pres_ex_deltf0_vfx04_1e-6'};
% 
% 
% lab_v  = {  'cent_res_C-task'};
% fil_v   = { 'pres_ex_deltf0_vfx02_1e-4'};
% 
% 
% lab_v  = {  'cent_res_C-task',...
%             'cent_res_S-task',...
%             'cent_res_F-iot',...
%             'cent_res_F-UAV',...
%             'cent_res_d-max'
%            };
% 
% fil_v   = { 'pres_ex_deltf0_vfx02_1e-4',...
%             'pres_ex_deltf0_vfx02_1e-4',...
%             'pres_ex_deltf0_vfx02_1e-4',...
%             'pres_ex_deltf0_vfx02_1e-4',...
%             'pres_ex_deltf0_vfx02_1e-4'
%             };

lab_v = {   'cent_res_T-res','cent_res_T-res','cent_res_T-res',...
            'cent_res_T-res','cent_res_T-res','cent_res_T-res',...
            'cent_res_T-res'};

fil_v = {   'pres_et_deltf0_vfx04_c500','pres_et_deltf0_vfx04_c200','pres_et_deltf0_vfx04_c100',...
            'pres_et_deltf0_vfx04_c50', 'pres_et_deltf0_vfx04_c25', 'pres_et_deltf0_vfx04_c10',...
            'pres_et_deltf0_vfx04_c1'};


lab_v = {   'new_res_R-rat','new_res_R-rat','new_res_R-rat',...
            'new_res_R-rat','new_res_R-rat'};

fil_v = {   '_nodes_ea_t5_vfx02',  '_nodes_ea_t10_vfx02','_nodes_ea_t120_vfx02',...
            '_nodes_ea_t30_vfx02', '_nodes_ea_t60_vfx02'};

lab_v  = {  'new_res_R-rat'};
fil_v   = { '_nodes_ea_t120_vfx01'};

lab_v  = {  'new_res_S-task'};
fil_v   = { '_nodes_et_nonfair_vfx00_TEST2'};

lab_v  = {  'new_res_S-task'};
fil_v   = { '_nodes_et_nonfair_vfx01'};
fil_v   = { '_nodes_ee_nonfair_vfx01'};


N_v = size(lab_v,2);

for i=1:N_v
    sim_data_fun(lab_v{i}, fil_v{i})
end

% lab = 'cent_res_T-res';
% lab = 'cent_res_R-rat';

% lab = 'cent_res_C-task';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% % lab = 'cent_res_C-task';
% % fil = 'pres_ee_deltf0_vfx00';
% % fil = 'pres_ee_deltf0_vfx01';

% % lab = 'cent_res_C-task';
% % fil = 'pres_ex_deltf0_vfx00';
% % fil = 'pres_ex_deltf0_vfx01';


% lab = 'cent_res_S-task';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% % lab = 'cent_res_S-task';
% % fil = 'pres_ee_deltf0_vfx00';
% % fil = 'pres_ee_deltf0_vfx01';

% % lab = 'cent_res_S-task';
% % fil = 'pres_ex_deltf0_vfx00';
% % fil = 'pres_ex_deltf0_vfx01';



% lab = 'cent_res_F-iot';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% % lab = 'cent_res_F-iot';
% % fil = 'pres_ee_deltf0_vfx00';
% % fil = 'pres_ee_deltf0_vfx01';

% % lab = 'cent_res_F-iot';
% % fil = 'pres_ex_deltf0_vfx00';
% % fil = 'pres_ex_deltf0_vfx01';



% lab = 'cent_res_F-UAV';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% % lab = 'cent_res_F-UAV';
% % fil = 'pres_ee_deltf0_vfx00';
% % fil = 'pres_ee_deltf0_vfx01';

% % lab = 'cent_res_F-UAV';
% % fil = 'pres_ex_deltf0_vfx00';
% % fil = 'pres_ex_deltf0_vfx01';



% lab = 'cent_res_T-res';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% lab = 'cent_res_R-rat';
% fil = 'pres_ea_deltf0_vfx00';
% fil = 'pres_ea_deltf0_vfx01';

% lab = 'cent_res_d-max';
% fil = 'pres_et_deltf0_vfx00';
% fil = 'pres_et_deltf0_vfx01';

% % lab = 'cent_res_d-max';
% % fil = 'pres_ee_deltf0_vfx00';
% % fil = 'pres_ee_deltf0_vfx01';

% % lab = 'cent_res_d-max';
% % fil = 'pres_ex_deltf0_vfx00';
% % fil = 'pres_ex_deltf0_vfx01';



%%
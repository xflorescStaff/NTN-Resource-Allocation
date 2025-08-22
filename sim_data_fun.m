function [] = sim_data_fun(lab, fil)
    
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

end
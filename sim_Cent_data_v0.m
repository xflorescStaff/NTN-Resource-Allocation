%%

%% Only Centralized
clc, clear, close all

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
% fil = '_v0';
% fil = '_v1';
fil = '_v3';
load(['./results/', lab, '/', lab,fil '.mat'])



U = size(buu_all_V{iVar},1);
Iu = size( buu_all_V{iVar}{1},1 );

off_tot = zeros(nVar,4);
off_all = zeros(Iu, 3, U, nVar);     % Assume same UEs per UAV
for iVar = 1:nVar
    c2mat = cell2mat(buu_all_V{iVar});
    off_tot(iVar,1:3) = sum(c2mat);
    off_tot(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
    for u = 1:U
        off_all(:,:,u,iVar) = buu_all_V{iVar}{u};
    end
end

del_tot = zeros(nVar,1);        
del_all = zeros(Iu, U, Iu*U, nVar);
for iVar = 1:nVar
    tempMat1    = del_all_V{iVar};
    for u=1:U
        for k=1:size(del_all_V{iVar},2)
            del_all(:,u,k, iVar) = tempMat1{k}{u};
        end
        for j = k+1:Iu*U                                        % Fill the last elements with last
            del_all(:,u,j, iVar) = del_all(:,u,k, iVar);
        end
    end
    tempMat2    = tempMat1{length(del_all_V{iVar})};    % From last iteration
    del_tot(iVar) = sum(cell2mat(tempMat2));
end

ene_tot = zeros(nVar,1);        
ene_all = zeros(Iu, U, Iu*U, nVar);
for iVar = 1:nVar
    tempMat1    = ene_all_V{iVar};
    for u=1:U
        for k=1:size(ene_all_V{iVar},2)
            ene_all(:,u,k, iVar) = tempMat1{k}{u};
        end
        for j = k+1:Iu*U                                        % Fill the last elements with last
            ene_all(:,u,j, iVar) = ene_all(:,u,k, iVar);
        end
    end
    tempMat2    = tempMat1{length(ene_all_V{iVar})};    % From last iteration
    ene_tot(iVar) = sum(cell2mat(tempMat2));
end

phi_tot = zeros(nVar,1);        
phi_all = zeros(U, Iu*U + 4, nVar);
phi_sel = zeros(U, 5, nVar);
for iVar = 1:nVar
    tempMat1    = phi_all_V{iVar};
    
    phi_sel(:,[1,3,4,5],iVar) = [tempMat1{[1,3,4,5]}];
    phi_sel(:,2,iVar) = tempMat1{2}(:,end);

    phi_all(:,1:size(cell2mat(tempMat1),2),iVar) = cell2mat(tempMat1);
    for j = (size(cell2mat(tempMat1),2)+1):(Iu*U + 4)
        phi_all(:,j,iVar) = phi_all(:,j-1,iVar);
    end

    phi_tot(iVar) = sum( phi_sel(:,end,iVar));
end

buu_all = zeros(Iu, 3, U, nVar);
for iVar = 1:nVar
    tempMat1    = buu_all_V{iVar};
    for u=1:U
        buu_all(:,:,u,iVar) = tempMat1{u};
    end
end




tic_all = zeros(Iu,3,U,nVar);
for iVar = 1:nVar
    tempMat1    = tic_all_V{iVar};
    for u=1:U
        tic_all(:,:,u,iVar) = tempMat1{u}';
    end
end




clear buu_all_V phi_all_V ene_all_V del_all_V Phi_all tempMat1 tempMat2

save(['./results/', lab, '/', lab,fil '_res.mat'])

%%
%% Centralized and De-centralized
clc, clear, close all

lab = 'cent_res_F-iot';
% lab = 'cent_res_F-LEO';
% fil = '_v0';
% fil = '_v1';
fil = '_v3';
load(['./results/', lab, '/', lab,fil '.mat'])



U = size(buu_all_V_cent{iVar},1);
Iu = size( buu_all_V_cent{iVar}{1},1 );

off_tot = zeros(nVar,4);
off_all = zeros(Iu, 3, U, nVar);     % Assume same UEs per UAV

for iVar = 1:nVar
    c2mat = cell2mat(buu_all_V_cent{iVar});
    off_tot(iVar,1:3) = sum(c2mat);
    off_tot(iVar,4) = sum(c2mat(:,1).*( 1 - c2mat(:,2) ).*( 1 - c2mat(:,3) ));
    for u = 1:U
        off_all(:,:,u,iVar) = buu_all_V_cent{iVar}{u};
    end

end

del_tot = zeros(nVar,1);        
del_all = zeros(Iu, U, Iu*U, nVar);

for iVar = 1:nVar
    tempMat1    = del_all_V_cent{iVar};
    for u=1:U
        for k=1:size(del_all_V_cent{iVar},2)
            del_all(:,u,k, iVar) = tempMat1{k}{u};
        end
        for j = k+1:Iu*U                                        % Fill the last elements with last
            del_all(:,u,j, iVar) = del_all(:,u,k, iVar);
        end
    end
    tempMat2    = tempMat1{length(del_all_V_cent{iVar})};    % From last iteration
    del_tot(iVar) = sum(cell2mat(tempMat2));
    
end

ene_tot = zeros(nVar,1);        
ene_all = zeros(Iu, U, Iu*U, nVar);
for iVar = 1:nVar
    tempMat1    = ene_all_V_cent{iVar};
    for u=1:U
        for k=1:size(ene_all_V_cent{iVar},2)
            ene_all(:,u,k, iVar) = tempMat1{k}{u};
        end
        for j = k+1:Iu*U                                        % Fill the last elements with last
            ene_all(:,u,j, iVar) = ene_all(:,u,k, iVar);
        end
    end
    tempMat2    = tempMat1{length(ene_all_V_cent{iVar})};    % From last iteration
    ene_tot(iVar) = sum(cell2mat(tempMat2));
end

phi_tot = zeros(nVar,1);        
phi_all = zeros(U, Iu*U + 4, nVar);
phi_sel = zeros(U, 5, nVar);
for iVar = 1:nVar
    tempMat1    = phi_all_V_cent{iVar};
    
    phi_sel(:,[1,3,4,5],iVar) = [tempMat1{[1,3,4,5]}];
    phi_sel(:,2,iVar) = tempMat1{2}(:,end);

    phi_all(:,1:size(cell2mat(tempMat1),2),iVar) = cell2mat(tempMat1);
    for j = (size(cell2mat(tempMat1),2)+1):(Iu*U + 4)
        phi_all(:,j,iVar) = phi_all(:,j-1,iVar);
    end

    phi_tot(iVar) = sum( phi_sel(:,end,iVar));
end

buu_all = zeros(Iu, 3, U, nVar);
for iVar = 1:nVar
    tempMat1    = buu_all_V_cent{iVar};
    for u=1:U
        buu_all(:,:,u,iVar) = tempMat1{u};
    end
end

tic_all = zeros(Iu,3,U,nVar);
for iVar = 1:nVar
    tempMat1    = tic_all_V_cent{iVar};
    for u=1:U
        tic_all(:,:,u,iVar) = tempMat1{u}';
    end
end


clear buu_all_V_cent phi_all_V_cent ene_all_V_cent del_all_V_cent Phi_all tempMat1 tempMat2

save(['./results/', lab, '/', lab,fil '_res.mat'])
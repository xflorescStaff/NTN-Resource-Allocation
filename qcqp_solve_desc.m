function [bu, rho] = qcqp_solve_desc(sys_res, sys_params, piuloc, F, Riub, Huh, Hus, ept, epe, etau, kapi, tus, Ti)

    di = Ti(1,:);    
    ci = Ti(2,:);
    ti = Ti(3,:);

    % Get the struct fields into variables
    structUnrol(sys_res);
    structUnrol(sys_params);

    % Initialization - UAV-HAPS power
    
    puks = zeros(2,1);
    
    
    puks(1) = uh_init_p(Riub, F, Huh, Pu, Pnh, Bh, Ti);
    puks(2) = us_init_p(Riub, F, Hus, Pu, Pns, Bs, Ti, tus);
        % puks(2) = puks(1);
    
    if sum(puks) > Pu
        puks = Pu*puks/sum(puks);
    end
    

    bu      = ones(I,3);
    bu(:,1) = ones(I,1);
    bu(:,2) = round(rand(I,1));
    bu(:,3) = 1 - bu(:,2);

    bnpat   = randperm(I,I - min([I,B]));

    bu(bnpat,:) = 0;
    
    
    bu(:,1) = bu(:,1)*0.9;
    bu(:,2) = bu(:,2)*0.45;
    bu(:,3) = bu(:,3)*0.45;

    
    bu      = ones(I,3);
    bu      = bu*0.5;
    

    rhx = 0.5*ones(I,B);
    
    
    % bu(:,2) = 0.5*ones(I,1);
    % bu(:,3) = 0.5*ones(I,1);
    
    
    
    % Constants
    
    bt = di'.*ci'./F(:,1);
    ct = di'.*ci'.*( 1./F(:,2) - 1./F(:,1) ) + di'./Riub;
    
    co = (ept*di'.*ci'./ti').*( 1./F(:,2) - 1./F(:,1) ) + epe*etau*di' - epe*kapi*(F(:,1).^2).*di'.*ci'...
        + (ept*di'./ti').*(1./Riub) + epe*di'.*piuloc./Riub;
    
    % UAV - HAPS
    Ruh  = Bh*log2( 1 + ( puks(1).*(max(svd(Huh))^2)/Pnh ) );
    bhM = bu(:,2) - bu(:,2)';
    dtM = di' ./ ti;
    
    bh  = (ept*di'.*ci'./ti').*( 1./F(:,3) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
         -(1./Ruh)*(ept/2)*sum( bhM.*( dtM + dtM' ), 2 ) ;
    bth = di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) -(1./Ruh)*(1/2)*sum( bhM.*di, 2 ) ;
    
    % UAV - LEO
    Rus  = Bs*log2( 1 + ( puks(2).*(max(svd(Hus))^2)/Pns ) );
    bsM = bu(:,3) - bu(:,3)';
    
    bs  = (ept*di'.*ci'./ti').*( 1./F(:,4) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
         -(1./Rus)*(ept/2)*sum( bsM.*( dtM + dtM' ), 2 ) + 2*(ept./ti')*tus ;
    bts = di'.*ci'.*( 1./F(:,4) - 1./F(:,2) ) - (1./Rus)*(1/2)*sum( bsM.*di, 2 ) + 2*tus ;
    
    
    Phi_vec = [];
    
    % 
    % Prepare matrices
    
    Do = 2*dtM + eye(I).*( ones(I)*( dtM + dtM' ) );
    
    % Optimization loop
    
    itM = 100;      % Maximum number of iterations
    
    cvx_opt_i = 9e9;
    
    % Penalty constants
    aukGin = 1e-5;
    aukGbe = 1e-4;
    
    for iti = 1:itM
    
        cvx_solver mosek
        % cvx_solver sedumi
        cvx_begin quiet
    
            variables rho(I,B) beth(I,1) bets(I,1)
    
    
            F1 = sum(sum( rho.*co ));
            F2 = sum(bh.*beth) + (1./Ruh)*(ept/4)*( beth'*Do*beth );
            F3 = sum(bs.*bets) + (1./Rus)*(ept/4)*( bets'*Do*bets );
    
            % Penalty function
            aukGin  = aukGin*(1+1e-2);
            aukGbe  = aukGbe*(1+1e-2);
            Gin     = (rhx.^2)     - ( 2*rhx - 1 ).*rho;
            Gbh     = (bu(:,2).^2) - ( 2*bu(:,2)- 1 ).*beth;
            Gbs     = (bu(:,3).^2) - ( 2*bu(:,3)- 1 ).*bets;
            Fg      = aukGin*sum(Gin(:)) + aukGbe*sum(Gbh(:)) + aukGbe*sum(Gbs(:));
            
    
            minimize F1 + F2 + F3 + Fg
    
    
            subject to
    
                vec(rho) <= 1;
                vec(rho) >= 0;
    
                sum(rho,1) <=1;
                sum(rho,2) <=1;
    
                vec(beth) <= 1;
                vec(beth) >= 0;
                vec(beth) <= sum(rho,2);
    
                vec(bets) <= 1;
                vec(bets) >= 0;
                vec(bets) <= sum(rho,2);
    
                % vec(beth) + vec(bets) <= 1;
                vec(beth) + vec(bets) <= sum(rho,2);
    
                Bm = diag(di);
                for i=1:I
                    Mi      = zeros(I,I);
                    Mi(i,:) = 1;
                    Di      = Bm + ((2*eye(I) + Mi)*Bm*Mi');
    
                    deli = bt(i) + ct(i,:)*rho(i,:)' ...
                        + beth(i)*bth(i) + (1./Ruh)*(1/4)*( beth'*Di*beth )...
                        + (1./Ruh)*(1/2)*(bhM(:,i)'.*di)*beth...
                        + (1./Ruh)*(1/4)*(bhM(i,:).^2)*di'...
                        + bets(i)*bts(i) + (1./Rus)*(1/4)*( bets'*Di*bets )...
                        + (1./Rus)*(1/2)*(bsM(:,i)'.*di)*bets...
                        + (1./Rus)*(1/4)*(bsM(i,:).^2)*di';
    
                    deli <= ti(i);
                end
    
        cvx_end
        
        % Logging
        
        err = cvx_opt_i - cvx_optval;
        
        cvx_opt_i = cvx_optval;
        
        
        % Variables Update
    
        rhx = max(rho,0);
        % rhx = round(max(rho,0));
        rhx(rhx<1e-8) = 0;
        rhx( (rhx<1.000001)&(rhx>0.999999) ) = 1;
    
            
        bu(:,1) = max( sum(rho,2),0 );
        bu(:,2) = max(beth, 0);
        bu(:,3) = max(bets, 0);
    
        % bu(:,2) = round(max(beth, 0));
        % bu(:,3) = round(max(bets, 0));
    
        % bu( (bu<1.001)&(bu>0.999) ) = 1;
        % bu(bu<0.001) = 0;
        puk(1) = puks(1);
        puk(2) = puks(2);

        % FEASIBLE Objective value gathering
        % Phi =  uhsf(piuloc, puks, round(rhx), round(bu), F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
        
        r_rhx   = round(rhx);
        r_bu    = round(bu.*sum(r_rhx,2));

        % m_rhx = mean(rhx(:));


% Gin     = (rhx.^2)     - ( 2*rhx - 1 ).*rhx;
% Gbh     = (bu(:,2).^2) - ( 2*bu(:,2)- 1 ).*bu(:,2);
% Gbs     = (bu(:,3).^2) - ( 2*bu(:,3)- 1 ).*bu(:,3);
   % pause()

        Phi =  uhsf(piuloc, puks, r_rhx, r_bu, F, Riub, Ruh, Rus, epe, ept, kapi, etau, Ti, tus);
        Phi_vec = [Phi_vec, Phi];
    
        % Constants Update
    
        % UAV - HAPS
            bhM = bu(:,2) - bu(:,2)';
            
            bh  = (ept*di'.*ci'./ti').*( 1./F(:,3) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(1)./Ruh ...
                 -(1./Ruh)*(ept/2)*sum( bhM.*( dtM + dtM' ), 2 ) ;
            bth = di'.*ci'.*( 1./F(:,3) - 1./F(:,2) ) -(1./Ruh)*(1/2)*sum( bhM.*di, 2 ) ;
            
            % UAV - LEO
            bsM = bu(:,3) - bu(:,3)';
            
            bs  = (ept*di'.*ci'./ti').*( 1./F(:,4) - 1./F(:,2) ) - epe*etau*di' + epe*di'.*puks(2)./Rus ...
                 -(1./Rus)*(ept/2)*sum( bsM.*( dtM + dtM' ), 2 ) + 2*(ept./ti')*tus ;
            bts = di'.*ci'.*( 1./F(:,4) - 1./F(:,2) ) - (1./Rus)*(1/2)*sum( bsM.*di, 2 ) + 2*tus ;
    
        
    
    %     fprintf("Constants updated!\n")
    
        if err >0
            mono = "↓ Descend";
        else
            mono = "↑ Ascend";
        end
        
        fprintf("CVX end %i \t Status: %s\t\t or_val=%.8f\t\t val=%.8f\t\t %s\n",iti, cvx_status, Phi, cvx_optval, mono)
        
        if Phi<0
            pause()
        end

        if err <=1e-10
    
            Gbhe = (bu(:,2).^2) - ( 2*bu(:,2)- 1 ).*bu(:,2);
            Gbse = (bu(:,3).^2) - ( 2*bu(:,3)- 1 ).*bu(:,3);
    
            if (abs(sum(Gbhe)) > 0.01)||(abs(sum(Gbse)) > 0.01)
                fprintf("Convergence Reached, but non-binary results... readjusting\n");
                aukGbe = aukGbe*1.5;
                aukGin = aukGin*1.5;
                continue;
            end
    
            fprintf("Convergence Reached!\n");
            break;
        end
        
    end
    plot(Phi_vec)
end
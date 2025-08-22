function Fx_val = uhs_getFopt_UF(Tx, Fx, ax)
    
    Fx_val  = zeros(size(Tx,2),1);
    inds    = (1:size(Tx,2))';

    Fxt = Fx;
        
    
    for i=1:size(Tx,2)
        dx = Tx(1,:);    
        cx = Tx(2,:);
        tx = Tx(3,:);
        % Optimal frequency
        f_opt = (sqrt(dx'.*cx')/sum(sqrt(dx.*cx)))*Fx;
        % Minimal frequency
        f_min = dx'.*cx'./(tx' - ax);

        % Cut the frequencies to 2 decimals
        f_opt = round( f_opt,2 );
        f_min = round( f_min,2 );

            % f_min(10) = f_opt(10)*1.1;
            % f_min(15) = f_opt(15)*1.1;
        
        if all( f_opt>=f_min )
            Fx_val(inds) = f_opt;
            break;
        end
        fprintf('h');
        % For tasks whose optimals are unfeasible
        
        % size(Tx)
        % f_min - f_opt

        [v_uf, i_uf] = max(f_min - f_opt);
        Fx_val(i_uf) = f_min(i_uf);
        Tx(:,i_uf) = [];                       % Remove task
        ax(i_uf)   = [];                       % Remove corresponding ax
        inds(i_uf) = [];                       % Remove index
        Fx      = Fx - f_min(i_uf);       % Remove frequency from total


        % j       = find(f_opt<f_min)';       % Unfeasible indeces
        % Fx_val(inds(j)) = f_min(j);         % Set frequency to minimal
        % Tx(:,j) = [];                       % Remove task
        % ax(j)   = [];                       % Remove corresponding ax
        % inds(j) = [];                       % Remove index
        % Fx      = Fx - sum(f_min(j));       % Remove frequency from total

        if Fx <0
            % The task is not feasible in this node. Disregard it.
            fprintf("-UFA-");
            Fx = Fx + f_min(i_uf);
            Fx_val(i_uf) = 0;
            % break;
        end

    end

    if sum(Fx_val) <Fxt
        if sum(Fx_val) > 0
            Fx_val = Fx_val*Fxt/(sum(Fx_val));
        end
    end
    

end
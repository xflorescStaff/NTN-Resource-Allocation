function [Fhu_vec, Fsu_vec, sys_params_c, sys_res_c] =  part_F(sys_res_all, sys_params_c, Ti_c, type)
    
    U   = sys_res_all.U;
    Fhu = sys_res_all.Fhu;
    Fsu = sys_res_all.Fsu;

    Fhu_v = zeros(U,4);
    Fsu_v = zeros(U,4);
    
    for i=1:U
        dii = Ti_c{i}(1,:);
        cii = Ti_c{i}(2,:);
        tii = Ti_c{i}(3,:);

        tii(tii == 0) = inf;                % To protect from division by zero

        Fhu_v(i,1) = sum( sqrt( dii.*cii./tii ) );
        Fhu_v(i,2) = sum( dii.*cii );
        Fhu_v(i,3) = 1/U;
        Fhu_v(i,4) = 1;

        Fsu_v(i,1) = sum( sqrt( dii.*cii./tii ) );
        Fsu_v(i,2) = sum( dii.*cii );
        Fsu_v(i,3) = 1/U;
        Fsu_v(i,4) = 1;
    end

    Fhu_v = (Fhu_v./sum(Fhu_v,1))*Fhu;
    Fsu_v = (Fsu_v./sum(Fsu_v,1))*Fsu;

    Fhu_v(:,4) = Fhu;
    Fsu_v(:,4) = Fsu;

    sys_res_c = cell(U,1);

    for i=1:U
        sys_params_c{i}.Fhu = Fhu_v(i,type);
        sys_params_c{i}.Fsu = Fsu_v(i,type);

        sys_res_c{i} = sys_res_all;
        sys_res_c{i}.Fhu = Fhu_v(i,type);
        sys_res_c{i}.Fsu = Fsu_v(i,type);
    end

    Fhu_vec = Fhu_v(:,type);
    Fsu_vec = Fsu_v(:,type);
    

end
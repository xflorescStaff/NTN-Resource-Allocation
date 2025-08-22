function all_params_case  = adapt_params(all_params_case, node )
    U = all_params_case.U; 

    nulval = 0.1;
    switch node
        case 1
            fprintf('All nodes!...\t');
        case 2
                all_params_case.Fhu = all_params_case.Fhu + all_params_case.Fsu;
            all_params_case.Fsu = nulval;
            
                all_params_case.sys_res_all.Fhu = all_params_case.sys_res_all.Fhu + all_params_case.sys_res_all.Fsu;
            all_params_case.sys_res_all.Fsu = nulval;

            for u=1:size(all_params_case.sys_params_c,1)
                    all_params_case.sys_params_c{u}.Fhu = all_params_case.sys_params_c{u}.Fhu + all_params_case.sys_params_c{u}.Fsu;
                all_params_case.sys_params_c{u}.Fsu = nulval;
            end

            fprintf('LEO removed (resources to HAPS)!...\t');
        case 3
                all_params_case.Fsu = all_params_case.Fsu + all_params_case.Fhu;
            all_params_case.Fhu = nulval;
            
                all_params_case.sys_res_all.Fsu = all_params_case.sys_res_all.Fsu + all_params_case.sys_res_all.Fhu;
            all_params_case.sys_res_all.Fhu = nulval;

            for u=1:size(all_params_case.sys_params_c,1)
                    all_params_case.sys_params_c{u}.Fsu = all_params_case.sys_params_c{u}.Fsu + all_params_case.sys_params_c{u}.Fhu;
                all_params_case.sys_params_c{u}.Fhu = nulval;
            end

            fprintf('HAPS removed (resources to LEO)!...\t');
        case 4
                all_params_case.Fsu = all_params_case.Fsu + U*all_params_case.Fu;
            all_params_case.Fu = nulval;
            
                all_params_case.sys_res_all.Fsu = all_params_case.sys_res_all.Fsu + U*all_params_case.sys_res_all.Fu;
            all_params_case.sys_res_all.Fu = nulval;

            for u=1:size(all_params_case.sys_params_c,1)
                    all_params_case.sys_params_c{u}.Fsu = all_params_case.sys_params_c{u}.Fsu + U*all_params_case.sys_params_c{u}.Fu;
                all_params_case.sys_params_c{u}.Fu = nulval;
            end
            fprintf('UAVs resources removed (to LEO)!...\t');
        case 5
                all_params_case.Fhu = all_params_case.Fhu + U*all_params_case.Fu;
            all_params_case.Fu = nulval;
            
                all_params_case.sys_res_all.Fhu = all_params_case.sys_res_all.Fhu + U*all_params_case.sys_res_all.Fu;
            all_params_case.sys_res_all.Fu = nulval;

            for u=1:size(all_params_case.sys_params_c,1)
                    all_params_case.sys_params_c{u}.Fhu = all_params_case.sys_params_c{u}.Fhu + U*all_params_case.sys_params_c{u}.Fu;
                all_params_case.sys_params_c{u}.Fu = nulval;
            end
            fprintf('UAVs resources removed (to HAPS)!...\t');
        case 6
                all_params_case.Fhu = all_params_case.Fhu + U*all_params_case.Fu/2;
                all_params_case.Fsu = all_params_case.Fsu + U*all_params_case.Fu/2;
            all_params_case.Fu = nulval;
            
                all_params_case.sys_res_all.Fhu = all_params_case.sys_res_all.Fhu + U*all_params_case.sys_res_all.Fu/2;
                all_params_case.sys_res_all.Fsu = all_params_case.sys_res_all.Fsu + U*all_params_case.sys_res_all.Fu/2;
            all_params_case.sys_res_all.Fu = nulval;

            for u=1:size(all_params_case.sys_params_c,1)
                    all_params_case.sys_params_c{u}.Fhu = all_params_case.sys_params_c{u}.Fhu + U*all_params_case.sys_params_c{u}.Fu/2;
                    all_params_case.sys_params_c{u}.Fsu = all_params_case.sys_params_c{u}.Fsu + U*all_params_case.sys_params_c{u}.Fu/2;
                all_params_case.sys_params_c{u}.Fu = nulval;
            end
            fprintf('UAVs resources removed (to LEO/HAPS)!...\t');
        case 7
            all_params_case.Fsu = nulval;
            all_params_case.sys_res_all.Fsu = nulval;
            for u=1:size(all_params_case.sys_params_c,1)
                all_params_case.sys_params_c{u}.Fsu = nulval;
            end

            fprintf('LEO removed!...\t');
        case 8
            all_params_case.Fhu = nulval;
            all_params_case.sys_res_all.Fhu = nulval;
            for u=1:size(all_params_case.sys_params_c,1)
                all_params_case.sys_params_c{u}.Fhu = nulval;
            end

            fprintf('HAPS removed!...\t');

        case 9
            all_params_case.Fu = nulval;
            all_params_case.sys_res_all.Fu = nulval;
            for u=1:size(all_params_case.sys_params_c,1)
                all_params_case.sys_params_c{u}.Fu = nulval;
            end

            fprintf('UAVs removed!...\t');
         case 10
            all_params_case.Fu = nulval;
            all_params_case.sys_res_all.Fu = nulval;

            all_params_case.Fhu = nulval;
            all_params_case.sys_res_all.Fhu = nulval;

            all_params_case.Fsu = nulval;
            all_params_case.sys_res_all.Fsu = nulval;


            for u=1:size(all_params_case.sys_params_c,1)
                all_params_case.sys_params_c{u}.Fu = nulval;
                all_params_case.sys_params_c{u}.Fhu = nulval;
                all_params_case.sys_params_c{u}.Fsu = nulval;
            end

            fprintf('Only IoTs!...\t');
        
    end

    % str_cases = {   'Baseline', ...
    %             'No LEO', ...
    %             'No HAPS', ...
    %             'Non-Adaptive'};
    % sys_res_all, sys_params_c

end
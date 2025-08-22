function [inds_struct, strs_struct] = prep_Modes()
    str_cases = {   'All Nodes', ...
                'No LEO  (Fair)', ...
                'No HAPS (Fair)', ...
                'No UAV  (Fair to-LEO)',...
                'No UAV  (Fair to-HAPS)',...
                'No UAV  (Fair to-LEO/HAPS)',...
                'No LEO  (None)', ...
                'No HAPS (None)', ...
                'No UAV  (None)',...
                'Only IoT',...
                };

    str_adapt = {'Adapt.', 'Non-Adaptive'};  
    
    str_modes = {   'Independent Resources - Distributed (UAV-IoT)', ...
                    'Independent Resources - Central (UAV)', ...
                    'Central Resources - Distributed (HAPS-UAV-IoT)', ...
                    'Central Resources - Distributed (HAPS-UAV)', ...
                    'Central Resources (HAPS)'};
    
    str_done = {    ' done!',...
                    ' done!',...
                    ' done!',...
                    ' done!',...
                    ' done!'};
    
    opts = [0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  ];   % 0: independent ;          1: distributed/centralized
    mods = [0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  1  1  1  1  1  0  0  0  0  0  0  0  0  0  0  ];   % 0: adaptive algorithm;    1: non-adaptive (frequency) algorithm
    strm = [1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  ];   % Refer to str_modes
    strc = [1  1  1  1  1  2  2  2  2  2  3  3  3  3  3  4  4  4  4  4  1  1  1  1  1  7  7  7  7  7  8  8  8  8  8  ];   % Refer to str_cases
    optc = [1  2  3  4  5  6  7  8  9  10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 ];   % For the execution delays, in order of str_cases and str_modes



    opts = [0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  0  0  1  1  1  1];   % 0: independent ;          1: distributed/centralized
    mods = [0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  1  1  1  1  1  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0  0];   % 0: adaptive algorithm;    1: non-adaptive (frequency) algorithm
    strm = [1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  1  2  3  4  5  5];   % Refer to str_modes
    strc = [1  1  1  1  1  2  2  2  2  2  3  3  3  3  3  4  4  4  4  4  1  1  1  1  1  7  7  7  7  7  8  8  8  8  8  9  9  9  9  9  10];  % Refer to str_cases
    optc = [1  2  3  4  5  6  7  8  9  10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41];  % For the execution delays, in order of str_cases and str_modes



    
    
    %   [5 10 15 20 25]         -> Per nodes fair (and non-adaptive)
    %   [5 30 35 40 25]         -> Per nodes non-fair (and non-adaptive)
    %   [1 2 3 4 5 25]          -> Per distribution (and non-adaptive)
        
        %   [1 2 3 4 5]             -> Per distribution
        %   [5 10 15 20]            -> Per nodes fair
        %   [5 30 35 40]            -> Per nodes non-fair

    inds_struct = struct();
    inds_struct.opts = opts;
    inds_struct.mods = mods;
    inds_struct.strm = strm;
    inds_struct.strc = strc;
    inds_struct.optc = optc;

    strs_struct = struct();
    strs_struct.str_cases = str_cases;
    strs_struct.str_adapt = str_adapt;
    strs_struct.str_modes = str_modes;
    strs_struct.str_done = str_done;

end
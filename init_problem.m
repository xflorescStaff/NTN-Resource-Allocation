function all_params = init_problem()    
    I       = 120;       % Number of IoTs
    B       = 100;       % Number of available channels
    Mup     = 64;       % Number of antenna elements in UAV square UPA (sqrt(M) X sqrt(M))
    Mul     = 64;       % Number of antenna elements in UAV ULA
    Mh      = 49;       % Number of antenna elements in HAPS
    Ms      = 81;       % Number of antenna elements in LEO
    
    % Carrier frequencies
    fiu     = 2.4e9;
    fua     = 23e9;
    
    % Carrier wavelengths
    liu     = 3e8/fiu;
    lua     = 3e8/fua;
    
    % Bandwidths
    Bu = 100e6;     % Bandwidth per Iot-UAV subchannel [Hz]
    Bh = 1e9;     % Bandwidth per UAV-HAPS  subchannel [Hz]
    Bs = 1e9;     % Bandwidth per UAV-LEO   subchannel [Hz]
    
    % Available resources at nodes
    % Fi      = 0.1e9;    % Total computation frequency available at IoT devices [Hz]
    % Fu      = 10e9;     % Total computation frequency available at UAV [Hz]
    % Fhu     = 20e9;     % Total computation frequency available at HAPS [Hz]
    % Fsu     = 30e9;     % Total computation frequency available at LEO [Hz]
    
    Fi      = 0.1e8;    % Total computation frequency available at IoT devices [Hz]
    Fu      = 1e9;     % Total computation frequency available at UAV [Hz]
    Fhu     = 2e9;     % Total computation frequency available at HAPS [Hz]
    Fsu     = 2.2e9;     % Total computation frequency available at LEO [Hz]
    
    Pi      = 0.1;        % Total power available at IoT device in watts [W]
    Pu      = 50;       % Total power available at UAV [W]
    
    auki = 10;          % Penalty function weight
    
    % Positions of nodes
    ru = [0,    0,      200]'  ;    % Position of UAV
    rh = [200,  0,      20e3]' ;    % Position of HAPS
    rs = [0,    200,    500e3]';   	% Position of LEO
    
    tus = norm(ru - rs)/(3e8);      % One way UAV-LEO delay
    
        rng(2024)
    ri = 10*randn(3,I);
    ri(3,:) = 0;
        rng('default')
    
    
    % Compute IoT (omni) - UAV (UPA) beamsteering vectors
    A = get_as_UPA(ru, ri, Mup);
    
    % Computing IoT-UAV Rice channels
    Hiu = get_hiu(ru, ri, A, fiu, B);          % ALERT! I'm using 
    
    % Compute UAV-HAPS channels
    Auh = get_as_UH(ru, rh, Mul, Mh);
    Huh = get_H_UH(ru, rh, lua, Auh);
    
    % Compute UAV-LEO channels
    Aus = get_as_UH(ru, rs, Mul, Ms);
    Hus = get_H_UH(ru, rs, lua, Aus);
    
    
    
    
    
    
    N0          = -174;                             % Noise dBm per Hz
    Pnu_dBm      = pow2db(db2pow(N0)*Bu);     % IoT-UAV noise power in dBm
    Pnu          = db2pow(Pnu_dBm)*(1e-3);           % IoT-UAV noise power in W
    Pnh_dBm      = pow2db(db2pow(N0)*Bh);     % UAV-HAPS noise power in dBm
    Pnh          = db2pow(Pnh_dBm)*(1e-3);           % UAV-HAPS noise power in W
    Pns_dBm      = pow2db(db2pow(N0)*Bs);     % UAV-LEO noise power in dBm
    Pns          = db2pow(Pns_dBm)*(1e-3);           % UAV-LEO noise power in W
    
    
    Pn_dB   = -109 - 30;        % Noise power in dBW
    Pn      = db2pow(Pn_dB);    % Noise power [W]
    
    
    
    sys_res = struct(...
                'Fi',   Fi, ...
                'Fu',   Fu, ...
                'Fhu',   Fhu, ...
                'Fsu',   Fsu, ...
                'Pi',   Pi, ...
                'Pu',   Pu, ...
                'Pnu',  Pnu,...
                'Pnh',  Pnh,...
                'Pns',  Pns,...
                'Bu',   Bu,...
                'B',   B);
    
    sys_params = struct( ...
                'I',    I, ...
                'B',    B, ...
                'Bu',   Bu, ...
                'Bh',   Bh, ...
                'Bs',   Bs, ...
                'Mup',  Mup, ...
                'Mul',  Mul, ...
                'Mh',   Mh, ...
                'Ms',   Ms, ...
                'auki', auki, ...
                'Fi',   Fi, ...
                'Fu',   Fu, ...
                'Fhu',   Fhu, ...
                'Fsu',   Fsu, ...
                'Pi',   Pi, ...
                'Pu',   Pu, ...
                'Pnu',  Pnu,...
                'Pnh',  Pnh,...
                'Pns',  Pns,...
                'fiu',  fiu, ...
                'fua',  fua, ...
                'liu',  liu, ...
                'lua',  lua);
    
    % Task generation
    
    rng(2025)
    
        % Sizes
    % mTask = 0.5e6 ;      % Mean around 500 Kb
    % sTask = 0.2e6 ;      % Std. dev. of 200 Kb
    
    % mTask = 5e3 ;      % Mean around 5 Kb
    % sTask = 2e3 ;      % Std. dev. of 2 Kb
    
    % di = abs( mTask +  sTask*randn(1,I) );

    mTask_o = 5e6  ;     % Lower limit of task size (5 Mb)
    mTask_f = 25e6 ;     % Higher limit of task size (25 Mb)
    
    di = (mTask_f - mTask_o)*rand(1,I) + mTask_o;

    
    
        % Cycles/bit
    % ci = 100*ones(1,I);
    cTask_o = 500;
    cTask_f = 900;
    
    ci = (cTask_f - cTask_o)*rand(1,I) + cTask_o;
        % Maximum delay
    % mti = 3e0 ;           % Mean around 3s
    % sti = 1e0 ;           % Std. dev. of 1s
    mti = 3e1 ;           % Mean around 30s
    sti = 1e1 ;           % Std. dev. of 10s
    ti = abs( mti +  sti*randn(1,I) );
    
    Ti = [di; ci; ti];      % Tasks in total
    
    rng('default')
    
    % ept = 1e-5;
    ept = 0.5;
    epe = 1 - ept;
    
    kapi = 1e-28;           % Switching capacitance of IoT device i
    etau = 1e-4;            % Energy per bit for UAV
                                % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems
                                
    e_p = 1e-2;             % Helper variable to avoid divergence
    
    

    % Get all variable names in the current workspace
    vars = who;
    
    % Initialize an empty struct
    all_params = struct();
    
    % Loop over each variable and add it to the struct
    for i = 1:length(vars)
        var_name = vars{i};
        all_params.(var_name) = eval(var_name);  % Use eval to get the value of the variable
    end

end
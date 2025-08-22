function all_params = init_problem_NUAV(varargin)

    B       = 17;       % Number of available channels      % A 20 MHz LTE channel for 1.4 MHz LTE-M IoT channels
    Mul     = 8;        % Number of antenna elements in UAV ULA
    % Mul     = 64;        % Number of antenna elements in UAV ULA
    Mup     = 256;       % Number of antenna elements in UAV square UPA (sqrt(M) X sqrt(M))
    Mh      = 256;       % Number of antenna elements in HAPS
    Ms      = 484;      % Number of antenna elements in LEO

    % It      = varargin{2};


    

    if nargin>=1
        U       = varargin{1};        % Number of UAVs
    else
        U       = 4;        % Number of UAVs
    end

    if nargin>=2
        It      = varargin{2};      % Total number of users
    else
        It      = B*U;
    end


    % I_o     = round(B*0.7);       % Lower bound on number of IoTs per UAV
    % I_f     = round(B*2);       % Lower bound on number of IoTs per UAV
    
        rng(2025)
    % I_v     = round( (I_f - I_o)*rand(U,1) + I_o );
    % I_v     = (B*2)*ones(U,1);
    % I_v     = 50*ones(U,1);
    % I_v     = round(It/U)*ones(U,1);
    I_v     = spreadInteger(It, U);
    
    % Carrier frequencies
    fiu     = 2.1e9;
    fua     = 28e9;
    
    % Carrier wavelengths
    liu     = 3e8/fiu;
    lua     = 3e8/fua;
    
    % Bandwidths
    Bu = 1.4e6;     % Bandwidth per Iot-UAV subchannel [Hz]
    % Bu = 1.4e8;     % Bandwidth per Iot-UAV subchannel [Hz]
    Bh = 100e6;     % Bandwidth per UAV-HAPS  subchannel [Hz]
    Bs = 200e6;     % Bandwidth per UAV-LEO   subchannel [Hz]
    
    % Available resources at nodes
    % Fi      = 0.1e9;    % Total computation frequency available at IoT devices [Hz]
    % Fu      = 10e9;     % Total computation frequency available at UAV [Hz]
    % Fhu     = 20e9;     % Total computation frequency available at HAPS [Hz]
    % Fsu     = 30e9;     % Total computation frequency available at LEO [Hz]
    
    Fi      = 0.4e9;    % Total computation frequency available at IoT devices [Hz]
    Fi      = 40e6;    % Total computation frequency available at IoT devices [Hz]             % THIS IS THE DEFINITTIVE FACTOR!
    Fu      = 1e9;     % Total computation frequency available at UAV [Hz]
    % 
    if nargin>=3
        Fhu     = varargin{3};     % Total computation frequency available at HAPS [Hz]
        % fprintf("SONE")
    else
        Fhu     = 6e9;     % Total computation frequency available at HAPS [Hz]
    end

    if nargin>=4
        Fsu     = varargin{4};     % Total computation frequency available at HAPS [Hz]
    else
        Fsu     = 10e9;     % Total computation frequency available at LEO [Hz]
    end
    
    


    % Fi      = 0.4e8;    % Total computation frequency available at IoT devices [Hz]
    % Fu      = 1.2e9;     % Total computation frequency available at UAV [Hz]
    % Fhu     = 6e9;     % Total computation frequency available at HAPS [Hz]
    % Fsu     = 2e9;     % Total computation frequency available at LEO [Hz]


    
    Pi      = 0.5;        % Total power available at IoT device in watts [W] (200 mW minimum according to TR 38.811)
    Pu      = 3;       % Total power available at UAV [W]
    
    auki = 10;          % Penalty function weight
    
    % Positions of nodes

    rh = [0,    0,      20e3]' ;    % Position of HAPS
    rs = [0,    0,    500e3]';   	% Position of LEO

    % Positions of UAVs
    x_min   = -5e3;
    x_max   =  5e3;
    y_min   = -5e3;
    y_max   =  5e3;
    z_min   = 50;
    z_max   = 200;
    
    x_u = (x_max - x_min)*rand(1,U) + x_min;
    y_u = (y_max - y_min)*rand(1,U) + y_min;
    z_u = (z_max - z_min)*rand(1,U) + z_min;
    
    ru_v = [x_u; y_u; z_u];
    
    tus_v = sqrt(sum((ru_v - rs).^2))/(3e8);      % One way UAV-LEO delay

    % Noise
    N0          = -174;                             % Noise dBm per Hz
    Pnu_dBm      = pow2db(db2pow(N0)*Bu);           % IoT-UAV noise power in dBm
    Pnu          = db2pow(Pnu_dBm)*(1e-3);          % IoT-UAV noise power in W
    Pnh_dBm      = pow2db(db2pow(N0)*Bh);           % UAV-HAPS noise power in dBm
    Pnh          = db2pow(Pnh_dBm)*(1e-3);          % UAV-HAPS noise power in W
    Pns_dBm      = pow2db(db2pow(N0)*Bs);           % UAV-LEO noise power in dBm
    Pns          = db2pow(Pns_dBm)*(1e-3);          % UAV-LEO noise power in W
    
    
    Pn_dB       = -109 - 30;        % Noise power in dBW
    Pn          = db2pow(Pn_dB);    % Noise power [W]

    
    % Positions of nodes
        % Minimum position between UAVs
        du_v = squeeze( sqrt(sum((ru_v - reshape(ru_v, [3, 1, U])).^2)) );
        min_du = min(du_v(du_v~=0));
        if (isempty(min_du))
            min_du = (x_max - x_min)/4;
        end

    % figure
    % hold on
    % plot(ru_v(1,:), ru_v(2,:), 'rx');

    ri_c = cell(U,1);
    A_c = cell(U,1);
    Hiu_c = cell(U,1);
    Auh_c = cell(U,1);
    Huh_c = cell(U,1);
    Aus_c = cell(U,1);
    Hus_c = cell(U,1);
    sys_params_c = cell(U,1);
    Ti_c  = cell(U,1);
    for ic=1:U
        ri_c{ic} = (min_du/6)*randn(3,I_v(ic)) + ru_v(:,ic);
        ri_c{ic}(3,:) = 0;

        % plot(ri_c{ic}(1,:), ri_c{ic}(2,:), 'bo');
        
        % Compute IoT (omni) - UAV (UPA) beamsteering vectors
        A_c{ic} = get_as_UPA(ru_v(:,ic), ri_c{ic}, Mup);

        % Computing IoT-UAV Rice channels
        Hiu_c{ic} = get_hiu(ru_v(:,ic), ri_c{ic}, A_c{ic}, fiu, B);          % ALERT! I'm using 

        % Compute UAV-HAPS channels
        Auh_c{ic} = get_as_UH(ru_v(:,ic), rh, Mul, Mh);
        Huh_c{ic} = get_H_UH( ru_v(:,ic), rh, lua, Auh_c{ic});
        
        % Compute UAV-LEO channels
        Aus_c{ic} = get_as_UH(ru_v(:,ic), rs, Mul, Ms);
        Hus_c{ic} = get_H_UH( ru_v(:,ic), rs, lua, Aus_c{ic});

        sys_params_c{ic} = struct( ...
                'I',    I_v(ic), ...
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
            % Task size (bits)
        mTask_o = 200e3  ;     % Lower limit of task size (200 Kb)
        mTask_f = 1000e3 ;     % Higher limit of task size (1000 Kb)    
        di = (mTask_f - mTask_o)*rand(1,I_v(ic)) + mTask_o;

        % % Task generation
        %     % Task size (bits)
        % mTask_o = 20e3  ;     % Lower limit of task size (20 Kb)
        % mTask_f = 100e3 ;     % Higher limit of task size (100 Kb)    
        % di = (mTask_f - mTask_o)*rand(1,I_v(ic)) + mTask_o;
    
            % Cycles/bit
        cTask_o = 5;
        cTask_f = 25;
        ci = (cTask_f - cTask_o)*rand(1,I_v(ic)) + cTask_o;
    
            % Maximum delay
        % mti = 3e1 ;           % Mean around 30s
        % sti = 1e1 ;           % Std. dev. of 10s
        % ti = abs( mti +  sti*randn(1,I_v(ic)) );

        tTask_o = 10;
        tTask_f = 10;
        ti = (tTask_f - tTask_o)*rand(1,I_v(ic)) + tTask_o;
        
        Ti_c{ic} = [di; ci; ti];      % Tasks in total
    end
   
    
    
    
    
    sys_res_all = struct(...
                'U',    U, ...
                'Fi',   Fi, ...
                'Fu',   Fu, ...
                'Fhu',  Fhu, ...
                'Fsu',  Fsu, ...
                'Pi',   Pi, ...
                'Pu',   Pu, ...
                'Pnu',  Pnu,...
                'Pnh',  Pnh,...
                'Pns',  Pns,...
                'Bu',   Bu,...
                'B',    B);
    
    
    
   
    % ept = 1e-5;

    if nargin>=5
        ept = varargin{5};
    else
        ept = 0.999;
    end

    
    epe = 1 - ept;
    
    kapi = 1e-28;           % Switching capacitance of IoT device i
                                % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems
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
    
    rng('default')

end
function all_params = init_problem_NUAV_v3(varargin)

    % B       = 17;       % Number of available channels      % A 20 MHz LTE channel for 1.4 MHz LTE-M IoT channels
    B       = 14;       % Number of available channels      % A 20 MHz LTE channel for 1.4 MHz LTE-M IoT channels
    Mul     = 16;        % Number of antenna elements in UAV ULA (Now UPA)
    Mup     = 256;       % Number of antenna elements in UAV square UPA (sqrt(M) X sqrt(M))
    Mh      = 256;       % Number of antenna elements in HAPS
    Ms      = 484;      % Number of antenna elements in LEO


    if nargin>=1;  U    = varargin{1};        else; U   = 16;        end            % Number of UAVs
    if nargin>=2;  It   = varargin{2};        else; It  = B*U;       end            % Number of IoT nodes
    if nargin>=3;  Fi   = varargin{3}{1};     else; Fi = 64e6;       end            % Comp. resources IoT
    if nargin>=3;  Fu   = varargin{3}{2};     else; Fu = 1e9;        end            % Comp. resources UAV
    if nargin>=3;  Fhu  = varargin{3}{3};     else; Fhu = 10e9;      end            % Comp. resources HAPS
    if nargin>=3;  Fsu  = varargin{3}{4};     else; Fsu = 1e9;       end            % Comp. resources LEO 
    if nargin>=4;  ept  = varargin{4};        else; ept = 0.5;       end            % Delay weight
    if nargin>=5;  omi  = varargin{5}{1};     else; omi = 1e3;       end            % Priority of IoT nodes 
    if nargin>=5;  omu  = varargin{5}{2};     else; omu = 1;         end            % Priority of UAVs
    if nargin>=5;  omh  = varargin{5}{3};     else; omh = 1;         end            % Priority of HAPS
    if nargin>=5;  oms  = varargin{5}{4};     else; oms = 1;         end            % Priority of LEO
    if nargin>=6;  mTask_o = varargin{6}{1} ; else ; mTask_o = 10e3; end            % Lower,  payload size
    if nargin>=6;  mTask_f = varargin{6}{2} ; else ; mTask_f = 100e3;end            % Higher, payload size
    if nargin>=7;  cTask_o = varargin{7}{1} ; else ; cTask_o = 5;    end            % Lower,  comp. density
    if nargin>=7;  cTask_f = varargin{7}{2} ; else ; cTask_f = 25;   end            % Higher, comp. density
    if nargin>=8;  tTask_o = varargin{8}{1} ; else ; tTask_o = 1;    end            % Lower,  max delay
    if nargin>=8;  tTask_f = varargin{8}{2} ; else ; tTask_f = 1;    end            % Higher, max delay
    if nargin>=9;  d_max   = varargin{9} ;    else ; d_max = 80e3;   end            % Ground extension of UAVs
    if nargin>=10; d_iu    = varargin{10} ;   else ; d_iu = 200;     end            % Average distance from IoT nodes to UAV
    if nargin>=11; etau    = varargin{11} ;   else ; etau = 1e-9;    end            % Energy per bit for UAV
    if nargin>=12; kapi    = varargin{11} ;   else ; kapi = 1e-27;   end            % Switching capacitance of IoT device i

    auki = 10;              % Deprecated, but have to keep it here

    rng(2025)
    I_v     = spreadInteger(It, U);
    
    % Carrier frequencies
    fiu     = 2.1e9;
    fua     = 28e9;
    
    % Carrier wavelengths
    liu     = 3e8/fiu;
    lua     = 3e8/fua;
    Dua     = lua;
    
    % Bandwidths
    Bu = 1.4e6;     % Bandwidth per Iot-UAV subchannel [Hz]
    Bh = 100e6;     % Bandwidth per UAV-HAPS  subchannel [Hz]
    Bs = 200e6;     % Bandwidth per UAV-LEO   subchannel [Hz]
    
    
    Pi      = 0.5;          % Total power available at IoT device in watts [W] (200 mW minimum according to TR 38.811)
    Pu      = 3;            % Total power available at UAV [W]
    
    % Positions of nodes

    rh = [0,    0,      20e3]' ;    % Position of HAPS
    rs = [0,    0,    500e3]';   	% Position of LEO

    % Positions of UAVs
        % The positions of the UAVs are fixed in a formation like a QAM constellation
        % Possible U values (squares) : [9, 16, 25, 36, 49, 64]

    d_z     = 120;      % Altitude of UAVs
    
    Nud         = sqrt(U);                          % Number of UAVs per dimension
    ux_vec      = linspace(-d_max, d_max, Nud);     
    uy_vec      = linspace(-d_max, d_max, Nud);     
    
    [Ux, Uy]    = meshgrid(ux_vec, uy_vec);         % Grid of UAVs
    Uz          = d_z*ones( size(Ux(:)) );
    
    ru_v = [ Ux(:)'; Uy(:)'; Uz(:)' ];              % UAV positions
    
    tus_v = sqrt(sum((ru_v - rs).^2))/(3e8);        % One way UAV-LEO delay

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

    
    ri_c = cell(U,1);
    A_c = cell(U,1);
    Hiu_c = cell(U,1);
    Auh_c = cell(U,1);
    Huh_c = cell(U,1);
    Aus_c = cell(U,1);
    Hus_c = cell(U,1);
    sys_params_c = cell(U,1);
    Ti_c  = cell(U,1);
    
    gs_ap = getAntPat_Horn(Dua, lua, rs, ru_v);
    gh_ap = getAntPat_Cos(2, rh, ru_v);
    rng(2028)
    for ic=1:U
        rng(2028)
        % rng(ic + 2028);
        % ri_c{ic}        = ( (d_max/(sqrt(U)-1))/4 ) *randn(3,I_v(ic)) + ru_v(:,ic);
        ri_c{ic}        = ( d_iu )*randn(3,I_v(ic)) + ru_v(:,ic);
        ri_c{ic}(3,:)   = 0;
        
        % Compute IoT (omni) - UAV (UPA) beamsteering vectors
        A_c{ic} = get_as_UPA(ru_v(:,ic), ri_c{ic}, Mul);
    
        % Computing IoT-UAV Rice channels
        Hiu_c{ic} = get_hiu(ru_v(:,ic), ri_c{ic}, A_c{ic}, fiu, B);          % ALERT! I'm using 
    
        % Compute UAV-HAPS channels
        Auh_c{ic} = get_as_UH(ru_v(:,ic), rh, Mup, Mh);
        Huh_c{ic} = get_H_UH_AP( ru_v(:,ic), rh, lua, Auh_c{ic}, gh_ap(ic));
        
        % Compute UAV-LEO channels
        Aus_c{ic} = get_as_UH(ru_v(:,ic), rs, Mup, Ms);
        Hus_c{ic} = get_H_UH_AP( ru_v(:,ic), rs, lua, Aus_c{ic}, gs_ap(ic));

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
        di = (mTask_f - mTask_o)*rand(1,I_v(ic)) + mTask_o;

            % Cycles/bit
        ci = (cTask_f - cTask_o)*rand(1,I_v(ic)) + cTask_o;
    
            % Maximum delay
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
    

    
    epe = 1 - ept;
    
    % kapi = 1e-28;           % Switching capacitance of IoT device i
    %                             % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems
    % kapi = 1e-27;           % Switching capacitance of IoT device i
                                % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems
    % etau = 1e-4;            % Energy per bit for UAV
    %                             % Joint Offloading and Computing Optimization in Wireless Powered Mobile-Edge Computing Systems
    
    % etau = 1e-9;            % More sensible value, not gotten from anywhere
                                
    e_p = 1e-2;             % Helper variable to avoid divergence
    

    alg_adaptive = 0;       % Indicates if the greedy algorithm has adaptive computing resources or not (0 or 1)
    
    % Get all variable names in the current workspace
    vars = who;
    
    % Initialize an empty struct
    all_params = struct();
    
    % Loop over each variable and add it to the struct
    for i = 1:length(vars)
        var_name = vars{i};
        all_params.(var_name) = eval(var_name);  % Use eval to get the value of the variable
    end
    
    % rng('default')

end
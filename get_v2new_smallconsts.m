function fs_consts = get_v2new_smallconsts(bu, F, epe, ept, kapi, etau, ru, rs, Ti)
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);

    % First constants
    nei = ( ept*di.*ci./ti )';
    nbi = ( epe*kapi*di.*ci )';
    niu = ( epe*etau*di )';
    nij = ept*di./ti';
    mus = ( ept*2*norm(ru-rs)./((3e8)*ti ) )';

    % Fractional constants decision-computation
    
    iF = 1./F;
    iF(F==0) = 0;
    
    rii = bu(:,1).*iF(:,1);
    riu = bu(:,1).*iF(:,2);
    rih = bu(:,2).*iF(:,3);
    riuh = bu(:,2).*iF(:,2);
    ris = bu(:,3).*iF(:,4);
    rius = bu(:,3).*iF(:,2);
    
    fs_consts = struct(...
        'nei',    nei,...
        'nbi',    nbi,...
        'niu',    niu,...
        'nij',    nij,...
        'mus',    mus,...
        'rii',    rii,...
        'riu',    riu,...
        'rih',    rih,...
        'riuh',   riuh,...
        'ris',    ris,...
        'rius',   rius);
    

end
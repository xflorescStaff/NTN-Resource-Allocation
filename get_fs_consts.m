function [nei, nbi, niu, nij, mus] = get_fs_consts(epe, ept, kapi, etau, ru, rs, Ti)
    
    di = Ti(1,:);
    ci = Ti(2,:);
    ti = Ti(3,:);
    
   % First constants
    nei = ( ept*di.*ci./ti )';
    nbi = ( epe*kapi*di.*ci )';
    niu = ( epe*etau*di )';
    nij = ept*di./ti';
    mus = ( ept*2*norm(ru-rs)./((3e8)*ti ) )';


end
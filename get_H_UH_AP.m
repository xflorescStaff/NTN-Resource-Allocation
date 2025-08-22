function Huh = get_H_UH_AP(ru, rh, lua, Auh, g_ap)
    
    duh     = norm(ru-rh);
    Huh     = g_ap*(lua/(4*pi*duh))*Auh;
    
end

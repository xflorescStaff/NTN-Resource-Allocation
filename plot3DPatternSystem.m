function ax = plot3DPatternSystem(w, NantDim, u, p, pu, ax)
    ri      = p-u;               
    di      = sqrt(sum(ri.^2,2));
	
    sig_i               = sign(ri(:,1));
	sig_i(sig_i==0)     = 1;
    phi_t               = sig_i .* acos( ri(:,2)./sqrt( ri(:,1).^2 + ri(:,2).^2 )    );
    phi_t(isnan(phi_t)) = 0;
    theta_t             = acos(-ri(:,3)./di);
    
    
    phi     = -pi:0.01:pi;
    theta   = -pi/2:0.01:pi/2;
    
    [P,T]   = meshgrid(phi, theta);
    
    phij    = P(:);
    thetaj  = T(:);

    BFexpX = exp(-1j*pi*(0:NantDim-1).*( sin(thetaj).*sin(phij) ));
    BFexpY = exp(-1j*pi*(0:NantDim-1).*( sin(thetaj).*cos(phij) ));

    BFexpX = reshape(BFexpX, [size(BFexpX,1), size(BFexpX,2), 1]);
    BFexpY = reshape(BFexpY, [size(BFexpY,1), 1, size(BFexpY,2)]);

    BFexpPh = BFexpX.*BFexpY;
    G = transpose(reshape(BFexpPh, [size(BFexpPh,1), size(BFexpPh,2)*size(BFexpPh,3)]));
    
    Rz = (u(3)*0.5)*transpose( w'*G)/max(transpose( w'*G));
    
    X = abs(Rz).*sin(thetaj).*sin(phij);
    Y = abs(Rz).*sin(thetaj).*cos(phij);
    Z = abs(Rz).*cos(thetaj);
    
   
    Rmax = max(abs(Rz))*1.5;
    Rmax = u(3)*1.5;
    rt = 0:0.01:Rmax;
    xt = rt*sin(theta_t)*sin(phi_t);
    yt = rt*sin(theta_t)*cos(phi_t);
    zt = rt*cos(theta_t);
    
    figure = ax;
    hold off
    
    plot3(X+u(1),Y+u(2),-Z+u(3))
    hold on
    grid on
    plot3(pu(1,:),pu(2,:),pu(3,:), 'x' )
    plot3(xt+u(1),yt+u(2),-zt+u(3), 'LineWidth',3)
    view(45,45)
    xlabel('x')
    ylabel('y')
    zlabel('z')
    axis equal

end
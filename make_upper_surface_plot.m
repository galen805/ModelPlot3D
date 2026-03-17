function make_upper_surface_plot(X,Y,Zb,Ztop,Field3D,Zvec,levels,cmap,cbarLabel,titleStr,viewAng,alphaVal,z_bounds)

    [nx_sub, ny_sub, ~] = size(Field3D);

    figure
    set(gcf,'Position',[200 200 700 500])
    hold on

    bathy_gray = [0.8 0.8 0.8];
    wall_gray  = [0.7 0.7 0.7];

    % mask land and places where cutoff is below the bottom
    Ztop_plot = Ztop;
    Ztop_plot(Zb <= 0) = NaN;
    Ztop_plot(Ztop_plot > Zb) = NaN;

    %% surface colored by field at cutoff depth
    Csurf = NaN(nx_sub, ny_sub);

    for ii = 1:nx_sub
        for jj = 1:ny_sub
            zt = Ztop_plot(ii,jj);
            if isnan(zt), continue, end

            prof = squeeze(Field3D(ii,jj,:));
            if all(isnan(prof)), continue, end

            Csurf(ii,jj) = interp1(Zvec, prof, zt, 'linear', NaN);
        end
    end

    %% bathymetry
    surf(X,Y,Zb,'FaceColor',bathy_gray,'EdgeColor','none')

    bathy_contours = 0:200:max(Zb(:),[],'omitnan');
    contour3(X,Y,Zb,bathy_contours,'k','LineWidth',1.5)

    %% colored cutoff surface
    surf(X,Y,Ztop_plot,Csurf, ...
    'FaceColor','interp', ...
    'EdgeColor','none', ...
    'FaceAlpha', alphaVal)

    %% contours on upper surface
    top_contours = 0:50:max(Ztop_plot(:),[],'omitnan');
    contour3(X,Y,Ztop_plot,top_contours,'Color',[1 1 1],'LineWidth',1)

    %% bold outline on upper-surface edges
    edgeLW = 2.0;
    plot3(X(:,1),   Y(:,1),   Ztop_plot(:,1),   'k', 'LineWidth', edgeLW)
    plot3(X(:,end), Y(:,end), Ztop_plot(:,end), 'k', 'LineWidth', edgeLW)
    plot3(X(1,:),   Y(1,:),   Ztop_plot(1,:),   'k', 'LineWidth', edgeLW)
    plot3(X(end,:), Y(end,:), Ztop_plot(end,:), 'k', 'LineWidth', edgeLW)

    %% sidewalls colored by scalar
    nWallZ = 60;
    s = linspace(0,1,nWallZ);

    plot_wall = @(x_edge,y_edge,zt_edge,zb_edge,F_edge) ...
        plot_scalar_wall(x_edge,y_edge,zt_edge,zb_edge,F_edge,Zvec,s,nWallZ,alphaVal);

    % south
    plot_wall(X(:,1),Y(:,1),Ztop_plot(:,1),Zb(:,1),squeeze(Field3D(:,1,:)));

    % north
    plot_wall(X(:,end),Y(:,end),Ztop_plot(:,end),Zb(:,end),squeeze(Field3D(:,end,:)));

    % west
    plot_wall(X(1,:).',Y(1,:).',Ztop_plot(1,:).',Zb(1,:).',squeeze(Field3D(1,:,:)));

    % east
    plot_wall(X(end,:).',Y(end,:).',Ztop_plot(end,:).',Zb(end,:).',squeeze(Field3D(end,:,:)));

    %% outer bathymetry walls
    z_bottom = max(Zb(:),[],'omitnan');

    fill3([X(:,1);flipud(X(:,1))], ...
          [Y(:,1);flipud(Y(:,1))], ...
          [Zb(:,1);z_bottom*ones(size(Zb(:,1)))], ...
          wall_gray,'EdgeColor','k','LineWidth',2)

    fill3([X(:,end);flipud(X(:,end))], ...
          [Y(:,end);flipud(Y(:,end))], ...
          [Zb(:,end);z_bottom*ones(size(Zb(:,end)))], ...
          wall_gray,'EdgeColor','k','LineWidth',2)

    fill3([X(1,:) fliplr(X(1,:))], ...
          [Y(1,:) fliplr(Y(1,:))], ...
          [Zb(1,:) z_bottom*ones(size(Zb(1,:)))], ...
          wall_gray,'EdgeColor','k','LineWidth',2)

    fill3([X(end,:) fliplr(X(end,:))], ...
          [Y(end,:) fliplr(Y(end,:))], ...
          [Zb(end,:) z_bottom*ones(size(Zb(end,:)))], ...
          wall_gray,'EdgeColor','k','LineWidth',2)

    %% corner posts
    cornerLW = 2.0;
    corner_ij = [1 1; nx_sub 1; 1 ny_sub; nx_sub ny_sub];

    for cc = 1:size(corner_ij,1)
        ii = corner_ij(cc,1);
        jj = corner_ij(cc,2);

        zb = Zb(ii,jj);
        zt = Ztop_plot(ii,jj);

        if isnan(zb) || isnan(zt), continue, end

        zt = min(zt, zb);

        plot3([X(ii,jj) X(ii,jj)], ...
              [Y(ii,jj) Y(ii,jj)], ...
              [zt zb], 'k-', 'LineWidth', cornerLW)
    end

    %% cosmetics
    zlim([0 z_bottom])
    set(gca,'ZDir','reverse')
    xlabel('Longitude')
    ylabel('Latitude')
    zlabel('Depth (m)')
    view(viewAng)
    axis tight
    grid on
    box on
    set(gca,'FontSize',16)
    title(titleStr)


    discreteColorbar(gca, levels, cmap, 'eastoutside', cbarLabel, 2);

end
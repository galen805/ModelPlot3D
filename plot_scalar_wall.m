function plot_scalar_wall(x_edge,y_edge,zt_edge,zb_edge,F_edge,Zvec,s,nWallZ,alphaVal)

    x_edge = x_edge(:);
    y_edge = y_edge(:);
    zt_edge = zt_edge(:);
    zb_edge = zb_edge(:);

    N = length(x_edge);

    Xw = repmat(x_edge,1,nWallZ);
    Yw = repmat(y_edge,1,nWallZ);
    Zw = NaN(N,nWallZ);
    Cw = NaN(N,nWallZ);

    for ii = 1:N
        zt = zt_edge(ii);
        zb = zb_edge(ii);

        if isnan(zt) || isnan(zb) || zb <= 0, continue, end

        % make sure upper surface is shallower than bathymetry
        zt = min(zt, zb);

        zline = zt + s.*(zb - zt);
        Zw(ii,:) = zline;

        prof = squeeze(F_edge(ii,:));
        prof = prof(:);

        if all(isnan(prof)), continue, end

        ctmp = interp1(Zvec, prof, zline, 'linear', NaN);

        % extend deepest valid value down to the bottom
        good = ~isnan(ctmp);
        if any(good)
            lastGood = find(good,1,'last');
            ctmp(lastGood:end) = ctmp(lastGood);
        end

        Cw(ii,:) = ctmp;
    end

    surf(Xw,Yw,Zw,Cw, ...
    'FaceColor','interp', ...
    'EdgeColor','none', ...
    'FaceAlpha', alphaVal)

end
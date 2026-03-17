% 3D model output plotter
% plots slices of a 3D model field, 
clear; clc; close all

% requirements:
%   cmocean for colorbar construction
addpath(genpath('/Users/galenwilcox/Documents/MATLAB/cmocean'))

% load sample fields
% contains: data file (Nx,Ny,Nz), bathymetry file (Nx,Ny), and coordinates (X,Y,Z)
% assumes Z is positive downwards
load sample_fields.mat

%% specify bounds
lat_bounds = [min(latc), max(latc)];
lon_bounds = [min(lonc), max(lonc)];

Nx = length(lonc);
Ny = length(latc);
Nz = length(zc);

cutoff_surface = 100 * ones(Nx,Ny);   % positive downward
viewAngle = [220 35];
alphaVal = 1; % transparency

Field3D = init_T_file; % initial condition
field_name = '3D Temperature Data';
field_units = '\circC';
levels = -2:0.25:2;
cmap = cmocean('thermal');


% % later time output example
% lat_bounds = [-74.5, -72];
% Field3D = Tfile;
% cutoff_surface = 400 * ones(Nx,Ny);


%% create grids and subset data

% horizontal grids
[lat_grid, lon_grid] = meshgrid(latc, lonc);

% optional subset
lon_mask = lonc >= lon_bounds(1) & lonc <= lon_bounds(2);
lat_mask = latc >= lat_bounds(1) & latc <= lat_bounds(2);

X = lon_grid(lon_mask, lat_mask);
Y = lat_grid(lon_mask, lat_mask);
Zb = bathy_combined(lon_mask, lat_mask);
Ztop = cutoff_surface(lon_mask, lat_mask);
Field3D = Field3D(lon_mask, lat_mask, :);

%% make and save plot
make_upper_surface_plot( ...
    X, Y, Zb, Ztop, Field3D, zc, ...
    levels, cmap, field_units, ...
    field_name, ...
    viewAngle, ...
    alphaVal );

exportgraphics(gcf,sprintf('plots/%s3D.png',field_name),'Resolution',300)
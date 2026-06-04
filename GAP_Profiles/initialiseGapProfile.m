%  GapProfile = initialiseGapProfile()
%
%  DESCRIPTION
%  Initialises a GAPPROFILE structure containing geographic positions, 
%  relative distances and angles, geoacoustic data for each horizontal
%  transect and seabed layer. The structure is initialised with empty values.
%
%  INPUT VARIABLES
%  - None
%
%  OUTPUT VARIABLES
%  - GapProfile (level 1): one-element geoacoustic profile structure with 
%    the fields
%    # latitude: geographic latitude of source location (deg).
%    # longitude: geographic longitude of source location (deg).
%    # region: geographic sea region. Used by getGeoacousticProfiles.m for
%      a finer estimation of the sediment properties. There are two 
%      options: 'continent' for simulations within the continental margins
%      (shelf, slope, and rise), and 'ocean' for simulations in the open 
%      ocean.
%    # bearing: geographic angle of the transect (0 = North, 90 = East).
%    # Slices: see below.
%
%  - Slices (level 2): multi-element structure containing the vertical 
%    cross-section of the geoacoustic profile at the specified bearing. 
%    Each element corresponds to one range point. Its fields are:
%    # range: horizontal distance from the source (m).
%    # Layers: see below.
%
%  - Layers (level 3): multi-element structure containing the geoacoustic
%    profile at the specified range for a given layer. It consists of 
%    fields:
%    # name: layer name ('water' always).
%    # isHalfSpace: TRUE if the layer is half space (TRUE always).
%    # depth: vector of profile depths, referred to the air-water 
%      interface (m).
%    # rmsRoughness: root-mean-square roughness of the layer's top
%      interface (m). This scalar is used to estimate the amount of energy 
%      propagated in the specular direction.
%    # depth: vector of depths referred to the top of the layer (m).
%    # comprSpeed: vector of compressional velocities at the specified
%      layer depths (m s-1).
%    # comprSpeed: vector of shear velocities at the specified layer 
%      depths (m s-1).
%    # density: vector of densities at the specified layer depths (kg m-3).
%    # comprAtten: vector of compressional attenuations at the specified
%      layer depths (dB wavelength-1).
%    # shearAtten: vector of shear attenuations at the specified layer 
%      depths (dB wavelength-1).
%    
%  FUNCTION DEPENDENCIES
%  - None
%
%  LIBRARY DEPENDENCIES
%  - None
%  
%  FUNCTION CALLS
%  1. GapProfile = initialiseGapProfile()
   
%  VERSION 2.0
%  Author: Guillermo Jimenez Arranz
%  Date: 28 Nov 2025
%  - Changed structure to include two substructures: Slices and Layers.
%
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  18 Nov 2025

function GapProfile = initialiseGapProfile()

Layers = struct(...
    'name', [], ...
    'isHalfSpace', [], ...
    'rmsRoughness', [],...
    'depth', [], ...
    'comprSpeed', [], ...
    'shearSpeed', [], ...
    'density', [] , ...
    'comprAtten', [], ...
    'shearAtten', []);

Slices = struct(...
    'range', [], ...
    'Layers', Layers);

GapProfile = struct(...
    'latitude', [], ...
    'longitude', [], ...
    'region', [], ...
    'bearing', [], ...
    'Slices', Slices);

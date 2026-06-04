%  SbdProfile = initialiseSbdProfile()
%
%  DESCRIPTION
%  Initialises a SBDPROFILE structure containing geographic positions, 
%  relative distances and angles, and seabed data for each horizontal
%  transect and seabed layer. 
%
%  INPUT VARIABLES
%  - None
%
%  OUTPUT VARIABLES
%  - SbdProfile (level 1): one-element seabed profile structure with the 
%    fields
%    # latitude: geographic latitude of source location (deg).
%    # longitude: geographic longitude of source location (deg).
%    # bearing: geographic angle of the transect (0 = North, 90 = East).
%    # Slices: see below.
%
%  - Slices (level 2): multi-element structure containing the vertical 
%    cross-section of the seabed profile at the specified bearing. 
%    Each element corresponds to one range point. Its fields are:
%    # range: horizontal distance from the source (m).
%    # Layers: see below.
%
%  - Layers (level 3): multi-element structure containing the seabed
%    profile at the specified range. It consists of fields:
%    # name: layer name ('water' always).
%    # isHalfSpace: TRUE if the layer is half space (TRUE always).
%    # rmsRoughness: root-mean square roughness of the layer (m).
%    # type: layer type (1 = sediment, 2 = rock).
%    # composition: composition of the sediment or rock. For sediments 
%      (TYPE = 1), the composition refers to the grain size from coarsest
%      (1 = coarse sand) to thinnest (10 = clay). With sediments, you can 
%      use a value of -1 for an automatic estimation of the COMPOSITION 
%      using the sediment type dataset from Dutkiewicz et al (2015). For 
%      rocks (TYPE = 2), the composition identifies the rock itself and 
%      its meaning depends on the rock's origin. For example, COMPOSITION 
%      = 1 may refer to conglomerate (sedimentary), amphibolite 
%      (metamorphic) or basalt (igneous) depending on ORIGIN. Use the 
%      tables below to see the description for each COMPOSITION. Use Table 
%      (1) for TYPE = 1 (sediment) and Tables (3-5) for TYPE = 2 (rock).
%    # origin: origin of the sediment or rock. For sediments (TYPE = 1), 
%      the origin indicates the procedence (calcareous, terrigenous, 
%      siliceous, and transitional). With sediments, you can use a value 
%      of -1 for an automatic estimation of the ORIGIN using the sediment 
%      type dataset from Dutkiewicz et al (2015).For rocks (TYPE = 2), the 
%      origin indicates the rock type (sedimentary, metamorphic, igneous). 
%      Use the tables below to see the description for each ORIGIN. Use 
%      Table (1) for TYPE = 1 (sediment) and Table (2) for TYPE = 2 (rock).
%    # thickness: layer thickness [m].
%    
%  FUNCTION DEPENDENCIES
%  - None
%
%  LIBRARY DEPENDENCIES
%  - None
%  
%  FUNCTION CALLS
%  1. SbdProfile = initialiseSbdProfile()
   
%  VERSION 2.1
%  Author: Guillermo Jimenez Arranz
%  Date: 30 Nov 2025
%  - Add rmsRoughness field to the Layer substructure.
%
%  VERSION 2.0
%  Author: Guillermo Jimenez Arranz
%  Date: 27 Nov 2025
%  - Changed structure to include two substructures: Slices and Layers.
%
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  18 Nov 2025

function SbdProfile = initialiseSbdProfile()

Layers = struct(...
    'name', [], ...
    'isHalfSpace', [], ...
    'rmsRoughness', [], ...
    'type', [], ...
    'origin', [], ...
    'composition', [], ...
    'thickness', []);

Slices = struct(...
    'range', [], ...
    'Layers', Layers);

SbdProfile = struct(...
    'latitude', [], ...
    'longitude', [], ...
    'bearing', [], ...
    'Slices', Slices);


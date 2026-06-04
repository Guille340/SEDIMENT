%  SedThickProfile = initialiseSedThickProfile()
%
%  DESCRIPTION
%  Initialises a SEDTHICKPROFILE structure containing geographic positions, 
%  relative distances and angles, and sediment thickness data for each 
%  horizontal transect and seabed layer. 
%
%  INPUT VARIABLES
%  - None
%
%  OUTPUT VARIABLES
%  - SedThickProfile (level 1): one-element surface sediment type profile 
%    structure with the fields
%    # latitude: geographic latitude of source location (deg).
%    # longitude: geographic longitude of source location (deg).
%    # bearing: geographic angle of the transect (0 = North, 90 = East).
%    # range: vector of ranges (m).
%    # sedimentThickness: vector of sediment thicknesses.
%    
%  FUNCTION DEPENDENCIES
%  - None
%
%  LIBRARY DEPENDENCIES
%  - None
%  
%  FUNCTION CALLS
%  1. SedThickProfile = initialiseSedThickProfile()
  
%  VERSION 2.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  02 Dec 2025
%  - Simplify profile structure by getting rid of redundant fields.
%
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function SedThickProfile = initialiseSedThickProfile()

SedThickProfile = struct(...
    'latitude', [], ...
    'longitude', [], ...
    'bearing', [], ...
    'range', [], ...
    'sedimentThickness', []);

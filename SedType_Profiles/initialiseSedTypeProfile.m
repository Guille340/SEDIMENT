%  SedTypeProfile = initialiseSedTypeProfile()
%
%  DESCRIPTION
%  Initialises a SEDTYPEPROFILE structure containing geographic positions, 
%  relative distances and angles, and surface sediment type data for each 
%  horizontal transect and seabed layer. 
%
%  INPUT VARIABLES
%  - None
%
%  OUTPUT VARIABLES
%  - SedTypeProfile (level 1): one-element surface sediment type profile 
%    structure with the fields
%    # latitude: geographic latitude of source location (deg).
%    # longitude: geographic longitude of source location (deg).
%    # bearing: geographic angle of the transect (0 = North, 90 = East).
%    # range: vector of ranges (m).
%    # sedimentType: vector of surface sediment types. For details about
%      the type of sediment each number represents, see table below.
%
%  SURFACE SEDIMENT TYPES (DUTKIEWICZ ET AL., 2015)
%  ___________________________________________________________________________
%  sedimentType   Description
%             1	  Gravel and coarser
%             2	  Sand
%             3	  Silt
%             4	  Clay
%             5	  Calcareous ooze
%             6	  Radiolarian ooze
%             7	  Diatom ooze
%             8	  Sponge spicules
%             9	  Mixed calcareous/siliceous ooze
%            10	  Shells and coral fragments
%            11	  Ash and volcanic sand/gravel
%            12	  Siliceous mud
%            13	  Fine-grained calcareous sediment
%    
%  FUNCTION DEPENDENCIES
%  - None
%
%  LIBRARY DEPENDENCIES
%  - None
%  
%  FUNCTION CALLS
%  1. SedTypeProfile = initialiseSedTypeProfile()
  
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

function SedTypeProfile = initialiseSedTypeProfile()

SedTypeProfile = struct(...
    'latitude', [], ...
    'longitude', [], ...
    'bearing', [], ...
    'range', [], ...
    'sedimentType');


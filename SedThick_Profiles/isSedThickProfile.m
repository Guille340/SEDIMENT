%  isTrue = isDepthProfile(S)
%
%  DESCRIPTION
%  Returns TRUE if the input structure S is a multi-element bathymetry profile 
%  structure returned by GETDEPTHPROFILES. For details about the fields in
%  a DEPTHPROFILE structure, see INITIALISEDEPTHPROFILE.
%
%  INPUT VARIABLES
%  - S: input structure
%
%  OUTPUT VARIABLES
%  - isTrue: TRUE if S is a multi-element structure DEPTHPROFILE.
%     
%  FUNCTION DEPENDENCIES
%  - initialiseDepthProfile
%
%  LIBRARY DEPENDENCIES
%  - Depth_Profiles
%  
%  FUNCTION CALLS
%  1. isTrue = isDepthProfile(S)
%
%  See also initialiseDepthProfile
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function isTrue = isSedThickProfile(S)

isTrue = false; % initialise output to FALSE

% Verify Field Names in Layer 1
ProfileFields_valid = fieldnames(initialiseSedThickProfile);
ProfileFields = fieldnames(S);
flag_layer1 = all(ismember(ProfileFields_valid,ProfileFields)) ...
    && all(ismember(ProfileFields,ProfileFields_valid));

% Output
if flag_layer1
   isTrue = true; 
end

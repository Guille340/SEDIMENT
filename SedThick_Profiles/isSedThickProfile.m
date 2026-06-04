%  isTrue = isSedThickProfile(S)
%
%  DESCRIPTION
%  Returns TRUE if the input structure S is a sediment thickness profile 
%  structure returned by GETSEDTYPEPROFILES. For details about the
%  fields in a SEDTHICKPROFILE structure, see INITIALISESEDTHICKPROFILE.
%
%  The function works with a single- or multi-element input structure S.
%
%  INPUT VARIABLES
%  - S: input structure
%
%  OUTPUT VARIABLES
%  - isTrue: TRUE if S is a SEDTHICKPROFILE structure.
%     
%  FUNCTION DEPENDENCIES
%  - isSedThickProfile(S)
%
%  LIBRARY DEPENDENCIES
%  - SedThick_Profiles
%  
%  FUNCTION CALLS
%  1. isTrue = isSedThickProfile(S)
%
%  See also initialiseSedThickProfile
     
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function isTrue = isSedThickProfile(S)

isTrue = false; % initialise output to FALSE

% Verify Field Names in Layer 1
layer1Fields_valid = fieldnames(initialiseSedThickProfile);
layer1Fields = fieldnames(S);
flag_layer1 = all(ismember(layer1Fields_valid,layer1Fields)) ...
    && all(ismember(layer1Fields,layer1Fields_valid));

% Output
if flag_layer1
   isTrue = true; 
end

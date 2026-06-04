%  isTrue = isGapProfile(S)
%
%  DESCRIPTION
%  Returns TRUE if the input structure S is a geoacoustic profile 
%  structure returned by GETGAPPROFILES. For details about the fields in 
%  a GAPPROFILE structure, see INITIALISEGAPPROFILE.
%
%  The function works with a single- or multi-element input structure S.
%
%  INPUT VARIABLES
%  - S: input structure
%
%  OUTPUT VARIABLES
%  - isTrue: TRUE if S is a GAPPROFILE structure.
%     
%  FUNCTION DEPENDENCIES
%  - initialiseGapProfile
%
%  LIBRARY DEPENDENCIES
%  - GAP_Profiles
%  
%  FUNCTION CALLS
%  1. isTrue = isGapProfile(S)
%
%  See also initialiseGapProfile
   
%  VERSION 2.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  28 Nov 2025
%  - Included checks for levels 2 and 3 (Slices and Layers fields)
%
%  VERSION 1.1
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  11 Nov 2025
%  - Changed initialiseWaterProfile to initialiseHapProfile.
%  - Updated help.
%
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function isTrue = isGapProfile(S)

isTrue = false;

S_valid = initialiseGapProfile();

% Verify Field Names in Layer 1
layer1Fields_valid = fieldnames(S_valid);
layer1Fields = fieldnames(S);
flag_layer1 = all(ismember(layer1Fields_valid,layer1Fields)) ...
    && all(ismember(layer1Fields,layer1Fields_valid));

if flag_layer1
    layer2Fields_valid = fieldnames(S_valid.Slices);
    layer2Fields = fieldnames(S(1).Slices);
    flag_layer2 = all(ismember(layer2Fields_valid,layer2Fields)) ...
        && all(ismember(layer2Fields,layer2Fields_valid));

    if flag_layer2
        layer3Fields_valid = fieldnames(S_valid.Slices.Layers);
        layer3Fields = fieldnames(S(1).Slices(1).Layers);
        flag_layer3 = all(ismember(layer3Fields_valid,layer3Fields)) ...
            && all(ismember(layer3Fields,layer3Fields_valid));
    end

end

% Output
if flag_layer1 && flag_layer2 && flag_layer3
    isTrue = true;    
end
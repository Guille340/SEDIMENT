% function [composition, origin] = decodeSedType(sedType)
%
% DESCRIPTION
% Converts the sediment type (SEDTYPE) returned by Dutkiewicz et al (2015) 
% world's ocean sediment grid to the identifiers of the geological composition
% and origin of the layer (COMPOSITION, ORIGIN) consistent with the sediment 
% types in Hamilton (1980).
%
% COMPOSITION indicates the type of sediment based on grain size (e.g., sand, 
% silt, clay). ORIGIN indicates the type of sediment based on its origin 
% (e.g., terrigenous, biogenous calcareous, biogenous siliceous).
% 
% For a detailed description of the different values of COMPOSITION and 
% ORIGIN see the tables below. You can also find the conversion tables
% used by this function to obtain the most suitable COMPOSITION and ORIGIN
% based on Dutkiewicz's sediment type SEDTYPE.

% ___________________________________________________________________________
%   composition     Description
%             1     Coarse sand
%             2     Fine sand
%             3     Very fine sand
%             4     Silty sand
%             5     Sandy silt
%             6     Silt
%             7     Sand-silt-clay
%             8     Clayey silt
%             9     Silty clay
%            10     Clay

% ___________________________________________________________________________
%        origin     Description
%             1     Calcareous (biogenous, foraminifera)
%             2     Calcareous + terrigenous (transitional)
%             3     Terrigenous (land)
%             4     Terrigenous + siliceous (transitional)
%             5     Siliceous (biogenous, diatoms/radiolaria)

% DUTKIEWICZ ET AL. (2015)
% ___________________________________________________________________________
% sedType   Description
%       1	Gravel and coarser
%       2	Sand
%       3	Silt
%       4	Clay
%       5	Calcareous ooze
%       6	Radiolarian ooze
%       7	Diatom ooze
%       8	Sponge spicules
%       9	Mixed calcareous/siliceous ooze
%      10	Shells and coral fragments
%      11	Ash and volcanic sand/gravel
%      12	Siliceous mud
%      13	Fine-grained calcareous sediment

% DECODING TABLE (composition)
% ___________________________________________________________________________
%   composition     Description         sedType
%             1     Coarse sand         [1], [10], 11
%             2     Fine sand           [2], 10, [11]
%             3     Very fine sand      2, 11
%             4     Silty sand          2
%             5     Sandy silt          3
%             6     Silt                [3]
%             7     Sand-silt-clay      3, 12, 13
%             8     Clayey silt         4, 5, 6, 7, 8, 9, [12], [13]
%             9     Silty clay          [4], [5], [6], [7], [8], [9], 12, 13
%            10     Clay                4, 5, 6, 7, 8, 9
%
% NOTE: there is non-univocal relation between sedType and composition.
% The loosely described sedType from Dutkiewicz et al (2015) can fall within
% various layerMaterial categories from Hamilton (1980). A sedType values in 
% square brackets links sedType to the composition that most likely 
% represents it.


% DECODING TABLE (origin)
% ___________________________________________________________________________
% layerMaterial     Description                 sedType
%             1     Calcareous (biogenous)      5, 10
%             2     Calcareous + terrigenous    13
%             3     Terrigenous (land)          1, 2, 3, 4, 9, 11
%             4     Terrigenous + siliceous     12
%             5     Siliceous (biogenous)       6, 7, 8

function [composition, origin] = decodeSedType(sedType)

switch sedType
    case 1
        composition = 1;
        origin = 3;

    case 2
        composition = 2;
        origin = 3;

    case 3
        composition = 6;
        origin = 3;

    case 4 
        composition = 9;
        origin = 3;

    case 5
        composition = 9;
        origin = 1;

    case 6
        composition = 9;
        origin = 5;

    case 7
        composition = 9;
        origin = 5;

    case 8
        composition = 9;
        origin = 5;

    case 9
        composition = 9;
        origin = 3;

    case 10
        composition = 1;
        origin = 1;

    case 11
        composition = 2;
        origin = 3;

    case 12
        composition = 8;
        origin = 4;

    case 13
        composition = 8;
        origin = 2;
end
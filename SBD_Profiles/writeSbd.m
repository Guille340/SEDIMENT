% writeSbd(r, rmsRoughness, type, origin, composition, thickness, filePath)
%
% DESCRIPTION
% Write input seabed profile (R, TYPE, ORIGIN, COMPOSITION, THICKNESS) to 
% file FILEPATH.
%
% INPUT ARGUMENTS
% - r: vector of environment ranges in m.
% - rmsRoughness: cell array of root-mean square layer roughness values. 
%   Each cell element corresponds to one environment range and contains a
%   numeric vector with as many RMS roughness values as layers. 
%   RMSROUGHNESS is a floating point number.
% - type: cell array of layer types. Each cell element corresponds to one 
%   environment range and contains a numeric vector with as many seabed
%   type values as layers. TYPE is an integer identifying the type of 
%   layer (1 = sediment, 2 = rock).
% - origin: cell array of layer origins. Each cell element corresponds to 
%   one environment range and contains a numeric vector with as many 
%   seabed origin values as layers. ORIGIN is an integer identifying the 
%   origin of the sediment or rock. For sediments (TYPE = 1), the origin 
%   indicates the procedence (calcareous, terrigenous, siliceous, and 
%   transitional). With sediments, you can use a value of -1 for an 
%   automatic estimation of the ORIGIN using the sediment type dataset 
%   from Dutkiewicz et al (2015).For rocks (TYPE = 2), the origin 
%   indicates the rock type (sedimentary, metamorphic, igneous). Use the 
%   tables below to see the description for each ORIGIN. Use Table (1) for 
%   TYPE = 1 (sediment) and Table (2) for TYPE = 2 (rock).
% - composition: cell array of layer compositions. Each cell element 
%   corresponds to one environment range and contains a numeric vector 
%   with as many seabed composition values as layers. COMPOSITION is an 
%   integer identifying the composition of the sediment or rock. For 
%   sediments (TYPE = 1), the composition refers to the grain size from 
%   coarsest (1 = coarse sand) to thinnest (10 = clay). With sediments, 
%   you can use a value of -1 for an automatic estimation of the 
%   COMPOSITION using the sediment type dataset from Dutkiewicz et al 
%   (2015). For rocks (TYPE = 2), the composition identifies the rock 
%   itself and its meaning depends on the rock's origin. For example, 
%   COMPOSITION = 1 may refer to conglomerate (sedimentary), amphibolite 
%   (metamorphic) or basalt (igneous) depending on ORIGIN. Use the tables 
%   below to see the description for each COMPOSITION. Use Table (1) for 
%   TYPE = 1 (sediment) and Tables (3-5) for TYPE = 2 (rock).
% - thickness: cell array of layer thicknesses (m). Each cell element 
%   corresponds to one environment range and contains a numeric vector 
%   with as many thickness values as layers.
% - filePath: absolute path of the seabed file, including extension (.sbd).
%
% OUTPUT ARGUMENTS
% - None
%
%  PARAMETER DESCRIPTION
% 
%  Table (1) TYPE = 1 (sediment)
%  ___________________________________________________________________________
%         ORIGIN     Description
%             -1     Auto
%              1     Calcareous (biogenous, foraminifera)
%              2     Calcareous + terrigenous (transitional)
%              3     Terrigenous (land)
%              4     Terrigenous + siliceous (transitional)
%              5     Siliceous (biogenous, diatoms/radiolaria)
% 
%    COMPOSITION     Description
%             -1     Auto
%              1     Coarse sand
%              2     Fine sand
%              3     Very fine sand
%              4     Silty sand
%              5     Sandy silt
%              6     Silt
%              7     Sand-silt-clay
%              8     Clayey silt
%              9     Silty clay
%             10     Clay
% 
% 
%  Table (2) TYPE = 2 (rock)
%  ___________________________________________________________________________
%         ORIGIN     Description
%              1     Sedimentary
%              2     Metamorphic
%              3     Igneous
% 
%  Table (3) TYPE = 2 (rock), ORIGIN = 1 (sedimentary)
%  ___________________________________________________________________________
%    COMPOSITION     Description         Material
%              1     Conglomerate        Terrigenous
%              2     Sandstone           Terrigenous
%              3     Siltstone           Terrigenous
%              4     Claystone           Terrigenous
%              5     Shale               Terrigenous
%              6     Chalk               Calcareous        
%              7     Limestone           Calcareous
%              8     Dolomite            Calcareous
%              9     Calcite             Calcareous
%             10     Oolite              Calcareous (typ.)
%             11     Chert               Siliceous
% 
%  Table (4) TYPE = 2 (rock), ORIGIN = 2 (metamorphic)
%  ___________________________________________________________________________
%    COMPOSITION     Description         Material
%              1     Amphibolite         Basalt (typ.)
%              2     Gneiss              Varied
%              3     Marble              Calcareous
%              4     Quartzite           Siliceous
%              5     Schist              Varied
%              6     Slate               Terrigenous (from shale)
% 
%  Table (5) TYPE = 2 (rock), ORIGIN = 3 (igneous)
%  ___________________________________________________________________________
%    COMPOSITION     Description         Material
%              1     Basalt              Mafic
%              2     Diabase             Mafic
%              3     Gabbro              Mafic
%              4     Norite              Mafic
%              5     Andesite            Intermediate
%              6     Diorite             Intermediate        
%              7     Granite             Felsic
%              8     Quartz              Felsic
%              9     Rhyolite            Felsic
%             10     Syenite             Felsic
%             11     Tonalite            Felsic
%             12     Dunite              Ultramafic
%             13     Peridotite          Ultramafic

function writeSbd(r, rmsRoughness, type, origin, composition, thickness, filePath)

% Check input
if ~isnumeric(r) || ~isvector(r) || ~all(diff(r))
    error('R must be a numeric stricty monotonically increasing vector.')
end
if ~iscell(rmsRoughness) || ~all(cellfun(@isnumeric, rmsRoughness)) || length(rmsRoughness) ~= length(r)
    error('TYPE must be a cell array of same length as R, with each cell containing a numeric array.')
end
if ~iscell(type) || ~all(cellfun(@isnumeric, type)) || length(type) ~= length(r)
    error('TYPE must be a cell array of same length as R, with each cell containing a numeric array.')
end
if ~iscell(origin) || ~all(cellfun(@isnumeric, origin)) || length(origin) ~= length(r)
    error('ORIGIN must be a cell array of same length as R, with each cell containing a numeric array.')
end
if ~iscell(composition) || ~all(cellfun(@isnumeric, composition)) || length(composition) ~= length(r)
    error('COMPOSITION must be a cell array of same length as R, with each cell containing a numeric array.')
end
if ~iscell(thickness) || ~all(cellfun(@isnumeric, thickness)) || length(thickness) ~= length(r)
    error('THICKNESS must be a cell array of same length as R, with each cell containing a numeric array.')
end

% Create *.sbd file
nRanges = length(r);
fid = fopen(filePath,'w');
if fid ~= -1
    for n = 1:nRanges
        % Seabed profile for current environment
        r_n = r(n);
        rmsRoughness_n = rmsRoughness{n}(:);
        type_n = type{n}(:);
        origin_n = origin{n}(:);
        composition_n = composition{n}(:);
        thickness_n = thickness{n}(:);

        % Remove NaNs
        isValid = ~isnan(rmsRoughness_n) & ~isnan(type_n) ...
            & ~isnan(origin_n) & ~isnan(composition_n) ...
            & ~isnan(thickness_n);
        rmsRoughness_n = rmsRoughness_n(isValid);
        type_n = type_n(isValid);
        origin_n = origin_n(isValid);
        composition_n = composition_n(isValid);
        thickness_n = thickness_n(isValid);

        % Write current SBD profile
        nlayers = length(thickness_n);
        fprintf(fid,'%0.1f %d\r\n', r_n, nlayers);
        data = [rmsRoughness_n, type_n, origin_n, composition_n, thickness_n]';
        fprintf(fid,'%0.1f %d %d %d %0.1f\n', data);
    end
    fclose(fid);      
end

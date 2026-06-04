% [r, rmsRoughness, type, origin, composition, thickness, fstatus] = readSbd(filePath)
%
% DESCRIPTION
% Read input seabed file FILEPATH (.sbd) to output variables TYPE, ORIGIN,
% COMPOSITION, and THICKNESS. TYPE, ORIGIN, COMPOSITION, and THICKNESS are
% cell arrays with as many elements as environments.
%
% INPUT ARGUMENTS
% - filePath: absolute path of the seabed file, including extension (.sbd).
%
% OUTPUT ARGUMENTS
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
% - fstatus: reading status of the file.
%   ¬ -1: the file could not be read.
%   ¬  0: the file could be read but the format of the seabed file is incorrect.
%   ¬  1: the file could be read and the format of the seabed file is correct.
%
% SEABED FILE FORMAT (.sbd)
% 
% ### Format ###
% 
% <ENVRANGE_(1)> <NLAYERS_(1)>
% <TYPE_(1)> <ORIGIN_(1)> <COMPOSITION_(1)> <THICKNESS_(1)>
% <TYPE_(2)> <ORIGIN_(2)> <COMPOSITION_(2)> <THICKNESS_(2)>
% … [repeat for each layer in the current environment]
% <TYPE_(NLAYERS_(1))> <ORIGIN_(NLAYERS_(1))> <COMPOSITION_(NLAYERS_(1))> <THICKNESS_(NLAYERS_(1))>
% <ENVRANGE_(2)> <NLAYERS_(2)>
% <TYPE_(1)> <ORIGIN_(1)> <COMPOSITION_(1)> <THICKNESS_(1)>
% <TYPE_(2)> <ORIGIN_(2)> <COMPOSITION_(2)> <THICKNESS_(2)>
% … [repeat for each layer in the current environment]
% <TYPE_(NLAYERS_(2))> <ORIGIN_(NLAYERS_(2))> <COMPOSITION_(NLAYERS_(2))> <THICKNESS_(NLAYERS_(2))>
% 
% … [repeat for each environment]
% 
% <ENVRANGE_(NENVS)> <NLAYERS_(NENVS)>
% <TYPE_(1)> <ORIGIN_(1)> <COMPOSITION_(1)> <THICKNESS_(1)>
% <TYPE_(2)> <ORIGIN_(2)> <COMPOSITION_(2)> <THICKNESS_(2)>
% … [repeat for each layer in the current environment]
% <TYPE_(NLAYERS_(NENVS))> <ORIGIN_(NLAYERS_(NENVS))> <COMPOSITION_(NLAYERS_(NENVS))> <THICKNESS_(NLAYERS_(NENVS))>
% 
% ### Explanation of Variables ###
%
% <ENVRANGE_(M)>: environment range of index M.
% <NLAYERS_(M)>: number of layers in current environment range of index M. 
%  NOTE: the number of layers is the same for all environments and azimuths.
% <TYPE_(N)>: sediment type at <LAYER_(N)> in current environment.
% <ORIGIN_(N)>: origin of <LAYER_(N)> in current environment.
% <COMPOSITION_(N)>: composition of <LAYER_(N)> in current environment.
% <THICKNESS(N)>: thickness of <LAYER_(N)> in current environment. 
% (NENVS): total number of environments in .sbd file.
%
% ### Example of .sbd Format ###
%
%     0 2		    Line 1
%     1 2 3 1000	Line 2
%     2 1 2 Inf	    Line 3
%     5000 2		Line 4
%     1 2 3 500	    Line 5
%     2 1 2 Inf	    Line 6
% 
% Lines 1-3: environment 1 (range 0 m)
% ~ Line 1: header of environment 1 (range 0 m, 2 layers)
% ~ Lines 2-4: body of environment 1 (1 finite layer, 1 half space)
% 
% Lines 4-6: environment 2 (range 5000 m)
% ~ Line 4: header of environment 2 (range 5000 m, 2 layers)
% ~ Lines 5-6: body of environment 2 (1 finite layer, 1 half space)
%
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
%

function [r, rmsRoughness, type, origin, composition, thickness, fstatus] = readSbd(filePath)

% Open the .sbd file in 'read' mode
fid = fopen(filePath,'r');
fstatus = -1;

% Initialise profile to empty arrays
r = [];
rmsRoughness = [];
type = [];
origin = [];
composition = [];
thickness = [];

if fid ~= -1
    
    % Initialise variables
    fstatus = 1;
    cnt = 1;

    % Read and check header of first environment
    line = fgetl(fid);
    if line ~= -1 % not end of file
        % Read header
        tokens = strsplit(strtrim(line));
        header = str2double(tokens);
    
        % Check number of elements in header
        nelem = sum(~isnan(header));
        if nelem ~= 2
            fstatus = 0;
        end
    end

    % Early end of file (nlayers higher than real)
    if feof(fid)
        fstatus = 0;
    end

    % Read file recursively
    while ~feof(fid) && fstatus

        % Extract data for current environment
        nlayers = header(2);
        data = zeros(nlayers, 5);
        for m = 1:nlayers
            line = fgetl(fid);
            if line ~= -1 % no early end of file
                % Read layer
                tokens = strsplit(strtrim(line));
                layer = str2double(tokens);

                % Check number of elements in layer
                nelem = sum(~isnan(layer));
                if nelem == 5
                    data(m,:) = layer;
                else
                    fstatus = 0;
                    break
                end
            else % early end of file
                fstatus = 0;
                break
            end
        end

        if fstatus
            % Store data
            r(cnt) = header(1);
            rmsRoughness{cnt} = data(:,1);
            type{cnt} = data(:,2);
            origin{cnt} = data(:,3);
            composition{cnt} = data(:,4);
            thickness{cnt} = data(:,5);
    
            % Read and check header of next environment
            line = fgetl(fid);
            if line ~= -1 % not end of file
                % Read header
                tokens = strsplit(strtrim(line));
                header = str2double(tokens);
    
                % Check number of elements in header
                nelem = sum(~isnan(header));
                if nelem ~= 2
                    fstatus = 0;
                end
    
                % Increase count
                cnt = cnt + 1;
            end
        end
    end
    % If end of file not reached (nlayers lower than real)
    if ~feof(fid)
        fstatus = 0;
    end

    % Close file
    fclose(fid);
end
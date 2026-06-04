% [r, rmsRoughness, depth, comprSpeed, shearSpeed, density, ...
%    comprAtten, shearAtten, fstatus] = readGap(filePath)
%
% DESCRIPTION
% Read input geoacoustic profiles file FILEPATH (.gap) to output variables 
% RMSROUGHNESS, DEPTH, COMPRSPEED, SHEARSPEED, DENSITY, COMPRATTEN, and
% SHEARATTEN. These variables are cell arrays with as many elements as 
% ranges points are in R, with each cell containing a cell array with as
% many elements as layers.
%
% INPUT ARGUMENTS
% - filePath: absolute path of the geoacoustic profiles file, including 
%   extension (.gap).
%
% OUTPUT ARGUMENTS
% - r: vector of environment ranges in m.
% - rmsRoughness: cell array of layer root-mean square roughness values 
%   (m). Each cell element corresponds to one environment range, and 
%   contains a numeric array with as many elements as layers.
% - depth: cell array of depths relative to the top of the layer (m). Each 
%   cell element corresponds to one environment range, and contains a 
%   cell array with as many elements as layers, with each cell containing
%   a numeric array.
% - comprSpeed: cell array of compressional speeds (m s-1). Each cell 
%   element corresponds to one environment range, and contains a cell 
%   array with as many elements as layers, with each cell containing a 
%   numeric array.
% - shearSpeed: cell array of shear speeds (m s-1). Each cell element 
%   corresponds to one environment range, and contains a cell array with 
%   as many elements as layers, with each cell containing a numeric array.
% - density: cell array of densities (kg m-3). Each cell element 
%   corresponds to one environment range, and contains a cell array with 
%   as many elements as layers, with each cell containing a numeric array.
% - comprAtten: cell array of compressional attenuations (dB wavelength-1).
%   Each cell element corresponds to one environment range, and contains a 
%   cell array with as many elements as layers, with each cell containing 
%   a numeric array.
% - shearAtten: cell array of shear attenuations (dB wavelength-1). Each 
%   cell element corresponds to one environment range, and contains a cell 
%   array with as many elements as layers, with each cell containing a 
%   numeric array.
% - fstatus: reading status of the file.
%   ¬ -1: the file could not be read.
%   ¬  0: the file could be read but the format of the seabed file is incorrect.
%   ¬  1: the file could be read and the format of the seabed file is correct.
%
% GEOACOUSTIC PROFILES FILE FORMAT (.gap)
% 
% ### Format ###
% 
% <ENVRANGE_(1)> <NLAYERS_(1)> # range 1
% <ROUGHNESS_(1)> <MAXDEPTH_(1)> <NDEPTHS_(1)> # range 1, layer 1
% <Z_(1)> <CP_(1)> <CS_(1)> <RHO_(1)> <AP_(1)> <AS_(1)>
% <Z_(2)> <CP_(2)> <CS_(2)> <RHO_(2)> <AP_(2)> <AS_(2)>
% ...
% <Z_(NDEPTHS_(1))> <CP_(NDEPTHS_(1))> <CS_(NDEPTHS_(1))> <RHO_(NDEPTHS_(1))> <AP_(NDEPTHS_(1))> <AS_(NDEPTHS_(1))>
% <ROUGHNESS_(2)> <MAXDEPTH_(2)> <NDEPTHS_(2)> # range 1, layer 2
% <Z_(1)> <CP_(1)> <CS_(1)> <RHO_(1)> <AP_(1)> <AS_(1)>
% <Z_(2)> <CP_(2)> <CS_(2)> <RHO_(2)> <AP_(2)> <AS_(2)>
% ...
% <Z_(NDEPTHS_(2))> <CP_(NDEPTHS_(2))> <CS_(NDEPTHS_(2))> <RHO_(NDEPTHS_(2))> <AP_(NDEPTHS_(2))> <AS_(NDEPTHS_(2))>
% ...
% <ROUGHNESS_(NLAYERS_(1))> <MAXDEPTH_(NLAYERS_(1))> <NDEPTHS_(NLAYERS_(1))> # range 1, last layer
% <Z_(1)> <CP_(1)> <CS_(1)> <RHO_(1)> <AP_(1)> <AS_(1)>
% <Z_(2)> <CP_(2)> <CS_(2)> <RHO_(2)> <AP_(2)> <AS_(2)>
% ...
% <Z_(NDEPTHS_(NLAYERS_(1)))> <CP_(NDEPTHS_(NLAYERS_(1)))> <CS_(NDEPTHS_(NLAYERS_(1)))> <RHO_(NDEPTHS_(NLAYERS_(1)))> <AP_(NDEPTHS_(NLAYERS_(1)))> <AS_(NDEPTHS_(NLAYERS_(1)))>
%
% … [repeat for each environment]
%
% <ENVRANGE_(NENVS)> <NLAYERS_(NENVS)> # last range
% <ROUGHNESS_(1)> <MAXDEPTH_(1)> <NDEPTHS_(1)> # last range, layer 1
% <Z_(1)> <CP_(1)> <CS_(1)> <RHO_(1)> <AP_(1)> <AS_(1)>
% <Z_(2)> <CP_(2)> <CS_(2)> <RHO_(2)> <AP_(2)> <AS_(2)>
% ...
% <Z_(NDEPTHS_(1))> <CP_(NDEPTHS_(1))> <CS_(NDEPTHS_(1))> <RHO_(NDEPTHS_(1))> <AP_(NDEPTHS_(1))> <AS_(NDEPTHS_(1))>
% … [repeat for each layer in the current environment]
% <ROUGHNESS_(NLAYERS_(NENVS))> <MAXDEPTH_(NLAYERS_(NENVS))> <NDEPTHS_(NLAYERS_(NENVS))> # last range, last layer
% <Z_(1)> <CP_(1)> <CS_(1)> <RHO_(1)> <AP_(1)> <AS_(1)>
% <Z_(2)> <CP_(2)> <CS_(2)> <RHO_(2)> <AP_(2)> <AS_(2)>
% ...
% <Z_(NDEPTHS_(NLAYERS_(NENVS)))> <CP_(NDEPTHS_(NLAYERS_(NENVS)))> <CS_(NDEPTHS_(NLAYERS_(NENVS)))> <RHO_(NDEPTHS_(NLAYERS_(NENVS)))> <AP_(NDEPTHS_(NLAYERS_(NENVS)))> <AS_(NDEPTHS_(NLAYERS_(NENVS)))>
% 
% ### Explanation of Variables ###
%
% <ENVRANGE_(M)>: environment range of index M.
% <NLAYERS_(M)>: number of layers in current environment range of index M. 
%  NOTE: the number of layers is the same for all environments and azimuths.
% <ROUGHNESS_(N)>: RMS roughness of <LAYER_(N)> in current environment.
% <Z_(K)>: depth of <POINT_(K)> in current layer and environment.
% <CP_(K)>: compressional speed of <POINT_(K)> in current layer and environment.
% <CS_(K)>: shear speed of <POINT_(K)> in current layer and environment.
% <RHO_(K)>: density of <POINT_(K)> in current layer and environment.
% <AP_(K)>: compressional attenuation of <POINT_(K)> in current layer and environment.
% <AS_(K)>: shear attenuation of <POINT_(K)> in current layer and environment.
% (NENVS): total number of environments in .gap file.
%
% ### Example of .gap Format ###
%
%     0.0 2                         Line 1
%     0.0 200.0 2                   Line 2
%     0.0 1600 200 1700 1.0 2.0     Line 3
%     10.0 1650 250 1800 1.5 3.0    Line 4
%     0.0 0.0 1                     Line 5
%     0.0 1900 400 2000 1.0 2.0     Line 6
%     25.0 2                        Line 7
%     0.0 200.0 2                   Line 8
%     0.0 1600 200 1700 1.0 2.0     Line 9
%     10.0 1650 250 1800 1.5 3.0    Line 10
%     0.0 0.0 1                     Line 11
%     0.0 1900 400 2000 1.0 2.0     Line 12
% 
% Lines 1-6: range point 1 (0 m)
% ~ Line 1: header of range point 1 (0 m, 2 layers)
% ~ Line 3: header of layer 1, range point 1 (0 m roughness, 10 m max
%   depth, 2 depth points).
% ~ Lines 3-4: body of layer 1, range point 1 (two depth points)
% ~ Line 5: header of layer 2, range point 1 (0 m roughness, 0 m max
%   depth, 1 depth points, half space layer).
% ~ Line 6: body of layer 2, range point 1 (one depth points)
%
% Lines 7-12: range point 2 (25 m)
% ~ Line 7: header of range point 2 (0 m, 2 layers)
% ~ Line 8: header of layer 1, range point 2 (0 m roughness, 10 m max
%   depth, 2 depth points).
% ~ Lines 9-10: body of layer 1, range point 2 (two depth points)
% ~ Line 11: header of layer 2, range point 2 (0 m roughness, 0 m max
%   depth, 1 depth points, half space layer).
% ~ Line 12: body of layer 2, range point 2 (one depth points)
%

function [r, rmsRoughness, depth, comprSpeed, shearSpeed, density, ...
    comprAtten, shearAtten, fstatus] = readGap(filePath)

% Open the .gap file in 'read' mode
fid = fopen(filePath,'r');
fstatus = -1;

% Initialise profile to empty arrays
r = [];
rmsRoughness = [];
depth = [];
comprSpeed = [];
shearSpeed = [];
density = [];
comprAtten = [];
shearAtten = [];

if fid ~= -1
    
    % Initialise variables
    fstatus = 1;
    cnt = 1;

    % Read and check header of first range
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
        rmsRoughness_temp = zeros(nlayers, 1);
        depth_temp = repmat({}, nlayers, 1);
        comprSpeed_temp = repmat({}, nlayers, 1);
        shearSpeed_temp = repmat({}, nlayers, 1);
        density_temp = repmat({}, nlayers, 1);
        comprAtten_temp = repmat({}, nlayers, 1);
        shearAtten_temp = repmat({}, nlayers, 1);
        for m = 1:nlayers
            line = fgetl(fid);
            if line ~= -1 % no early end of file
                % Read layer header
                tokens = strsplit(strtrim(line));
                layer_header = str2double(tokens);

                % Check number of elements in layer header
                nelem = sum(~isnan(layer_header));
                if nelem == 3
                    rmsRoughness_temp(m) = layer_header(1);
                    maxDepth = layer_header(2); %#ok<NASGU>
                    npoints = layer_header(3);
                    
                    for n = 1:npoints
                        line = fgetl(fid);
                        if line ~= -1 % no early end of file
                            % Read layer point
                            tokens = strsplit(strtrim(line));
                            layer_point = str2double(tokens);
            
                            % Check number of elements in layer point
                            nelem = sum(~isnan(layer_point));
                            if nelem == 6
                                depth_temp{m}(n,1) = layer_point(1);
                                comprSpeed_temp{m}(n,1) = layer_point(2);
                                shearSpeed_temp{m}(n,1) = layer_point(3);
                                density_temp{m}(n,1) = layer_point(4);
                                comprAtten_temp{m}(n,1) = layer_point(5);
                                shearAtten_temp{m}(n,1) = layer_point(6);
                            else
                                fstatus = 0;
                                break
                            end
                        else % early end of file
                            fstatus = 0;
                            break
                        end
                    end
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
            r(cnt) = header(1);
            rmsRoughness{cnt} = rmsRoughness_temp;
            depth{cnt} = depth_temp;
            comprSpeed{cnt} = comprSpeed_temp;
            shearSpeed{cnt} = shearSpeed_temp;
            density{cnt} = density_temp;
            comprAtten{cnt} = comprAtten_temp;
            shearAtten{cnt} = shearAtten_temp;
    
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
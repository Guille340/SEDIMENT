% writeGap(r, rmsRoughness, depth, comprSpeed, shearSpeed, density, comprAtten, shearAtten, filePath)
%
% DESCRIPTION
% Write input geoacoustic profile (R, RMSROUGHNESS, DEPTH, COMPRSPEED, 
% SHEARSPEED, DENSITY, COMPRATTEN, SHEARATTEN) to file FILEPATH.
%
% INPUT ARGUMENTS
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
% - filePath: absolute path of the geoacoustic profiles file, including 
%   extension (.gap).
%
% OUTPUT ARGUMENTS
% - None

function writeGap(r, rmsRoughness, depth, comprSpeed, shearSpeed, ...
    density, comprAtten, shearAtten, filePath)

% Check input
if ~isnumeric(r) || ~isvector(r) || ~all(diff(r))
    error('R must be a numeric stricty monotonically increasing vector.')
end
if ~iscell(rmsRoughness) || ~all(cellfun(@isnumeric, rmsRoughness)) ...
        || length(rmsRoughness) ~= length(r)
    error(['RMSROUGHNESS must be a cell array of same length as R, with '...
        'each cell containing a numeric array.'])
end
if ~iscell(depth) || ~all(cellfun(@iscell, depth)) ...
        || ~all(cellfun(@(c) all(cellfun(@isnumeric, c)), depth)) ...
        || length(depth) ~= length(r)
    error(['DEPTH must be a cell array of same length as R, with '...
        'each cell containing a cell array, and each of these cells ' ...
        'containing a numeric array.'])
end
if ~iscell(comprSpeed) || ~all(cellfun(@iscell, comprSpeed)) ...
        || ~all(cellfun(@(c) all(cellfun(@isnumeric, c)), comprSpeed)) ...
        || length(comprSpeed) ~= length(r)
    error(['COMPRSPEED must be a cell array of same length as R, with '...
        'each cell containing a cell array, and each of these cells ' ...
        'containing a numeric array.'])
end
if ~iscell(shearSpeed) || ~all(cellfun(@iscell, shearSpeed)) ...
        || ~all(cellfun(@(c) all(cellfun(@isnumeric, c)), shearSpeed)) ...
        || length(shearSpeed) ~= length(r)
    error(['SHEARSPEED must be a cell array of same length as R, with '...
        'each cell containing a cell array, and each of these cells ' ...
        'containing a numeric array.'])
end
if ~iscell(density) || ~all(cellfun(@iscell, density)) ...
        || ~all(cellfun(@(c) all(cellfun(@isnumeric, c)), density)) ...
        || length(density) ~= length(r)
    error(['DENSITY must be a cell array of same length as R, with '...
        'each cell containing a cell array, and each of these cells ' ...
        'containing a numeric array.'])
end
if ~iscell(comprAtten) || ~all(cellfun(@iscell, comprAtten)) ...
        || ~all(cellfun(@(c) all(cellfun(@isnumeric, c)), comprAtten)) ...
        || length(comprAtten) ~= length(r)
    error(['COMPRATTEN must be a cell array of same length as R, with '...
        'each cell containing a cell array, and each of these cells ' ...
        'containing a numeric array.'])
end
if ~iscell(shearAtten) || ~all(cellfun(@iscell, shearAtten)) ...
        || ~all(cellfun(@(c) all(cellfun(@isnumeric, c)), shearAtten)) ...
        || length(shearAtten) ~= length(r)
    error(['SHEARATTEN must be a cell array of same length as R, with '...
        'each cell containing a cell array, and each of these cells ' ...
        'containing a numeric array.'])
end

% Create *.gap file
nRanges= length(r);
fid = fopen(filePath,'w');
if fid ~= -1
    for n = 1:nRanges
        % Geoacoustic profile for current environment
        nlayers_n = length(rmsRoughness{n});
        r_n = r(n);
        rmsRoughness_n = rmsRoughness{n};
        depth_n = depth{n};
        comprSpeed_n = comprSpeed{n};
        shearSpeed_n = shearSpeed{n};
        density_n = density{n};
        comprAtten_n = comprAtten{n};
        shearAtten_n = shearAtten{n};

        % Write current GAP profile
        fprintf(fid,'%0.1f %d\r\n', r_n, nlayers_n);
        for k = 1:nlayers_n

            % Convert to columns
            depth_k = depth_n{k}(:);
            comprSpeed_k = comprSpeed_n{k}(:);
            shearSpeed_k = shearSpeed_n{k}(:);
            density_k = density_n{k}(:);
            comprAtten_k = comprAtten_n{k}(:);
            shearAtten_k = shearAtten_n{k}(:);

            % Remove NaNs
            isValid = ~isnan(comprSpeed_k) & ~isnan(shearSpeed_k) ...
                & ~isnan(density_k) & ~isnan(comprAtten_k) ...
                & ~isnan(shearAtten_k);
            depth_k = depth_k(isValid);
            comprSpeed_k = comprSpeed_k(isValid);
            shearSpeed_k = shearSpeed_k(isValid);
            density_k = density_k(isValid);
            comprAtten_k = comprAtten_k(isValid);
            shearAtten_k = shearAtten_k(isValid);

            % Write layer
            maxDepth = depth_k(end);
            npoints = length(depth_k);
            fprintf(fid,'%0.1f %0.1f %d\r\n', rmsRoughness_n(k), maxDepth, npoints);
            data = [depth_k, comprSpeed_k, shearSpeed_k, density_k, ...
                comprAtten_k, shearAtten_k]';
            fprintf(fid,'%0.1f %0.1f %0.1f %0.1f %0.1f %0.1f\n', data);
        end
    end
    fclose(fid);      
end

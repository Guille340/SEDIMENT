function GapProfiles = readGapProfiles(filePaths, latitude, longitude, bearings, region)

% Build seabed profile structure from .sbd file
nFiles = length(filePaths);
GapProfiles = repmat(initialiseGapProfile(), nFiles, 1);
for m = 1:nFiles

    % Read current geoacoustic parameters file
    [r, rmsRoughness, depth, comprSpeed, shearSpeed, density, ...
        comprAtten, shearAtten, fstatus] = readGap(filePaths{m});

    if fstatus == 1

        % Populate seabed profiles structure (general)
        GapProfiles(m).latitude = latitude; % geodetic vertical positions in transect m
        GapProfiles(m).longitude = longitude; % geodetic horizontal positions in transect m
        GapProfiles(m).region = region;
        GapProfiles(m).bearing = bearings(m);
        
        % Populate seabed profiles structure (slices)
        nRanges = length(r);
        for n = 1:nRanges
            % Populate range
            GapProfiles(m).Slices(n).range = r(n);

            % Populate seabed profiles structure (layers)
            nLayers = length(depth{n});
            for q = 1:nLayers
                % Layer name
                layerName = sprintf('layer%d', q);
                isHalfSpace = isscalar(depth{n}{q});
                if isHalfSpace, layerName = 'basement'; end

                % Populate layers
                GapProfiles(m).Slices(n,1).Layers(q,1).name = layerName;
                GapProfiles(m).Slices(n,1).Layers(q,1).isHalfSpace = isHalfSpace;
                GapProfiles(m).Slices(n,1).Layers(q,1).rmsRoughness = rmsRoughness{n}(q);
                GapProfiles(m).Slices(n,1).Layers(q,1).depth = depth{n}{q}(:);
                GapProfiles(m).Slices(n,1).Layers(q,1).comprSpeed = comprSpeed{n}{q}(:);
                GapProfiles(m).Slices(n,1).Layers(q,1).shearSpeed = shearSpeed{n}{q}(:);
                GapProfiles(m).Slices(n,1).Layers(q,1).density = density{n}{q}(:);
                GapProfiles(m).Slices(n,1).Layers(q,1).comprAtten = comprAtten{n}{q}(:);
                GapProfiles(m).Slices(n,1).Layers(q,1).shearAtten = shearAtten{n}{q}(:);
            end
        end
    end
end




function SbdProfiles = readSbdProfiles(filePaths, latitude, longitude, bearings)

% Build seabed profile structure from .sbd file
nFiles = length(filePaths);
SbdProfiles = repmat(initialiseSbdProfile(), nFiles, 1);
for m = 1:nFiles

    % Read current seabed file
    [r, rmsRoughness, type, origin, composition, thickness, fstatus] = ...
        readSbd(filePaths{m});

    if fstatus == 1

        % Populate temperature profiles structure
        nRanges = length(r);
        for n = 1:nRanges
            cnt = 1;
            nLayers = length(thickness{n});
            for q = 1:nLayers
                % Layer names and halfspace flags
                if isinf(thickness{n}(q)) % halfspace layer
                    layerName = 'basement';
                    isHalfSpace = true;
                else % finite layer
                    layerName = sprintf('layer%d', cnt);
                    isHalfSpace = false;
                    cnt = cnt + 1;
                end

                % Populate layer
                Layers(q).name = layerName;
                Layers(q).isHalfSpace = isHalfSpace;
                Layers(q).rmsRoughness = rmsRoughness{n}(q);
                Layers(q).type = type{n}(q);
                Layers(q).origin = origin{n}(q);
                Layers(q).composition = composition{n}(q);
                Layers(q).thickness = thickness{n}(q);
            end

            % Horizontal transect
            Slices(n,1).range = r(n);
            Slices(n,1).Layers = Layers;
        end
        SbdProfiles(m).latitude = latitude; % geodetic vertical positions in transect m
        SbdProfiles(m).longitude = longitude; %#ok<*AGROW> % geodetic horizontal positions in transect m
        SbdProfiles(m).bearing = bearings(m);
        SbdProfiles(m).Slices = Slices;
    
    end
end




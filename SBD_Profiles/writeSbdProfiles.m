function writeSbdProfiles(SbdProfiles, prefix, outDir)

% Error control
if ~isSbdProfile(SbdProfiles(1))
    error('SBDPROFILES is not a valid seabed profile structure.')
end
if ~ischar(prefix) || any(ismember(prefix,'<>:"/\|?*'))
    warning('PREFIX is not a valid character string.')
end
if ~isValidWindowsPath(outDir)
    error('OUTDIR is not a valid character string.')
end

% Make folder
if ~isfolder(outDir) % if the specified directory does not exist...
    mkdir(outDir); % create new folder
end

nFiles = length(SbdProfiles);
for m = 1:nFiles
    % Range and depth vectors
    bearing = SbdProfiles(m).bearing;
    
    % Profiles
    nRanges = length(SbdProfiles(m).Slices);
    rmsRoughness = repmat({}, nRanges, 1);
    type = repmat({}, nRanges, 1);
    origin = repmat({}, nRanges, 1);
    composition = repmat({}, nRanges, 1);
    thickness = repmat({}, nRanges, 1);
    for n = 1:nRanges
        r(n) = SbdProfiles(m).Slices(n).range;
        nLayers = length(SbdProfiles(m).Slices(n).Layers);
        for q = 1:nLayers
            rmsRoughness{n}(q) = SbdProfiles(m).Slices(n).Layers(q).rmsRoughness;
            type{n}(q) = SbdProfiles(m).Slices(n).Layers(q).type;
            origin{n}(q) = SbdProfiles(m).Slices(n).Layers(q).origin;
            composition{n}(q) = SbdProfiles(m).Slices(n).Layers(q).composition;
            thickness{n}(q) = SbdProfiles(m).Slices(n).Layers(q).thickness;
        end
    end
    
    % Write to seabed file
    sbdName = sprintf('%s_b%0.3d.sbd', prefix, bearing);
    sbdPath = fullfile(outDir, sbdName);
    writeSbd(r, rmsRoughness, type, origin, composition, thickness, sbdPath)
end
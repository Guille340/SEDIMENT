function writeGapProfiles(GapProfiles, prefix, outDir)

% Error control
if ~isGapProfile(GapProfiles(1))
    error('GAPPROFILES is not a valid geoacoustic profile structure.')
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

nFiles = length(GapProfiles);
for m = 1:nFiles

    % Parameters
    bearing = GapProfiles(m).bearing;

    % Profiles
    nRanges = length(GapProfiles(m).Slices);
    r = zeros(nRanges, 1);
    rmsRoughness = repmat({}, nRanges, 1);
    depth = repmat({}, nRanges, 1);
    comprSpeed = repmat({}, nRanges, 1);
    shearSpeed = repmat({}, nRanges, 1);
    density = repmat({}, nRanges, 1);
    comprAtten = repmat({}, nRanges, 1);
    shearAtten = repmat({}, nRanges, 1);
    for n = 1:nRanges
        r(n) = GapProfiles(m).Slices(n).range;
        nLayers = length(GapProfiles(m).Slices(n).Layers);
        for q = 1:nLayers
            rmsRoughness{n}(q) = GapProfiles(m).Slices(n).Layers(q).rmsRoughness;
            depth{n}{q} = GapProfiles(m).Slices(n).Layers(q).depth;
            comprSpeed{n}{q} = GapProfiles(m).Slices(n).Layers(q).comprSpeed;
            shearSpeed{n}{q} = GapProfiles(m).Slices(n).Layers(q).shearSpeed;
            density{n}{q} = GapProfiles(m).Slices(n).Layers(q).density;
            comprAtten{n}{q} = GapProfiles(m).Slices(n).Layers(q).comprAtten;
            shearAtten{n}{q} = GapProfiles(m).Slices(n).Layers(q).shearAtten;
        end
    end
    
    % Write to GAP file
    gapName = sprintf('%s_b%0.3d.gap', prefix, bearing);
    gapPath = fullfile(outDir, gapName);
    writeGap(r, rmsRoughness, depth, comprSpeed, shearSpeed, ...
        density, comprAtten, shearAtten, gapPath)
end

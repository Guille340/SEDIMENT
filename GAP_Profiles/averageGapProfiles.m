function GapProfilesAvg = averageGapProfiles(GapProfiles, envRangeStep, maxRange)

    % Environment Ranges (start, end)
    maxEnvRange = ceil(maxRange/envRangeStep) * envRangeStep;
    r1 = 0 : envRangeStep : maxEnvRange - envRangeStep;
    r2 = envRangeStep : envRangeStep : maxEnvRange;
    nEnv = length(r1);

    % Process Average HapProfiles
    nTransects = length(GapProfiles);
    GapProfilesAvg = repmat(initialiseGapProfile(), nTransects, 1);
    for m = 1:nTransects

        % Populate average GAP structure (general)
        GapProfilesAvg(m).latitude = GapProfiles(m).latitude;
        GapProfilesAvg(m).longitude = GapProfiles(m).longitude;
        GapProfilesAvg(m).region = GapProfiles(m).region;
        GapProfilesAvg(m).bearing = GapProfiles(m).bearing;

        % Parameters
        isValid = false(nEnv, 1);
        for n = 1:nEnv

            % Ranges in environment
            r = [GapProfiles(m).Slices.range];
            iRanges = find(r >= r1(n) & r < r2(n));
            r_n = r(iRanges);

            % Vector of valid (non-empty) environments
            isValid(n) = ~isempty(iRanges);

            % Number of layers
            nLayers = length(GapProfiles(m).Slices(1).Layers); % constant across ranges

            % Depths in environment
            z_n = repmat({[]}, nLayers, 1);
            for k = iRanges
                for q = 1:nLayers
                    z_n{q} = unique([GapProfiles(m).Slices(k).Layers(q).depth; z_n{q}]);
                end
            end

            % Environment-averaged parameters
            for q = 1:nLayers

                % Number of depths and ranges in current environment
                nDepthsInEnv = length(z_n{q});
                nRangesInEnv = length(r_n);

                % Initialise parameter arrays for current layer
                name_n = {''};
                isHalfSpace_n = false;
                rmsRoughness_n = zeros(1, nRangesInEnv);
                cp_n = nan(nDepthsInEnv, nRangesInEnv);
                cs_n = nan(nDepthsInEnv, nRangesInEnv);
                rho_n = nan(nDepthsInEnv, nRangesInEnv);
                ap_n = nan(nDepthsInEnv, nRangesInEnv);
                as_n = nan(nDepthsInEnv, nRangesInEnv);

                % Populate parameter arrays for current layer
                for k = iRanges
                    % Layer name
                    name_n{1,k} = GapProfiles(m).Slices(k).Layers(q).name;
    
                    % Half space flag
                    isHalfSpace = GapProfiles(m).Slices(k).Layers(q).isHalfSpace;
                    isHalfSpace_n(1,k) = isHalfSpace;

                    % RMS roughness
                    rmsRoughness_n(1,k) = GapProfiles(m).Slices(k).Layers(q).rmsRoughness;
    
                    % Depth vector for current range
                    z = GapProfiles(m).Slices(k).Layers(q).depth;

                    if isHalfSpace

                        % Compressional speed for current environment
                        cp_n(1,k) = GapProfiles(m).Slices(k).Layers(q).comprSpeed;

                        % Shear sound speed for current environment
                        cs_n(1,k) = GapProfiles(m).Slices(k).Layers(q).shearSpeed;

                        % Density for current environment
                        rho_n(1,k) = GapProfiles(m).Slices(k).Layers(q).density;

                        % Compressional attenuation for current environment
                        ap_n(1,k) = GapProfiles(m).Slices(k).Layers(q).comprAtten;

                        % Shear attenuation for current environment
                        as_n(1,k) = GapProfiles(m).Slices(k).Layers(q).shearAtten;

                    else % finite layer

                        % Compressional speed for current environment
                        cp = GapProfiles(m).Slices(k).Layers(q).comprSpeed;
                        cp_n(:,k) = interp1(z, cp, z_n{q}, 'nearest', NaN);
        
                        % Shear sound speed for current environment
                        cs = GapProfiles(m).Slices(k).Layers(q).shearSpeed;
                        cs_n(:,k) = interp1(z, cs, z_n{q}, 'nearest', NaN);
        
                        % Density for current environment
                        rho = GapProfiles(m).Slices(k).Layers(q).density;
                        rho_n(:,k) = interp1(z, rho, z_n{q}, 'nearest', NaN);
        
                        % Compressional attenuation for current environment
                        ap = GapProfiles(m).Slices(k).Layers(q).comprAtten;
                        ap_n(:,k) = interp1(z, ap, z_n{q}, 'nearest', NaN);
        
                        % Shear attenuation for current environment
                        as = GapProfiles(m).Slices(k).Layers(q).shearAtten;
                        as_n(:,k) = interp1(z, as, z_n{q}, 'nearest', NaN);
                    end
                end

                % Range-averaged parameters for current layer
                name_n = name_n{1,1}; % layer name is constant
                isHalfSpace_n = isHalfSpace_n(1); % layer half space flag is constant
                rmsRoughness_n = median(rmsRoughness_n, 2, 'omitnan');
                cp_n = median(cp_n, 2, 'omitnan');
                cs_n = median(cs_n, 2, 'omitnan');
                rho_n = median(rho_n, 2, 'omitnan');
                ap_n = median(ap_n, 2, 'omitnan');
                as_n = median(as_n, 2, 'omitnan');

                % Populate average GAP structure (slices)
                GapProfilesAvg(m).Slices(n,1).range = r1(n);
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).name = name_n;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).isHalfSpace = isHalfSpace_n;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).rmsRoughness = rmsRoughness_n;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).depth = z_n{q};
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).comprSpeed = cp_n;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).shearSpeed = cs_n;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).density = rho_n;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).comprAtten = ap_n;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).shearAtten = as_n;

            end
        end

        % Populate out-of-bounds data with nearest neighbour
        iValid = find(isValid);
        if length(iValid) > 1 % replicate closest valid ranges
            idx = interp1(iValid, iValid, 1:nEnv, 'nearest', 'extrap');
        elseif isscalar(iValid) % replicate only valid range
            idx = iValid * ones(nEnv, 1);
        else % no changes
            idx = 1:nEnv;
        end
        for n = 1:nEnv
            nLayers = length(GapProfiles(m).Slices(1).Layers); % constant across environments
            for q = 1:nLayers
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).name = ...
                    GapProfilesAvg(m).Slices(idx(n)).Layers(q).name;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).isHalfSpace = ...
                    GapProfilesAvg(m).Slices(idx(n)).Layers(q).isHalfSpace;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).rmsRoughness = ...
                    GapProfilesAvg(m).Slices(idx(n)).Layers(q).rmsRoughness;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).depth = ...
                    GapProfilesAvg(m).Slices(idx(n)).Layers(q).depth;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).comprSpeed = ...
                    GapProfilesAvg(m).Slices(idx(n)).Layers(q).comprSpeed;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).shearSpeed = ...
                    GapProfilesAvg(m).Slices(idx(n)).Layers(q).shearSpeed;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).density = ...
                    GapProfilesAvg(m).Slices(idx(n)).Layers(q).density;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).comprAtten = ...
                     GapProfilesAvg(m).Slices(idx(n)).Layers(q).comprAtten;
                GapProfilesAvg(m).Slices(n,1).Layers(q,1).shearAtten = ...
                     GapProfilesAvg(m).Slices(idx(n)).Layers(q).shearAtten;
            end
        end
    end
end

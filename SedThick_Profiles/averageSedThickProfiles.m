function SedThickProfilesAvg = averageSedThickProfiles(SedThickProfiles, envRangeStep, maxRange)

    % Environment Ranges (start, end)
    maxEnvRange = ceil(maxRange/envRangeStep) * envRangeStep;
    r1 = 0 : envRangeStep : maxEnvRange - envRangeStep;
    r2 = envRangeStep : envRangeStep : maxEnvRange;
    nEnv = length(r1);
    
    % Process Average SedThickProfiles
    nTransects = length(SedThickProfiles);
    SedThickProfilesAvg = repmat(initialiseSedThickProfile(), nTransects, 1);
    for m = 1:nTransects
    
        % Parameters
        sedThick = zeros(nEnv, 1);
        for n = 1:nEnv
            ind = SedThickProfiles(m).range >= r1(n) & SedThickProfiles(m).range < r2(n);
            sedThick(n,1) = median(SedThickProfiles(m).sedimentThickness(ind),'omitnan');
        end
    
        % Build ProfilesAvg Structure
        SedThickProfilesAvg(m).longitude = SedThickProfiles(m).longitude;
        SedThickProfilesAvg(m).latitude = SedThickProfilesAvg(m).latitude;
        SedThickProfilesAvg(m).bearing = SedThickProfiles(m).bearing;
        SedThickProfilesAvg(m).range = r1;
        SedThickProfilesAvg(m).sedimentThickness = sedThick;
    end
end
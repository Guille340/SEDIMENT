function SedTypeProfilesAvg = averageSedTypeProfiles(SedTypeProfiles, envRangeStep, maxRange)

    % Environment Ranges (start, end)
    maxEnvRange = ceil(maxRange/envRangeStep) * envRangeStep;
    r1 = 0 : envRangeStep : maxEnvRange - envRangeStep;
    r2 = envRangeStep : envRangeStep : maxEnvRange;
    nEnv = length(r1);
    
    % Process Average Profiles
    nTransects = length(SedTypeProfiles);
    SedTypeProfilesAvg = repmat(initialiseSedTypeProfile(), nTransects, 1);
    for m = 1:nTransects
    
        % Parameters
        sedType = zeros(nEnv, 1);
        for n = 1:nEnv
            ind = SedTypeProfiles(m).range >= r1(n) & SedTypeProfiles(m).range < r2(n);
            sedType(n,1) = mode(SedTypeProfiles(m).sedimentType(ind));
        end
    
        % Build ProfilesAvg Structure
        SedTypeProfilesAvg(m).latitude = SedTypeProfiles(m).latitude;
        SedTypeProfilesAvg(m).longitude = SedTypeProfiles(m).longitude;
        SedTypeProfilesAvg(m).bearing = SedTypeProfiles(m).bearing;
        SedTypeProfilesAvg(m).range = r1;
        SedTypeProfilesAvg(m).sedimentType = sedTypes;
    end
end
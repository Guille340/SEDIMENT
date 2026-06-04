%  SedTypeProfiles = getSedTypeProfiles(filePath,startPoints,endPoints,rangeStep)
%
%  DESCRIPTION
%  Extracts from a (X,Y,Z) sediment type grid the sediment type profiles 
%  for all transects defined by start point vector STARTPOINTS (source) 
%  and end point vector ENDPOINTS (receiver).
%
%  INPUT VARIABLES (fixed)
%  - filePath: absolute path of the NOAA sediment thickness file.
%  - startPoints: array of start positions for the transects. It contains one
%    datum (lat,lon) per row ([nTransects,2]) [deg] 
%  - endPoints: array of start positions for the transects. It contains one
%    datum (lat,lon) per row ([nTransects,2]) [deg] 
%  - rangeStep: resolution step for the transects [m]
%
%  OUTPUT VARIABLES
%  - SedTypeProfiles: multi-element structure containing the following fields
%    # latitude: geographic latitude of source location in transect (deg).
%    # longitude: geographic longitude of source location in transect (deg).
%    # bearing: geographic direction of transect (0 = N, 90 = E)
%    # range: distances of points in transect relative to the start point [m]
%    # sedimentType: type of sediment (from Dutkiewicz et al., 2015).
%
%  FUNCTION CALLS
%  1. SedTypeProfiles = getSedTypeProfiles(filePath,startPoints,endPoints,rangeStep)
%
%  FUNCTION DEPENDENCIES
%  - getSedTypeProfiles_InputControl
%  - getSedTypeGrid
%  - monotonicx
%  - boundaries
%  - vincenty
%  - vincentyDirect
%  - initialiseSedTypeProfile
%  - below360
% 
%  LIBRARY DEPENDENCIES
%  - Grid_Manipulation
%  - Grid_Filtering
%  - Distance_Bearing
%
%  See also getSedTypeGrid, monotonicx, boundaries, vincenty,
%  vincentyDirect, initialiseSedTypeProfile, below360

%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  5 Jun 2015

function SedTypeProfiles = getSedTypeProfiles(filePath, startPoints,...
    endPoints, rangeStep)

    % Input and Error Control
    getSedTypeProfiles_InputControl(filePath,startPoints,endPoints,...
        rangeStep);

    % Extract Boundary Limits for the Set of Bathymetry Transects
    [minLon,maxLon,minLat,maxLat] = boundaries(...
        [startPoints(:,2); endPoints(:,2)],[startPoints(:,1); endPoints(:,1)]);

    % Extract Bathymetry
    [x,y,Z] = getSedTypeGrid([minLon maxLon minLat maxLat],filePath);

    % Convert Depth to Float if Integer
    if isa(Z,'integer'), Z = single(Z); end  

    % Definitions
    soulat = startPoints(:,1); % source latitudes vector [nTransects,1] [deg]
    soulon = startPoints(:,2); % source longitudes vector [nTransects,1] [deg]
    reclat = endPoints(:,1); % receiver latitudes vector [nTransects,1] [deg]
    reclon = endPoints(:,2); % receiver longitudes vector [nTransects,1] [deg]
    
    % Error management (do transects exceed the grid limits?)
    [minLon,maxLon,minLat,maxLat] = boundaries(x,y);
    if ~isWithinBounds([soulon;reclon],[soulat;reclat],...
            [minLon,maxLon,minLat,maxLat])
        error('\nSome of the profiles exceed the limits of the CTD grid.')
    end

    % Normalise angles in x vector
    x = monotonicx(x);
    
    % Generate Grid Mesh
    [X,Y] = meshgrid(x,y);

    % Define maxRanges, bearing1 and rangeStep
    nTransects = length(soulat); % number of bathymetry transects
    [maxRanges,bearing1,~] = vincenty(soulat,soulon,reclat,reclon); % startPoints-endPoints distance and bearing [nTransects,1]

    % Initialise Profiles Structure
    SedTypeProfiles = initialiseSedTypeProfile();

    % Generate sediment type transects (lines of query points)
    for m = 1:nTransects
        % Calculate geographic points
        rangesInTransect = (0:rangeStep:maxRanges(k))'; 
        [yp0,xp0,~] = vincentyDirect(soulat(k),soulon(k),bearing1(k),...
            rangesInTransect,'warning',false); % geodetic positions in transect m

        % Populate structure
        SedTypeProfiles(m).longitude = soulon(m); % geodetic horizontal positions in transect m
        SedTypeProfiles(m).latitude = soulat(m); % geodetic vertical positions in transect m
        SedTypeProfiles(m).bearing = below360(round(bearing1(m),3),'deg+');
        SedTypeProfiles(m).range = (0:rangeStep:maxRanges(m))'; % distances in transect m [P(m),1]
        SedTypeProfiles(m).sedimentType = interp2(X,Y,Z,xp0,yp0,'nearest');
    end
end

function getSedTypeProfiles_InputControl(filePath,startPoints,endPoints,...
    rangeStep)

    % Error control (general)
    if ~isfile(filePath)
        error('FILEPATH is not a valid file path')
    end
    if ~isnumeric(startPoints) || ~isnumeric(endPoints) || ...
            ~isequal(size(startPoints),size(endPoints)) ...
            || size(startPoints,2)~= 2
        error(['STARTPOINTS and ENDPOINTS must be two-column numeric arrays of '...
            'the same size'])
    end
    if ~isscalar(rangeStep) || ~isnumeric(rangeStep) || rangeStep <= 0
        error('RANGESTEP must be a positive scalar')
    end
end


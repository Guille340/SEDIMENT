%  SedThickProfiles = getSedThickProfiles(filePath,startPoints,endPoints,rangeStep,varargin)
%
%  DESCRIPTION
%  Extracts from a (X,Y,Z) sediment thickness grid the sediment thickness
%  profiles for all transects defined by start point vector STARTPOINTS 
%  (source) and end point vector ENDPOINTS (receiver).
%
%  The resolution step of the sediment thickness profiles is defined by 
%  RANGESTEP. When the selected resolution step is higher than the 
%  resolution step of the sediment thickness grid, 2D-filtering is 
%  recommended. Set the 'Filter' property to TRUE to apply 2D-filtering to 
%  the bathymetry grid and, in that way, avoid spatial aliasing. For more 
%  information about the filtering process and the 2D mask see FILTERGRID, 
%  GETMASKSIZE, GETMASK, MFUNRECTWIN and MFUNHANNING.
%
%  INPUT VARIABLES (fixed)
%  - filePath: absolute path of the NOAA sediment thickness file.
%  - startPoints: array of start positions for the transects. It contains one
%    datum (lat,lon) per row ([nTransects,2]) [deg] 
%  - endPoints: array of start positions for the transects. It contains one
%    datum (lat,lon) per row ([nTransects,2]) [deg] 
%  - rangeStep: resolution step for the transects [m]
%
%  PROPERTIES (varargin)
%  - interpMethod: character string indicating the type of interpolation to
%    be applied to the bathymetry grid.
%    # 'nearest': no filtering is applied. The depths are the nearest
%      neighbours of the grid to the points in the transects.
%    # 'linear': linear 2D filtering is applied.
%  - cutoffType: attenuation of the filter at the Nyquist frequency determined
%    by the transect sampling resolution (fc2 = 1/2*RANGESTEP).
%    # 0: 1st null (-inf dB) of the filter response at fc2
%    # 1 (DEAFAULT): -6dB of the filter response at fc2
%    # 2: -3dB of the filter response at fc2
%  - windowType: type of window mask.
%    # 'rectwin': rectangular window mask
%    # 'hanning': hanning window mask
%  - precision: number of decimal positions considered for the (x,y) values
%    in the grid. Two x or y values that are supposed to be identical may 
%    differ when stored due to digital precision. The PRECISION argument helps 
%    the algorithm decide when two similar values are actually equal. By
%    default, PRECISION = 12.
%
%  OUTPUT VARIABLES
%  - SedThickProfiles: multi-element structure containing the following fields
%    # longitude: longitude of points in transect [deg]
%    # latitude: latitude of points in transect [deg]
%    # range: distances of points in transect relative to the start point [m]
%    # bearing: geographic direction of transect (0 = N, 90 = E)
%    # sedimentThickness: total sediment thickness.
%    # startPoint: start datum for the current transect.
%    # endPoint: end data for the current transect.
%    # maxRange: distance between the start and end points in transect [m]
%    # rangeStep: see input variables
%    # interpMethod: see input variables
%
%  FUNCTION CALLS
%  1. SedThickProfiles = getSedThickProfiles(filePath,startPoints,endPoints,rangeStep)
% 
%  2. SedThickProfiles = getSedThickProfiles(...,PROPERTY1,VALUE1,PROPERTY2,VALUE2,...)
%     
%     PROPERTIES            DEFAULT VALUE
%     ===================================
%     'Filter'              true
%     'CutoffType'          1
%     'WindowType'          'rectwin'
%     'Precision'           12
%
%  FUNCTION DEPENDENCIES
%  - getSedThickProfiles_InputControl
%  - getSedThickGrid
%  - isWithinBounds
%  - monotonicx
%  - boundaries
%  - vincenty
%  - vincentyDirect
%  - filterGrid
%  - initialiseSedThickProfile
%  - below360
% 
%  LIBRARY DEPENDENCIES
%  - Grid_Manipulation
%  - Grid_Filtering
%  - Distance_Bearing
%
%  See also getSedThickGrid, monotonicx, boundaries, isWithinBounds, vincenty,
%  vincentyDirect, initialiseSedTypeProfile, below360

%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  5 Jun 2015

function SedThickProfiles = getSedThickProfiles(filePath,startPoints,...
    endPoints,rangeStep,varargin)

    % Check Number of Input Arguments
    narginchk(4,12)
    nVarargin = nargin - 4;
    if rem(nVarargin,2)
        error('Property and value input arguments must come in pairs')
    end

    % Input and Error Control
    [interpMethod, cutoffType, windowType, prec] = ...
        getSedThickProfiles_InputControl(filePath,startPoints,endPoints,...
        rangeStep,varargin);

    % Extract Boundary Limits for the Set of Bathymetry Transects
    [minLon,maxLon,minLat,maxLat] = boundaries(...
        [startPoints(:,2); endPoints(:,2)],[startPoints(:,1); endPoints(:,1)]);

    % Extract Bathymetry
    [x,y,Z] = getSedThickGrid([minLon maxLon minLat maxLat],filePath);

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

    % Generate filtered grid (Xc,Yc,Zc)
    if strcmp(interpMethod,'linear')
        [X,Y,Z] = filterGrid(X,Y,Z,rangeStep,'CutoffType',cutoffType,...
            'WindowType',windowType,'Precision',prec);
    end

    % Initialise Profiles Structure
    SedThickProfiles = initialiseSedThickProfile();

    % Generate sediment thickness transects (lines of query points)
    for m = 1:nTransects
        % Calculate geographic points
        rangesInTransect = (0:rangeStep:maxRanges(m))'; 
        [yp0,xp0,~] = vincentyDirect(soulat(m),soulon(m),bearing1(m),...
            rangesInTransect,'warning',false); % geodetic positions in transect m

        % Populate structure
        SedThickProfiles(m).latitude = soulat(m); % geodetic vertical positions in transect m
        SedThickProfiles(m).longitude = soulon(m); % geodetic horizontal positions in transect m
        SedThickProfiles(m).bearing = below360(round(bearing1(m),3),'deg+');
        SedThickProfiles(m).range = rangesInTransect; % distances in transect m [P(m),1]
        SedThickProfiles(m).sedimentThickness = interp2(X,Y,Z,xp0,yp0,interpMethod);
    end
end

function [interpMethod, cutoffType, windowType, prec] = ...
    getSedThickProfiles_InputControl(filePath,startPoints,endPoints,rangeStep,varargin)

    % Initialise Default Parameters
    interpMethod = 'linear';
    cutoffType = 1;
    windowType = 'rectwin';
    prec = 12;

    % Retrieve Input Variables
    varargin = varargin{1};
    nVarargin = length(varargin);
    for m = 1:2:nVarargin
        inputProperty = lower(varargin{m}); % case insensitive
        inputProperties = lower({'InterpMethod','CutoffType',...
            'WindowType','Precision'});
        if ~ismember(inputProperty,inputProperties)
            error('Invalid input property')
        else
            switch inputProperty
                case 'interpmethod'
                    interpMethod = varargin{m+1};
                case 'cutofftype'
                    cutoffType = varargin{m+1};
                case 'windowtype'
                    windowType = varargin{m+1};
                case 'precision'
                    prec = varargin{m+1};
            end
        end
    end
    
    % Error control (variable input arguments)
    if ~ischar(interpMethod) || ~ismember(interpMethod,{'nearest','linear'})
        interpMethod = 'linear';
        warning(['INTERPMETHOD must be a valid character string '...
            '(''linear'' or ''nearest''). INTERPMETHOD = %s will be used'],interpMethod)
    end
    if strcmp(interpMethod,'linear')
        if ~isnumeric(cutoffType) || ~isscalar(cutoffType) ...
                || ~any(cutoffType == [0,1,2])
            cutoffType = 1;
            warning(['CUTOFFTYPE must be a number equal to 0, 1 or 2. ' ...
                'CUTOFFTYPE = 1 will be used'],cutoffType)
        end
        if ~ischar(windowType) || ~any(strcmpi(windowType,{'rectwin','hanning'}))
            windowType = 'rectwin';
            warning(['WINDOWTYPE is not a valid string. WINDOWTYPE = ''%s'' '...
                'will be used'],windowType)
        end
    end
    if ~isscalar(prec) || ~isnumeric(prec) || prec <= 0
        prec = 12;
        warning(['PRECISION must be a positive scalar. PRECISION = %d '...
                'will be used'],prec)
    else
        if ~rem(prec,1) 
            prec = ceil(prec);
        end
    end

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

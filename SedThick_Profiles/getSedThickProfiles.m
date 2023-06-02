%  DepthProfiles = getDepthProfiles(X,Y,Z,startPoints,endPoints,rangeStep,varargin)
%
%  DESCRIPTION
%  Extracts from a (X,Y,Z) bathymetry grid the bathymetry profiles for all 
%  transects defined by start point vector STARTPOINTS (source) and end point 
%  vector ENDPOINTS (receiver).
%
%  The resolution step of the bathymetry profiles is defined by RANGESTEP. 
%  When the selected resolution step is higher than the resolution step of 
%  the bathymetry grid, 2D-filtering is recommended. Set the 'Filter' 
%  property to TRUE to apply 2D-filtering to the bathymetry grid and, in
%  that way, avoid spatial aliasing. For more information about the filtering
%  process and the 2D mask see FILTERGRID, GETMASKSIZE, GETMASK, MFUNRECTWIN
%  and MFUNHANNING.
%
%  INPUT VARIABLES (fixed)
%  - X: 'grid' of longitudes [deg]
%  - Y: 'grid' of latitudes [deg]
%  - Z: 'grid' of depths [m]
%  - startPoints: array of start positions for the transects. It contains one
%    datum (lat,lon) per row ([nTransects,2]) [deg] 
%  - endPoints: array of start positions for the transects. It contains one
%    datum (lat,lon) per row ([nTransects,2]) [deg] 
%  - rangeStep: resolution step for the transects [m]
%
%  PROPERTIES (varargin)
%  - adjustSteps: logical value or [0,1] indicating whether the RANGESTEP is
%    adjusted to match the end point of the transect.
%    # FALSE or 0 (DEFAULT): the points in the transect are spaced a distance 
%      RANGESTEP. The last point in the transect may not reach the end point 
%      ENDPOINTS(end,:).
%    # TRUE or 1: the points in the transect are spaced a distance different 
%      than RANGESTEP. The last point in the transect matches the end point
%      ENDPOINTS(end,:).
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
%  - DepthProfiles: multi-element structure containing the following fields
%    # longitude: longitude of points in transect [deg]
%    # latitude: latitude of points in transect [deg]
%    # range: distances of points in transect relative to the start point [m]
%    # depth: depth of points in transect [m]
%    # bearing: geographic direction of transect (0 = N, 90 = E)
%    # maxRange: distance between the start and end points in transect [m]
%    # Config: structure containing the input settings for the transect.
%      for more details, see INITIALISECONFIG.m.
%
%  FUNCTION CALLS
%  1. DepthProfiles = getDepthProfiles(X,Y,Z,startPoints,endPoints,rangeStep)
% 
%  2) DepthProfiles = getDepthProfiles(...,PROPERTY1,VALUE1,PROPERTY2,VALUE2,...)
%     
%     PROPERTIES            DEFAULT VALUE
%     ===================================
%     'AdjustSteps'         false
%     'Filter'              true
%     'CutoffType'          1
%     'WindowType'          'rectwin'
%     'Precision'           12
%
%  FUNCTION DEPENDENCIES
%  - getDepthProfiles_InputControl
%  - monotonicx
%  - boundaries
%  - shift2angle
%  - vincenty
%  - vincentyDirect
%  - filterGrid
%  - initialiseProfile
%  - below360
% 
%  LIBRARY DEPENDENCIES
%  - Grid_Manipulation
%  - Grid_Filtering
%  - Distance_Bearing
%  
%  CONSIDERATIONS & LIMITATIONS
%  - (X,Y) has to be a 'grid' and Z its corresponding 'data grid'. A 'grid' 
%    is a pair of MESHGRID type matrices (X,Y) with constant resolution
%    step and strictly monotonic. The 'data grid' Z contains the values 
%    of a particular magnitude (depth, temperature,...) at each position
%    of the 'grid' (X,Y).
%
%  - The value for the input parameter PRECISION has to be selected according
%    to the expected precision of grid (X,Y) (see GRIDRES).
%
%  - The anti-aliasing mask used for the extraction of bathymetry profiles
%    has a particularity: at latitudes far from the equator its low cut 
%    frequency decreases, thus its size increases (especially in its x 
%    dimension). The cause of this change in size and shape of the mask at
%    different latitudes is the use of a constant distance step (rangeStep [m]) 
%    for the transects and a constant angular step (gres [deg]) for the grid; 
%    at higher absolute latitudes the same distance RANGESTEP covers a higher 
%    longitude range. Hence areas far from the equator are more likely to 
%    require low frequency filtering than those close to it.
%
%  See also monotonicx, boundaries, shift2angle, vincenty, vincentyDirect,
%  filterGrid, initialiseProfile, below360

%  VERSION 3.0
%  Author: Guillermo Jimenez Arranz
%  Date: 30 Mar 2023
%  Updates
%  - Added call to getDepthGrid to obtain a bathymetry grid that encloses
%    the transects, instead to accepting the grid [x,y,Q] as input. 
%  - Added function isWithinBounds to simplify the code that verifies
%    whether the transects are within the limits of the grid. However, since 
%    getDepthGrid is called internally, this verification step is redundant
%    and can be removed.
%
%  VERSION 2.0
%  Author: Guillermo Jimenez Arranz
%  Date: 30 Mar 2023
%  Updates
%  - The 2D filtering section has been replaced by function FILTERGRID
%  - Call to additional input arguments through property/value pairs
%  - Introduced option to use 2D nearest-neighbour interpolation instead 
%    of linear filtering.
%  - Output returns a DepthProfiles structure instead of different sets of
%    variables dependent on the input (varargout)
%  - Added error control for the input arguments
%
%  VERSION 1.2
%  Author: Guillermo Jimenez Arranz
%  Date: 19 Feb 2021
%  Updates
%  - Convert array of depths Z to float if integer.
%
%  VERSION 1.1
%  Author: Guillermo Jimenez Arranz
%  Date: 07 Jun 2015
%  Updates
%  - Included variable input argument dp, a cell array containing the 
%    distances to the source for all transects (one transect per cell).
%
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
    SedThickProfiles(1) = initialiseSedThickProfile();

    % Generate bathymetry transects (lines of query points)
    for k = 1:nTransects
        rangesInTransect = (0:rangeStep:maxRanges(k))'; 
        [yp0,xp0,~] = vincentyDirect(soulat(k),soulon(k),bearing1(k),...
            rangesInTransect,'warning',false); % geodetic positions in transect k
        SedThickProfiles(k).longitude = xp0; % geodetic horizontal positions in transect k
        SedThickProfiles(k).latitude = yp0; % geodetic vertical positions in transect k
        SedThickProfiles(k).range = rangesInTransect; % distances in transect k [P(k),1]
        SedThickProfiles(k).bearing = below360(round(bearing1(k),3),'deg+');
        SedThickProfiles(k).sedimentThickness = interp2(X,Y,Z,xp0,yp0,interpMethod);
        SedThickProfiles(k).startPoint = single([yp0(1), xp0(1)]);
        SedThickProfiles(k).endPoint = single([yp0(end), xp0(end)]);
        SedThickProfiles(k).maxRange = maxRanges(k);
        SedThickProfiles(k).rangeStep = rangeStep;
        SedThickProfiles(k).interpMethod = interpMethod;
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


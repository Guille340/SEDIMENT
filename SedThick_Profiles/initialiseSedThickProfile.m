%  DepthProfile = initialiseDepthProfile()
%
%  DESCRIPTION
%  Initialises a DEPTHPROFILE structure containing geographic positions, 
%  relative distances and angles, bathymetry data, and configuration 
%  information for a radial transect and its query points. The structure is 
%  initialised with empty values.
%
%  INPUT VARIABLES
%  - None
%
%  OUTPUT VARIABLES
%  - DepthProfile: one-element depth profilie structure with the fields
%    # Longitude: vector of longitudes for the points in the transect [deg]
%    # Latitude: vector of latitudes for the points in the transect [deg]
%    # Range: vector of distances between each point in the transect and
%      the start of the transect [m]
%    # Bearing: geographic angle of the transect (0 = North, 90 = East).
%    # Depth: vector of depths for the points in the transect [m]
%    # StartPoint: two-element vector containing the latitude and longitude
%      of the start point of the transect [deg]
%    # EndPoint: two-element vector containing the latitude and longitude
%      of the end point of the transect [deg]
%    # MaxRange: length of the transect [m]
%    # RangeStep: distance between consecutive points in a transect [m]
%    # InterpMethod: grid interpolation method ('nearest' or 'linear').
%     
%  FUNCTION DEPENDENCIES
%  - None
%
%  LIBRARY DEPENDENCIES
%  - None
%  
%  FUNCTION CALLS
%  1. DepthProfile = initialiseDepthProfile()
%
%  See also initialiseDepthConfig
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function ThickProfile = initialiseSedThickProfile()

ThickProfile = struct('longitude',[],'latitude',[],'range',[],...
    'bearing',[],'sedimentThickness',[],'startPoint',[],'endPoint',[], ...
    'maxRange',[],'rangeStep',[],'interpMethod',[]);

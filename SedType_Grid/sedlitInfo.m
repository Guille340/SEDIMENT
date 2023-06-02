%  Info = gebcoInfo(filePath)
%
%  DESCRIPTION
%  Given the FILEPATH location of a GEBCO NetCDF file (.nc), the function 
%  returns a one-element structure INFO containing fields with relevant 
%  information for the extraction of gridded bathymetric data.
%
%  INPUT VARIABLES
%  - filePath: absolute path of a GEBCO NetCDF file.
%
%  OUTPUT VARIABLES
%  - Info: single-element structure with the following empty fields
%    # version: version of the GEBCO file ('GEBCO_08', 'GEBCO_2013', 
%      'GEBCO_2014', 'GEBCO_2018', 'GEBCO_2019', 'GEBCO_2020', 'GEBCO_2022').
%    # measure: physical measure in the GEBCO file ('depth').
%    # dimensions: two-element vector containing the number of longitude and
%      latitude points [NLON NLAT].
%    # limits: four-element vector containing the horizontal and vertical
%      limits of the bathymetry grid [LONMIN LONMAX LATMIN LATMAX] [deg]
%    # resolution: two-element vector containing the resolution step for the
%      longitude and latitude [RESLON RESLAT] [deg]
%    # gridType: type of bathymetric grid - '1D' for gridded data organised 
%      as a NLAT*NLON vector, or '2D' for gridded data organised as a 
%      [NLAT NLON] array.
%
%  INTERNALLY CALLED FUNCTIONS
%  - None
%
%  FUNCTION CALLS
%  1. Info = gebcoInfo(filePath)
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  14 Apr 2023

function Info = sedlitInfo(filePath)

% Error Control
if ~isfile(filePath)
    error('FILEPATH is not a valid file path')
end

% Open NetCDF File and Read Info
finfo = ncinfo(filePath);
ncid = netcdf.open(filePath); % open selected netcdf file

% Grid Version
attributeNames = {finfo.Attributes.Name}';
attributeValues = {finfo.Attributes.Value}';
sedlitTitle = attributeValues{strcmp(attributeNames,'title')};
sedlitVer = str2double(sedlitTitle(end));

% Dimensions
dimensionNames = {finfo.Dimensions.Name}';
dimensionValues = {finfo.Dimensions.Length}';
latPoints = dimensionValues{strcmp(dimensionNames,'lat')};
lonPoints = dimensionValues{strcmp(dimensionNames,'lon')};
dims = [latPoints, lonPoints];

% X and Y Vectors
xid = netcdf.inqVarID(ncid,'lon');
yid = netcdf.inqVarID(ncid,'lat');
x = netcdf.getVar(ncid,xid);
y = netcdf.getVar(ncid,yid);

% Limits
lims = [min(x), max(x), min(y), max(y)];

% Resolution
PREC = 1e12;
xres = unique(round(diff(x)*PREC)/PREC);
xres = 1/round(1/xres(1));
yres = unique(round(diff(y)*PREC)/PREC);
yres = 1/round(1/yres(1));
res = [xres, yres];
    
% Output Structure
Info.version = sedlitVer;
Info.measure = 'sediment_type';
Info.dimensions = dims;
Info.limits = lims;
Info.resolution = res;
Info.gridType = '2D';

% Close NetCDF File
netcdf.close(ncid) % close netcdf file

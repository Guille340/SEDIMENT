%  [x,y,Z] = getDepthGrid(gridLims,varargin)
%
%  DESCRIPTION
%  Returns the bathymetry grid [x y Z] for the selected area, delimited by 
%  GRIDLIMS. The data is extracted from any of the netcdf (*.nc) GEBCO grids, 
%  freely available at GEBCO's website (the supported files are listed below). 
%  The grids can contain elevation, source identifier (sid) or type identifier
%  (tid) information.
%
%  GEBCO Files
%  - 'gridone.nc': 60 arcsec elevation grid, 1D, 2008
%  - 'gebco_08.nc': 30 arcsec elevation grid, 1D, 2008
%  - 'gebco_SID.nc': 30 arcsec source identifier grid, 1D, 2008
%  - 'GRIDONE_1D.nc': 60 arcsec elevation grid, 1D, 2014
%  - 'GRIDONE_2D.nc': 60 arcsec elevation grid, 2D, 2014
%  - 'GEBCO_2014_1D.nc': 30 arcsec elevation grid, 1D, 2014
%  - 'GEBCO_2014_2D.nc': 30 arcsec elevation grid, 2D, 2014
%  - 'GEBCO_2014_SID_1D.nc': 30 arcsec source identifier grid, 1D, 2014
%  - 'GEBCO_2014_SID_2D.nc': 30 arcsec source identifier grid, 2D, 2014
%  - 'GEBCO_2019.nc': 15 arcsec elevation grid, 2D, 2019
%  - 'GEBCO_2019_SID.nc': 15 arcsec source identifier grid, 2D, 2019
%  - 'GEBCO_2019_TID.nc': 15 arcsec type identifier grid, 2D, 2019
%  - 'GEBCO_2020.nc': 15 arcsec elevation grid, 2D, 2020
%  - 'GEBCO_2020_TID.nc': 15 arcsec type identifier grid, 2D, 2020
%  - 'GEBCO_2022.nc': 15 arcsec elevation grid, 2D, 2022
%  - 'GEBCO_2022_TID.nc': 15 arcsec type identifier grid, 2D, 2022
%  - 'GEBCO_2022_sub_ice_topo.nc': 15 arcsec elevation grid (sub ice), 2D, 2022
%
%  INPUT VARIABLES
%  - gridLims: four-element vector delimiting the selected area. GRIDLIMS is
%    a vector of the form [x1 x2 y1 y2], representing the left, right, bottom 
%    and top limits of the grid, respectively.
%  - filePath (varargin{1}): full path of the bathymetry grid file, 
%    including extension.
%
%  OUTPUT VARIABLES
%  - x: vector of longitudes for the selected area [deg]
%  - y: vector of latitudes for the selected area [deg]
%  - Z: array of elevation [m] or SID data for the selected area. Elevation
%    is positive above sea level (i.e., negative depth).
%
%  FUNCTION DEPENDENCIES
%  - getBathymetry_InputControl (INTERNAL)
%  - getBathymetry1d (INTERNAL)
%  - getBathymetry2d (INTERNAL)
%  - gebcoInfo
%  - below360
%
%  LIBRARY DEPENDENCIES
%  - Depth_Grid (SELF)
%  - Grid_Manipulation
%
%  FUNCTION CALLS
%  1. [x,y,Z] = getDepthGrid(gridLims)
%  2. [x,y,Z] = getDepthGrid(gridLims,filePath)
%
%  CONSIDERATIONS & LIMITATIONS
%  - 1D grids and high resolution (30 s) grids require more available
%    memory. In computers with 4 GB of RAM, or less, and very large
%    selected areas (tens of degrees) use preferable 2D and low resolution 
%    grids.
%  - The netcdf functions implemented in MATLAB is based in the original
%    netcdf library, coded in C. Some particularities of C language remain
%    in the Matlab version of the library: for example, the start index
%    in netcdf.getVar(ncid,qid,start,count) starts from 0, not 1 as typical 
%    in Matlab.
%
%  REFERENCES
%  - "General Bathymetric Chart of the Oceans" ('GEBCO')
%    http://www.gebco.net/data_and_products/gridded_bathymetry_data/
%    https://www.bodc.ac.uk/data/online_delivery/gebco/%  
   
%  VERSION 1.3
%  Date: 15 Apr 2023
%  Author: Guillermo Jimenez Arranz
%  Updates
%  - Code refactored for clarity
%  - Created three new internal functions as part of refactoring:
%    getBathymetry_InputControl, getBathymetry1d, and getBathymetry2d.
%  - Corrected bug that caused output latitudes vector Y to be in inverse
%    order (ascending).
%  
%  VERSION 1.2
%  Date: 08 Apr 2023
%  Author: Guillermo Jimenez Arranz
%  Updates
%  - Updated help to include current supported files (GEBCO 2019, 2020, 2022)
%  - Added error control for input arguments
%
%  VERSION 1.1
%  Date: 19 Feb 2021
%  Author: Guillermo Jimenez Arranz
%  Updates:
%  - Changed x and y output vectors to be consistent for all grid databases.
%    Now they are column vectors, with x increasing and y decreasing.
%
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  15 Jan 2017

function [x,y,Z] = getSedTypeGrid(gridLims,varargin)

    % Variable input arguments
    narginchk(1,2)
    
    % Input and error control
    filePath = getSedTypeGrid_InputControl(gridLims,varargin);

    % Grid resolution
    Info = sedlitInfo(filePath);
    resolution = Info.resolution;

    % Normalise Grid Limits (+/- degrees)
    gridLims(1) = below360(gridLims(1),'deg');
    gridLims(2) = below360(gridLims(2),'deg');

    % Adjust Grid Limits
    gridLims(3) = max(gridLims(3) - resolution(2)/2,-90); % ymin
    gridLims(4) = min(gridLims(4) + resolution(2)/2,90); % ymax
    if gridLims(1) == gridLims(2) % whole horizontal grid
        gridLims(2) = below360(gridLims(1) - resolution(1),'deg'); % xmax
    else % similar to FLOOR(x1) and CEIL(x2)
        gridLims(1) = below360(gridLims(1) - resolution(1)/2,'deg'); % xmin
        gridLims(2) = below360(gridLims(2) + resolution(1)/2,'deg'); % xmax
    end 
    
    % Extract Sediment Thickness Grid
    [x,y,Z] = getSedType2d(gridLims,filePath);
end

function filePath = getSedTypeGrid_InputControl(gridLims,varargin)

    % Variable Input Arguments
    varargin = varargin{1};
    nargin = 1 + length(varargin);
    switch nargin
        case 1
            % Get file absolute path
            [fileName,fileDir] = uigetfile({'*.nc', 'NetCDF Files (*.nc)'},...
                'Pick Seafloor Lithology grid file','MultiSelect','off');  
            filePath = fullfile(fileDir,fileName);
        case 2
            filePath = varargin{1};
    end  

    % Error Control
    if ~isnumeric(gridLims) || ~isvector(gridLims) || numel(gridLims) ~= 4
        error('GRIDLIMS must be a four-element numeric vector')
    end
    if ~isfile(filePath)
        error('FILEPATH is not a valid file path')
    end
    if gridLims(3) > gridLims(4)
       error(['Wrong GRIDLIMS definition: bottom latitude is larger than '...
           'top latitude'])
    end
    if any(gridLims([1 2]) < -180) || any(gridLims([1 2]) > 180)
        error('Wrong GRIDLIMS: the longitude limits must be between -180 and 180')
    end
    if gridLims(3) < -90 || gridLims(4) > 90
        error('Wrong GRIDLIMS: the latitude limits must be between -90 and 90')
    end
    if ~isfile(filePath)
        error('FILEPATH is not a valid file path')
    end
end

function [x,y,Z] = getSedType2d(gridLims,filePath)

    % Open NetCDF File
    ncid = netcdf.open(filePath); % open selected netcdf file

    % Area limits
    x1 = gridLims(1); % left boundary
    x2 = gridLims(2); % right boundary
    y1 = gridLims(3); % bottom boundary 
    y2 = gridLims(4); % top boundary
    
    % Request identifiers (lon, lat, z)
    xid = netcdf.inqVarID(ncid,'lon'); % request identifier for variable 'lon' (longitude)
    yid = netcdf.inqVarID(ncid,'lat'); % request identifier for variable 'lat' (latitude)
    qid = netcdf.inqVarID(ncid,'z'); % request identifier for variable 'z' (sediment thickness)    

    % Extract longitude and latitude vectors (full)
    x = below360(netcdf.getVar(ncid,xid)','deg'); % extract data from variable 'lon' (row vector)
    y = netcdf.getVar(ncid,yid)'; % extract data from variable 'lat' (row vector)
    
    % Ensure there are no duplicates due to BELOW360
    if x(1) == x(end)
        x(end) = x(end) + 360;
    end
    
    % Extract Indices of Limiting Grid Elements
    ix1 = interp1(x,1:length(x),x1,'nearest','extrap');
    ix2 = interp1(x,1:length(x),x2,'nearest','extrap');
    iy1 = interp1(y,1:length(y),y1,'nearest','extrap');
    iy2 = interp1(y,1:length(y),y2,'nearest','extrap');

    % Extract selected bathymetry area (definitive, exact area)
    ystart = iy1 - 1; % start index for latitude dimension
    ycount = iy2 - iy1 +  1; % number of selected latitudes
    if ix1 > ix2 % if selected area includes antimeridian...
        nLon = length(x); % number of columns in the bathymetry grid
        xstart_block1 = ix1 - 1; % start index for longitude dimension (1st block, referred to 0)
        xcount_block1 = abs(nLon - ix1 + 1); % number of selected longitudes (1st block)
        xstart_block2 = 0; % start index for longitude dimension (2nd block, referred to 0)
        xcount_block2 = ix2; % number of selected longitudes (2nd block)
        x = below360([netcdf.getVar(ncid,xid,xstart_block1,xcount_block1);...
                    netcdf.getVar(ncid,xid,xstart_block2,xcount_block2)],'deg'); % extract longitude vector from selected area
        y = flipud(netcdf.getVar(ncid,yid,ystart,ycount)); % extract latitude vector from selected area (descending)
        Z = flipud([netcdf.getVar(ncid,qid,[xstart_block1 ystart],[xcount_block1 ycount]);...
            netcdf.getVar(ncid,qid,[xstart_block2 ystart],[xcount_block2 ycount])]'); % extract bathymetry data from selected area
    else
        xstart = ix1 - 1; % start index for longitude dimension (referred to 0)
        xcount = abs(ix2 - ix1 + 1); % number of selected longitudes
        x = below360(netcdf.getVar(ncid,xid,xstart,xcount),'deg'); % longitude vector from selected area (ascending)  
        y = flipud(netcdf.getVar(ncid,yid,ystart,ycount)); % latitude vector from selected area (descending)
        Z = flipud(netcdf.getVar(ncid,qid,[xstart ystart],[xcount ycount])'); % bathymetry data from selected area  
    end

    % Unique angles
    [x, iUnique] = unique(x, 'stable');
    Z = Z(:, iUnique);
    
    % Close NetCDF File
    netcdf.close(ncid) % close netcdf file
end

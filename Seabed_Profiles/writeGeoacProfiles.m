function writeGeoacProfiles(fileDir, prefix, Profiles)

% Error control
if ~ischar(fileDir) || ~isvector(fileDir)
    error('FILEDIR is not a valid string of characters')
end
if ~ischar(prefix)
    warning('PREFIX is not a character string')
end
if ~isGeoacProfile(Profiles(1,1))
    error('PROFILES is not a valid geoacoustic profile structure')
end

% Make folder
if ~isfolder(fileDir) % if the specified directory does not exist...
    mkdir(fileDir); % create new folder
end

% Define file names
nTransects = size(Profiles,1);
fnames = repmat({}, nTransects, 1);
for k = 1:nTransects
    fnames{k} = sprintf('%s_b%0.3d', prefix, Profiles(k,1).bearing);
end

% Create EnvDef files
for k = 1:nTransects
    profilesJson = jsonencode(Profiles(k,:),'PrettyPrint', true);
    fileName = sprintf('EnvDef_%s_b%0.3d.json', prefix, Profiles(k,1).bearing);
    filePath = fullfile(fileDir, fileName);
    fid = fopen(filePath,'w');
    fprintf(fid,'%s',profilesJson);
    fclose(fid);
end


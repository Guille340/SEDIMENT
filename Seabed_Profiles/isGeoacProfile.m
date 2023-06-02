function isTrue = isGeoacProfile(S)

isTrue = false; % initialise output to FALSE
S_valid = initialiseGeoacProfile;

% Verify Field Names in Layer 1
ProfileFields_valid = fieldnames(S_valid);
ProfileFields = fieldnames(S);
flag_layer1 = all(ismember(ProfileFields_valid,ProfileFields)) ...
    && all(ismember(ProfileFields,ProfileFields_valid));

% Verify Field Names in Layer 2
if flag_layer1

     % Verify Field Names in 'Layers' Field
    LayerFields_valid = fieldnames(S_valid(1).Layers);
    LayerFields = fieldnames(S(1).Layers);
    flag_layer2 = all(ismember(LayerFields_valid,LayerFields)) ...
        && all(ismember(LayerFields,LayerFields_valid));
    
    % Output
    if flag_layer2
       isTrue = true; 
    end
end
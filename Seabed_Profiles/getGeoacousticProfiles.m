function GeoacProfiles = getGeoacousticProfiles(EnvConfig, ...
    DepthProfiles, WaterProfiles, SedTypeProfiles)

% Parameters
G = 9.81; % acceleration of gravity [m s-2]
PA_TO_MPA = 1e-6; % [Pa] to [MPa] conversion
GCM3_TO_KGM3 = 1e3; % [g cm-3] to [kg m-3] conversion
Layers = EnvConfig.Layers;
region = EnvConfig.region;

nTransects = length(WaterProfiles);
nEnvs = length(Layers(1).composition);
nLayers = length(Layers); % number of sediment and rock layers
GeoacProfiles = repmat(initialiseGeoacProfile,nTransects,nEnvs);
for k = 1:nTransects
    for m = 1:nEnvs

        % Parameters
        z0 = -DepthProfiles(k).depth(m); % depth of seafloor
        sedType = SedTypeProfiles(k).sedimentType(m);
        % sedThick = SedThickProfiles(k).sedimentThickness(m);

        % Water Column Properties
        isValid = ~isnan(WaterProfiles(k).soundspeed(m,:));
        zw = WaterProfiles(k).depth(isValid)';
        cw = WaterProfiles(k).soundspeed(m, isValid)';
        rhow = WaterProfiles(k).density(m, isValid)';
        alphaw = WaterProfiles(k).absorption(m, isValid)';
        cw0 = interp1(zw, cw, z0, 'linear', cw(end)); % water sound speed at seafloor [m/s]

        % Build Output Structure (Water Layer)
        GeoacProfiles(k,m).id = m;
        GeoacProfiles(k,m).name = sprintf('Env%0.2d', m);
        GeoacProfiles(k,m).maxRange = EnvConfig.maxRange;
        GeoacProfiles(k,m).bearing = WaterProfiles(k).bearing;
        GeoacProfiles(k,m).Layers(1).name = 'water';
        GeoacProfiles(k,m).Layers(1).isHalfSpace = false;
        GeoacProfiles(k,m).Layers(1).rmsRoughness = 0;
        GeoacProfiles(k,m).Layers(1).depth = zw;
        GeoacProfiles(k,m).Layers(1).comprSpeed = cw;
        GeoacProfiles(k,m).Layers(1).shearSpeed = [];
        GeoacProfiles(k,m).Layers(1).density = rhow;
        GeoacProfiles(k,m).Layers(1).comprAtten = alphaw;
        GeoacProfiles(k,m).Layers(1).shearAtten = []; 

        p_top = 0; % overburden pressure of sediment and rock
        z_top = 0; % depth of interface with overlaying layer
    
        for n = 1:nLayers
            % Layer Properties
            layerType = Layers(n).type(m);
            composition = Layers(n).composition(m);
            origin = Layers(n).origin(m);
            thickness = Layers(n).thickness(m);
            depthStep = Layers(n).depthStep(m);

            % Depths within layer
            if n < nLayers
                z_last = floor(thickness/depthStep)*depthStep; % depth above bottom interface
                z_in = round([0: depthStep: z_last, thickness]', 1);
                z_in = unique(round(z_in), 'stable'); % depth in layer (from top)
            else % last layer (half space)
                z_in = 0;
            end
            z = z_in + z_top;
            z_bot = z(end); % depth of bottom interface
            
            if layerType == 1 % sediment

                % Origin and composition of layer (auto)
                [comp, orig] = decodeSedType(sedType);
                if composition == -1, composition = comp;     end
                if origin      == -1, origin      = orig;     end
                % if thickness   == -1, thickness   = sedThick; end

                % Region
                if strcmpi(region, 'continent')
                    sedimentRegion = 'terrace'; % continental terrace
                else % region = 'ocean'
                    sedimentRegion = 'plain1'; % abyssal plain (terrigenous)
                end

                % Surface Sediment Properties
                SurfSedProp = sedimentProperties(composition, sedimentRegion);
                rhog_kgm3 = SurfSedProp.grainDensity_gcm3 * GCM3_TO_KGM3;

                % Compressional Velocity
                cp = velocityComp_sedi(z, origin, composition, cw0);

                % Shear Velocity
                cs = velocityShear_sedi(z, cp, origin, composition);

                % Density
                rho = density_sedi(cp, origin);

                % Compressional Attenuation
                [alphap, kp, kp0] = absorptionComp_sedi(z, cp, origin, ...
                    composition, region);

                % Shear Attenuation
                alphas = absorptionShear_sedi(cs, kp, kp0, origin, composition);
                
            else % layerType = 2 (rock)

                % Rock Properties
                RockProp = rockProperties(origin, composition);
                rhog_kgm3 = RockProp.grainDensity_gcm3 * GCM3_TO_KGM3;

                % Compressional Velocity
                cp = velocityComp_rock(z, origin, composition, p_top);

                % Shear Velocity
                cs = velocityShear_rock(cp, origin, composition);

                % Density
                rho = density_rock(z, cp, origin, composition);

                % Compressional Attenuation
                [alphap, kp, kp0] = absorptionComp_rock(z, cp, origin, ...
                    composition);

                % Shear Attenuation
                alphas = absorptionShear_rock(cs, kp, kp0, origin, composition);

            end

            p_layer = thickness * G * rhog_kgm3 * PA_TO_MPA; % layer pressure [MPa]
            p_top = p_top + p_layer; % overburden pressure in MPa
            z_top = z_bot;

            % Layer Name
            name = layerName(layerType, origin, composition);

            % Is Half Space?
            isHalfSpace = false;
            if n == nLayers
                isHalfSpace = true; % last layer is alway half space           
            end

            % Build Output Structure
            GeoacProfiles(k,m).Layers(n+1).name = name;
            GeoacProfiles(k,m).Layers(n+1).isHalfSpace = isHalfSpace;
            GeoacProfiles(k,m).Layers(n+1).rmsRoughness = 0;
            GeoacProfiles(k,m).Layers(n+1).depth = z_in;
            GeoacProfiles(k,m).Layers(n+1).comprSpeed = cp;
            GeoacProfiles(k,m).Layers(n+1).shearSpeed = cs;
            GeoacProfiles(k,m).Layers(n+1).density = rho;
            GeoacProfiles(k,m).Layers(n+1).comprAtten = alphap;
            GeoacProfiles(k,m).Layers(n+1).shearAtten = alphas;  
        end
    end
end

end

function cp = velocityComp_sedi(z, origin, composition, cw0)

    % Parameters
    KMS_TO_MS = 1e3; % [km s-1] to [m s-1] conversion
    SurfSedProp = sedimentProperties(composition);
    cp_ratio = SurfSedProp.velocityRatio; % sediment-water velocity ratio
    zmax = 25; % maximum depth for surface layers [m]
    z_km = z / KMS_TO_MS; % absolute depths [km]
    cp0_kms = cp_ratio * cw0 / KMS_TO_MS; % top seabed sound speed [km/s]

    % Compute compressional sound speed
    if any(composition == (1:4)) && z(end) <= zmax % coarse sand to silty sand
        K = cp0_kms / 0.05^0.015;
        cp_kms = K * z.^0.015; % sound speed [m/s]
    else
        if origin == 1 % calcareous (biogenous)
            cp_kms = cp0_kms + 1.713*z_km - 0.374*z_km.^2;

        elseif origin == 2 % calcareous-terrigenous (transitional)
            cp_calc_kms = cp0_kms + 1.713*z_km - 0.374*z_km.^2;
            cp_terr_kms = cp0_kms + 1.304*z_km - 0.741*z_km.^2 + 0.257*z_km.^3;
            cp_kms = (cp_calc_kms + cp_terr_kms)/2;

        elseif origin == 3 % terrigenous
            cp_kms = cp0_kms + 1.304*z_km - 0.741*z_km.^2 + 0.257*z_km.^3;

        elseif origin == 4 % terrigenous-siliceous (transitional)
            cp_terr_kms = cp0_kms + 1.304*z_km - 0.741*z_km.^2 + 0.257*z_km.^3;
            cp_sili_kms = cp0_kms + 0.869*z_km - 0.267*z_km.^2;
            cp_kms = (cp_terr_kms + cp_sili_kms)/2;

        elseif origing == 5 % siliceous (biogenous)
            cp_kms = cp0_kms + 0.869*z_km - 0.267*z_km.^2;

        end
    end
    
    cp = cp_kms * KMS_TO_MS; % sound speed [m/s]

end

function cs = velocityShear_sedi(z, cp, origin, composition)

    % Parameters
    KMS_TO_MS = 1e3; % [km s-1] to [m s-1] conversion
    cp_kms = cp / KMS_TO_MS; % sound speed [km/s]
    zmax = 25; % maximum depth for surface layers [m]
    zchalk = 300; % depth for persistent chalk and limestone [m]

    if any(composition == (1:4)) && z(end) <= zmax % coarse sand to silty sand
        cs_kms = 128 * z.^0.28 / KMS_TO_MS;
        cpcs_ratio = cp_kms ./ cs_kms;

    else   
        i1 = cp_kms < 1.512; % region 1
        i2 = cp_kms >= 1.512 & cp_kms < 1.555; % region 2
        i3 = cp_kms >= 1.555 & cp_kms < 1.650; % region 3
        i4 = cp_kms >= 1.650 & cp_kms < 2.150; % region 4
        i5 = cp_kms >= 2.150; % region 5

        cs_kms = zeros(size(cp_kms));
        cs_kms(i1) = cp_kms(i1)/13; % region 1
        cs_kms(i2) = 3.884*cp_kms(i2) - 5.757; % region 2
        cs_kms(i3) = 1.137*cp_kms(i3) - 1.485; % region 3
        cs_kms(i4) = 0.991 - 1.136*cp_kms(i4) + 0.47*cp_kms(i4).^2; % region 4
        cs_kms(i5) = 0.78*cp_kms(i5) - 0.962; % region 5

        cpcs_ratio = cp_kms ./ cs_kms;

        if origin == 1 % calcareous
            if any(composition == (4:10)) % chalk (Hamilton, 1979)
                iRock = z > zchalk;
                cpcs_ratio(iRock) = 1.9;
            end
        end
    end

    cs = cp_kms ./ cpcs_ratio * KMS_TO_MS; % shear sound speed [m/s]
end

function rho = density_sedi(cp, origin)

    % Parameters
    KMS_TO_MS = 1e3; % [km s-1] to [m s-1] conversion
    GCM3_TO_KGM3 = 1e3; % [g cm-3] to [kg m-3] conversion
    cp_kms = cp / KMS_TO_MS; % sound speed [km/s]
    
    if origin == 1 % calcareous
        cp1_kms = cp_kms(cp_kms <= 2.757);
        cp2_kms = cp_kms(cp_kms > 2.757);

        rho1 = 2.3545 - 7.497*cp1_kms.^-4.656;
        rho2 = 0.112*cp2_kms + 1.979;
        rho_gcm3 = [rho1; rho2];

    elseif origin == 2 % calcareous-terrigenous (transitional)
        % Density (calcareous)
        cp1_kms = cp_kms(cp_kms <= 2.757); % and higher than 1.5 km/s
        cp2_kms = cp_kms(cp_kms > 2.757);

        rho1 = 2.3545 - 7.497*cp1_kms.^-4.656;
        rho2 = 0.112*cp2_kms + 1.979;
        rho_cal = [rho1; rho2];

        % Density (terrigenous)
        cp1_kms = cp_kms(cp_kms <= 1.524); % and higher than 1.4 km/s
        cp2_kms = cp_kms(cp_kms > 1.524 & cp_kms <= 2.007);
        cp3_kms = cp_kms(cp_kms > 2.007 & cp_kms <= 4);
        cp4_kms = cp_kms(cp_kms > 4);

        rho1 = 14.8*cp1_kms - 21.014;
        rho2 = 1.135*cp2_kms - 0.19;
        rho3 = -0.08*cp3_kms.^2 + 0.744*cp3_kms + 0.917;
        rho4 = 0.1048*cp4_kms + 2.1938;
        rho_ter = [rho1; rho2; rho3; rho4];

        % Density (total)
        rho_gcm3 = (rho_ter + rho_cal)/2;

    elseif origin == 3 % terrigenous
        cp1_kms = cp_kms(cp_kms <= 1.524); % and higher than 1.4 km/s
        cp2_kms = cp_kms(cp_kms > 1.524 & cp_kms <= 2.007);
        cp3_kms = cp_kms(cp_kms > 2.007 & cp_kms <= 4);
        cp4_kms = cp_kms(cp_kms > 4);
        
        rho1 = 14.8*cp1_kms - 21.014;
        rho2 = 1.135*cp2_kms - 0.19;
        rho3 = -0.08*cp3_kms.^2 + 0.744*cp3_kms + 0.917;
        rho4 = 0.1048*cp4_kms + 2.1938;
        rho_gcm3 = [rho1; rho2; rho3; rho4];

    elseif origin == 4 % terrigenous-siliceous (transitional)
        % Density (terrigenous)
        cp1_kms = cp_kms(cp_kms <= 1.524); % and higher than 1.4 km/s
        cp2_kms = cp_kms(cp_kms > 1.524 & cp_kms <= 2.007);
        cp3_kms = cp_kms(cp_kms > 2.007 & cp_kms <= 4);
        cp4_kms = cp_kms(cp_kms > 4);
        
        rho1 = 14.8*cp1_kms - 21.014;
        rho2 = 1.135*cp2_kms - 0.19;
        rho3 = -0.08*cp3_kms.^2 + 0.744*cp3_kms + 0.917;
        rho4 = 0.1048*cp4_kms + 2.1938;
        rho_ter = [rho1; rho2; rho3; rho4];

        % Density (siliceous)
        cp1_kms = cp_kms(cp_kms <= 1.85); % and higher than 1.5 km/s
        cp2_kms = cp_kms(cp_kms > 1.85 & cp_kms <= 2.8);
        cp3_kms = cp_kms(cp_kms > 2.8);

        rho1 = -1.102*cp1_kms.^2 + 4.316*cp1_kms - 2.770;
        rho2 = 0.5543*cp2_kms + 0.4176;
        rho3 = -0.0157*cp3_kms.^2 + 0.347*cp3_kms + 1.124;
        rho_sil = [rho1; rho2; rho3];

        % Density (total)
        rho_gcm3 = (rho_ter + rho_sil)/2;

    else % origin = 5 (siliceous)
        % Density (siliceous)
        cp1_kms = cp_kms(cp_kms <= 1.85); % and higher than 1.5 km/s
        cp2_kms = cp_kms(cp_kms > 1.85 & cp_kms <= 2.8);
        cp3_kms = cp_kms(cp_kms > 2.8);

        rho1 = -1.102*cp1_kms.^2 + 4.316*cp1_kms - 2.770;
        rho2 = 0.5543*cp2_kms + 0.4176;
        rho3 = -0.0157*cp3_kms.^2 + 0.347*cp3_kms + 1.124;
        rho_gcm3 = [rho1; rho2; rho3];
    end

    rho = rho_gcm3 * GCM3_TO_KGM3;
end

function [alphap, kp, kp0] = absorptionComp_sedi(z, cp, origin, composition, region)

% Parameters
KMS_TO_MS = 1e3;
SedProp = sedimentProperties(composition, region);
phi = SedProp.grainDiameter_phi; % grain diameter (-log2)
cp_kms = cp / KMS_TO_MS;

% Surface attenuation constant kp0
if phi >= 0 && phi < 2.6
    kp0 = 0.4556 + 0.0245*phi;
elseif phi >= 2.6 && phi < 4.5
    kp0 = 0.1978 + 0.1245*phi;
elseif phi >= 4.5 && phi < 6
    kp0 = 8.0399 - 2.5228*phi + 0.20098*phi^2;
elseif phi >= 6 && phi < 8.7
    kp0 = 0.9431 - 0.2041*phi + 0.0117*phi^2;
else % phi >= 8.7
    kp0 = 0.053003;
end

% Attenuation constant with depth kp(z)
if origin == 1 % calcareous
    kp = -z/34286 + 0.085;

elseif origin == 2 % calcareous + terrigenous

    % Calcareous
    kp_cal = -z/34286 + 0.085;

    % Terrigenous
    if kp0 > 0.2 % sand-silt
        zc = (5*kp0 - 1) * 320/3; % critical depth
        z1 = z(z < zc);
        z2 = z(z >= zc & z < 1200);
        z3 = z(z >= 1200);

        kp1 = -z1/500 + kp0;
        kp2 = -z2/8000 + 0.2;
        kp3 = -z3/34286 + 0.085;
        kp_ter = [kp1; kp2; kp3];

    else % silt-clay
        zc = (0.2 - kp0) * 8000/3; % critical depth
        z1 = z(z < zc);
        z2 = z(z >= zc & z < 1200);
        z3 = z(z >= 1200);

        kp1 = z1/4000 + kp0;
        kp2 = -z2/8000 + 0.2;
        kp3 = -z3/34286 + 0.085;
        kp_ter = [kp1; kp2; kp3];
    end

    % Total
    kp = (kp_cal + kp_ter)/2;

elseif any(origin == [3 4 5]) % terrigenous/siliceous

    if kp0 > 0.2 % sand-silt
        zc = (5*kp0 - 1) * 320/3; % critical depth
        z1 = z(z < zc);
        z2 = z(z >= zc & z < 1200);
        z3 = z(z >= 1200);

        kp1 = -z1/500 + kp0;
        kp2 = -z2/8000 + 0.2;
        kp3 = -z3/34286 + 0.085;
        kp = [kp1; kp2; kp3];

    else % silt-clay
        zc = (0.2 - kp0) * 8000/3; % critical depth
        z1 = z(z < zc);
        z2 = z(z >= zc & z < 1200);
        z3 = z(z >= 1200);

        kp1 = z1/4000 + kp0;
        kp2 = -z2/8000 + 0.2;
        kp3 = -z3/34286 + 0.085;
        kp = [kp1; kp2; kp3];
    end
end

alphap = kp .* cp_kms; % attenuation [dB/wavelength]

end

function [alphas, ks, ks0] = absorptionShear_sedi(cs, kp, kp0, origin, composition)

    % Parameters
    KMS_TO_MS = 1e3;
    cs_kms = cs / KMS_TO_MS;
    
    % Surface attenuation constant ks0
    if any(origin == [3 4 5]) % siliceous/terrigenous
        if any(composition == 1:4) % sand-silt
            ks0 = 13.3; % from diluvial sand (13.2) and alluvial silt (13.4) (Hamilton, 1980)
        else % composition = 5:10 (silt-clay)
            ks0 = 16.2;
        end
    else % origin = [1 2] (calcareous)
        ks0 = 0.1; % from chalk (Hamilton, 1980)
    end
    
    % Attenuation constant with depth ks(z)
    ks = ks0/kp0 * kp;
    
    % Attenuation
    alphas = ks .* cs_kms; % attenuation [dB/wavelength]
end

function cp = velocityComp_rock(z, origin, composition, p_top)
% z: vector of depths [m]
% origin: rock origin (1 = sedimentary, 2 = metamorphic, 3 = igneous)
% composition: rock composition (e.g., for origin = 3 composition = 1 is basalt)
% topPressure: overburden pressure (due to solid only) [MPa]

% Rock properties
RockProp = rockProperties(origin, composition);
rhog_kgm3 = RockProp.grainDensity_gcm3 * GCM3_TO_KGM3; % grain density [kg m-3]
cp0 = RockProp.velocity_ms; % compressional velocity at zero pressure [m s-1]
z_in = z - z(1); % depth within layer [m]

% Overburden pressures (axis and within layer)
p_data = [1.25, 3.75, 10, 20, 40, 50, 60, 90, 100, 150, 200, 250, 300, 350, 400];
p_in = p_top + rhog_kgm3 * G * z_in * PA_TO_MPA; % overburden pressure in layer [MPa]

% Velocity increase per rock type (dcp_data)
if origin == 1 % sedimentary rock

    if composition == 1 % conglomerate (terrigeneous) [assumed same as sandstone]
        dcp_data = [...
            000, 007, 135, 204, 342, 406, 430, 503, ...
            528, 553, 578, 590, 603, 610, 618];       

    elseif composition == 2 % sandstone (terrigeneous)
        dcp_data = [...
            000, 007, 135, 204, 342, 406, 430, 503, ...
            528, 553, 578, 590, 603, 610, 618];  

    elseif composition == 3 % siltstone (terrigeneous) [assumed same as sandstone]
        dcp_data = [...
            000, 007, 135, 204, 342, 406, 430, 503, ...
            528, 553, 578, 590, 603, 610, 618]; 

    elseif composition == 4 % claystone (terrigeneous) [assumed same as shale]
        dcp_data = [...
            000, 000, 018, 046, 068, 079, 091, 091,	...
            091, 091, 091, 091, 091, 091, 091];

    elseif composition == 5 % shale (terrigeneous)
        dcp_data = [...
            000, 000, 018, 046, 068, 079, 091, 091,	...
            091, 091, 091, 091, 091, 091, 091];

    elseif composition == 6 % chalk (calcareous) [assumed same as limestone]
        dcp_data = [...
            000, 128, 222, 269, 355, 392, 402, 428, ...
        	436, 472, 507, 541, 575, 611, 648];

    elseif composition == 7 % limestone (calcareous) 
        dcp_data = [...
            000, 128, 222, 269, 355, 392, 402, 428, ...
        	436, 472, 507, 541, 575, 611, 648];

    elseif composition == 8 % dolomite (calcareous)
        dcp_data = [...
            000, 065, 229, 358, 615, 744, 830, 1087, ...
        	1173, 1218, 1263, 1284, 1306, 1327, 1348];

    elseif composition == 9 % calcite (calcareous) [assumed same as limestone]
        dcp_data = [...
            000, 128, 222, 269, 355, 392, 402, 428, ...
        	436, 472, 507, 541, 575, 611, 648];

    elseif composition == 10 % oolite (calcareous) [assumed same as limestone]
        dcp_data = [...
            000, 128, 222, 269, 355, 392, 402, 428, ...
        	436, 472, 507, 541, 575, 611, 648];

    elseif composition == 11 % chert (siliceous)
        dcp_data = [...
            000, 000, 000, 038, 069, 079, 086, 104, ...
        	109, 109, 109, 109, 109, 109, 109];
    end

elseif origin == 2 % metamorphic rock

    if composition == 1 % amphibolite
        dcp_data = [...
            000, 001, 005, 119, 346, 460, 573, 691, ...
            731, 813, 895, 932, 969, 1007, 1044];

    elseif composition == 2 % gneiss
        dcp_data = [...
            000, 017, 060, 245, 613, 798, 934, 1101, ...
        	1157, 1247, 1327, 1361, 1395, 1425, 1456];

    elseif composition == 3 % marble
        dcp_data = [...
            000, 041, 142, 331, 553, 665, 752, 989, ...
        	1068, 1087, 1106, 1119, 1130, 1138, 1145];

    elseif composition == 4 % quartzite
        dcp_data = [...
            000, 003, 009, 112, 319, 422, 525, 613, ...
        	643, 683, 723, 738, 754, 769, 785];

    elseif composition == 5 % schist
        dcp_data = [...
            000, 010, 035, 193, 508, 666, 824, 1000, ...
        	1058, 1141, 1224, 1263, 1302, 1341, 1379];

    elseif composition == 6 % slate
        dcp_data = [...
            000, 003, 012, 034, 078, 100, 122, 177, ...
        	196, 234, 272, 298, 324, 350, 376];
    end

else % igneous rock
    
    if composition == 1 % basalt (mafic)
        dcp_data = [...
            000, 012, 042, 091, 186, 234, 273, 378, ...
        	391, 417, 444, 465, 485, 502, 519];

    elseif composition == 2 % diabase (mafic)
        dcp_data = [...
            000, 007, 026, 055, 115, 145, 165, 217, ...
        	234, 264, 295, 319, 342, 366, 389];

    elseif composition == 3 % gabbro (mafic)
        dcp_data = [...
            000, 012, 040, 087, 210, 272, 297, 371, ...
        	396, 418, 440, 451, 462, 472, 481];
    
    elseif composition == 4 % norite (mafic)
        dcp_data = [...
            000, 009, 061, 144, 256, 312, 333, 396, ...
        	418, 492, 567, 607, 647, 687, 728];
    
    elseif composition == 5 % andesite (intermediate)
        dcp_data = [...
            000, 000, 004, 010, 030, 040, 048, 072, ...
        	080, 080, 080, 080, 080, 080, 080];
    
    elseif composition == 6 % diorite (intermediate)
        dcp_data = [...
            000, 000, 073, 190, 370, 460, 472, 508, ...
        	520, 520, 520, 520, 520, 520, 520];

    elseif composition == 7 % granite (felsic)
        dcp_data = [...
            000, 027, 104, 220, 456, 575, 613, 729, ...
        	765, 810, 851, 871, 892, 911, 931];
    
    elseif composition == 8 % quartz (felsic)
        dcp_data = [...
            000, 075, 298, 411, 574, 655, 718, 907, ...
        	970, 990, 1010, 1019, 1029, 1038, 1048];

    elseif composition == 9 % rhyolite (felsic)
        dcp_data = [...
            000, 003, 010, 022, 046, 058, 058, 058, ...
            058, 058, 058, 058, 058, 058, 058];
     
    elseif composition == 10 % syenite (felsic)
        dcp_data = [...
            000, 022, 078, 167, 345, 434, 524, 791, ...
        	880, 905, 930, 948, 965, 983, 1000];

    elseif composition == 11 % tonalite (felsic)
        dcp_data = [...
            000, 031, 109, 234, 483, 607, 732, 1105, ...
        	1230, 1280, 1330, 1345, 1360, 1375, 1390];
    
    elseif composition == 12 % dunite (ultramafic)
        dcp_data = [...
            000, 019, 067, 148, 309, 389, 402, 440, ...
        	453, 490, 527, 547, 567, 586, 605];

    elseif composition == 13 % peridotite (ultramafic)
        dcp_data = [...
            000, 010, 036, 078, 161, 203, 244, 369, ...
        	410, 479, 556, 572, 588, 604, 620];
    end
end

% Compressional velocity at given depths
cp_data = cp0 + dcp_data;
cp = interp1(p_data, cp_data, p_in, 'linear');
isOut = isnan(cp);
cp(isOut) = interp1(p_data, cp_data, p_in(isOut), 'nearest', 'extrap');

end

function cs = velocityShear_rock(cp, origin, composition)
% Data averaged from tables in Anderson & Lieberman (1966). 
% Strong agreement with values from Hamilton (1980)

    % Parameters
    KMS_TO_MS = 1e3; % [km s-1] to [m s-1] conversion

    % Compressional sound speed [km/s]
    cp_kms = cp / KMS_TO_MS;

    % Compute Shear Velocity
    if origin == 3 && composition == 1
        % valid for old basalts with sediment-filled fisures (away from ridges)
        cs_kms = 0.531 + 0.2077*cp_kms + 0.0374*cp_kms.^2;
        cpcs_ratio = cp_kms ./ cs_kms;
    else
        RockProp = rockProperties(origin, composition);
        cpcs_ratio = ones(size(cp_kms)) * RockProp.velocityRatio; % sediment-water velocity ratio
    end

    % Shear sound speed [m/s]
    cs = cp_kms ./ cpcs_ratio * KMS_TO_MS;
end

function rho = density_rock(z, cp, origin, composition)

    % Parameters
    KMS_TO_MS = 1e3; % [km s-1] to [m s-1] conversion
    KM_TO_M = 1e3; % [km] tp [m] conversion
    GCM3_TO_KGM3 = 1e3; % [g cm-3] to [kg m-3] conversion
    RHOW = 1.024; % sea water density [g cm-3]
    cp_kms = cp / KMS_TO_MS; % sound speed [km/s]

    % Density method according to rock type
    if origin == 1 % sedimentary
        if any(composition == 1:5) % terrigenous
            cp1_kms = cp_kms(cp_kms <= 1.524); % and higher than 1.4 km/s
            cp2_kms = cp_kms(cp_kms > 1.524 & cp_kms <= 2.007);
            cp3_kms = cp_kms(cp_kms > 2.007 & cp_kms <= 4);
            cp4_kms = cp_kms(cp_kms > 4);
            
            rho1 = 14.8*cp1_kms - 21.014;
            rho2 = 1.135*cp2_kms - 0.19;
            rho3 = -0.08*cp3_kms.^2 + 0.744*cp3_kms + 0.917;
            rho4 = 0.1048*cp4_kms + 2.1938;
            rho_gcm3 = [rho1; rho2; rho3; rho4];

        elseif any(composition == 6:10) % calcareous
            cp1_kms = cp_kms(cp_kms <= 2.757);
            cp2_kms = cp_kms(cp_kms > 2.757);
            rho1 = 2.3545 - 7.497*cp1_kms.^-4.656;
            rho2 = 0.112*cp2_kms + 1.979;
            rho_gcm3 = [rho1; rho2];
            
        elseif composition == 11 % siliceous
            cp1_kms = cp_kms(cp_kms <= 1.85); % and higher than 1.5 km/s
            cp2_kms = cp_kms(cp_kms > 1.85 & cp_kms <= 2.8);
            cp3_kms = cp_kms(cp_kms > 2.8);
    
            rho1 = -1.102*cp1_kms.^2 + 4.316*cp1_kms - 2.770;
            rho2 = 0.5543*cp2_kms + 0.4176;
            rho3 = -0.0157*cp3_kms.^2 + 0.347*cp3_kms + 1.124;
            rho_gcm3 = [rho1; rho2; rho3];
        end
    else % metamorphic and igneous
        % Rock properties
        RockProp = rockProperties(origin, composition);
        POR_TOP = RockProp.porosityRatio; % porosity at top of layer
        RHOG = RockProp.grainDensity_gcm3; % grain density [g cm-3]
        
        % Find depth in formula for rock porosity (Chen et al., 2020)
        z_kms = z / KM_TO_M;
        z_in_kms = z_kms - z_kms(1);
        z_vec_km = 0:0.001:10;
        por_vec = 0.678 ./ (1 + 0.008*z_vec_km).^89.53; % porosity with depth
        z_top_km = interp1(por_vec, z_vec_km, POR_TOP, 'nearest');

        % Target porosities
        z_tar_km = z_top_km + z_in_kms; % target depth points
        por_tar = 0.678 ./ (1 + 0.008*z_tar_km).^89.53;

        % Density with depth
        rho_gcm3 = por_tar * RHOW + (1 - por_tar) * RHOG;
    end

    rho = rho_gcm3 * GCM3_TO_KGM3;
end

function [alphap, kp, kp0] = absorptionComp_rock(z, cp, origin, composition)

% Parameters
KMS_TO_MS = 1e3;
RockProp = sedimentProperties(origin, composition);
por = RockProp.porosityRatio;
cp_kms = cp / KMS_TO_MS;

% Surface attenuation constant kp0
if origin == 1
    if composition == 6 % chalk
        kp0 = 0.08; % from Hamilton (1980)
    elseif composition == 7 % limestone
        kp0 = 0.035; % from limestone (0.05) and hard limestone (0.02) (Hamilton, 1980)
    end
elseif origin == 3
    if composition == 1 % basalt
        kp0 = 0.02; % from Hamilton (1980)
    end
else
    if por < 0.36 % rocks fall within this range
        kp0 = 1.29*por;
    elseif por >= 0.36 && por < 0.467 % for completeness (por > 0.36)
        kp0 = 0.527*por + 0.2747;
    elseif por >= 0.467 && por < 0.52
        kp0 = 4.903*por - 1.7688;
    elseif por >= 0.52 && por < 0.655
        kp0 = -4.89*por + 3.3232;
    elseif por >= 0.655 && por < 0.9
        kp0 = 0.78*por^2 - 1.487*por +  0.7596;
    else % por >= 0.9
        kp0 = -0.08378*por + 0.1285;
    end
end

% Attenuation constant with depth (assumed depth-independent in rocks)
kp = ones(size(z)) * kp0;

% Attenuation
alphap = kp .* cp_kms; % attenuation [dB/wavelength]

end

function [alphas, ks, ks0] = absorptionShear_rock(cs, kp, kp0, origin, composition)

% Parameters
KMS_TO_MS = 1e3;
cs_kms = cs / KMS_TO_MS;

% Surface attenuation constant ks0
if origin == 1 % sedimentary
    if any(composition == 1:4) % terrigenous rock (conglomerate to claystone)
        ks0 = 10.1; % from tertiary mudstone (Hamilton, 1980)
    elseif composition == 5 % terrigenous rock (shale)
        ks0 = 3.4; % from Pierre shale (Hamilton, 1980)
    elseif composition == 6 % calcareous rock (soft)
        ks0 = 0.1; % from chalk (Hamilton, 1980)
    elseif any(composition == 7:10) % calcarous rock (hard)
        ks0 = 0.05; % from limestone (Hamilton, 1980)
    else % composition = 11 (chert)
        ks0 = 10.1; % from tertiary mudstone (ks0 for cherts unavailable)
    end
else % metamorphic or igneous
    ks0 = 0.07; % from basalt (Hamilton, 1980) (ks0 unavailable for the rest)
end

% Attenuation constant with depth ks(z)
ks = ks0/kp0 * kp;

% Attenuation
alphas = ks .* cs_kms; % attenuation [dB/wavelength]

end

function name = layerName(layerType, origin, composition)

    if layerType == 1 % sediment
        if origin == 1
            layerOrigin = 'calcareous';
        elseif origin == 2
            layerOrigin = 'transitional';
        elseif origin == 3
            layerOrigin = 'terrigenous';
        elseif origin == 4
            layerOrigin = 'transitional';
        else % origin = 5
            layerOrigin = 'siliceous';
        end

        if composition == 1
            layerCompos = 'coarse sand';
        elseif composition == 2
            layerCompos = 'fine sand';
        elseif composition == 3
            layerCompos = 'very fine sand';
        elseif composition == 4
            layerCompos = 'silty sand';
        elseif composition == 5
            layerCompos = 'sandy silt';
        elseif composition == 6
            layerCompos = 'silt';
        elseif composition == 7
            layerCompos = 'sand-silt-clay';
        elseif composition == 8
            layerCompos = 'clayey silt';
        elseif composition == 9
            layerCompos = 'silty clay';
        elseif composition == 10
            layerCompos = 'clay';
        end

        name = [layerOrigin ' ' layerCompos];

    else % layerType = 2 (rock)
        if origin == 1 % sedimentary
            if composition == 1
                name = 'conglomerate';
            elseif composition == 2
                name = 'sandstone';
            elseif composition == 3
                name = 'siltstone';
            elseif composition == 4
                name = 'claystone';
            elseif composition == 5
                name = 'shale';
            elseif composition == 6
                name = 'chalk';
            elseif composition == 7
                name = 'limestone';
            elseif composition == 8
                name = 'dolomite';
            elseif composition == 9
                name = 'calcite';
            elseif composition == 10
                name = 'oolite';
            else % composition = 11
                name = 'chert';
            end
        elseif origin == 2 % metamorphic
            if composition == 1
                name = 'amphibolite';
            elseif composition == 2
                name = 'gneiss';
            elseif composition == 3
                name = 'marble';
            elseif composition == 4
                name = 'quartzite';
            elseif composition == 5
                name = 'schist';
            else % composition = 6
                name = 'slate';
            end
        else % origin = 3 (igneous)
            if composition == 1
                name = 'basalt';
            elseif composition == 2
                name = 'diabase';
            elseif composition == 3
                name = 'gabbro';
            elseif composition == 4
                name = 'norite';
            elseif composition == 5
                name = 'andesite';
            elseif composition == 6
                name = 'diorite';
            elseif composition == 7
                name = 'granite';
            elseif composition == 8
                name = 'quartz';
            elseif composition == 9
                name = 'rhyolite';
            elseif composition == 10
                name = 'syenite';
            elseif composition == 11
                name = 'tonalite';
            elseif composition == 12
                name = 'dunite';
            else % composition = 13
                name = 'peridotite';
            end
        end
    end
end

% Fields in SeabedProfiles (one element per environment)
% longitude
% latitude
% range
% bearing
% Layers
% startPoint
% endPoint
% maxRange
% rangeStep

% Fields in Layers (sediment, basement)
% layerType
% layerMaterial
% layerThickness
% depthFromTop
% depth
% soundSpeedComp
% soundSpeedShear
% density
% absorptionComp
% absorptionShear


% DepthProfiles(k).longitude = xp0; % geodetic horizontal positions in transect k
% DepthProfiles(k).latitude = yp0; % geodetic vertical positions in transect k
% DepthProfiles(k).range = rangesInTransect; % distances in transect k [P(k),1]
% DepthProfiles(k).bearing = below360(round(bearing1(k),3),'deg+');
% DepthProfiles(k).depth = interp2(X,Y,Z,xp0,yp0,interpMethod);
% DepthProfiles(k).startPoint = single([yp0(1), xp0(1)]);
% DepthProfiles(k).endPoint = single([yp0(end), xp0(end)]);
% DepthProfiles(k).maxRange = maxRanges(k);
% DepthProfiles(k).rangeStep = rangeStep;
% DepthProfiles(k).interpMethod = interpMethod;

% WaterProfiles(m).longitude = TempProfiles(m).longitude;
% WaterProfiles(m).latitude = TempProfiles(m).latitude;
% WaterProfiles(m).range = TempProfiles(m).range;
% WaterProfiles(m).bearing = TempProfiles(m).bearing;
% WaterProfiles(m).depth = TempProfiles(m).depth;
% WaterProfiles(m).temperature = TempProfiles(m).data;
% WaterProfiles(m).salinity = SaltProfiles(m).data;
% WaterProfiles(m).soundspeed = c;
% WaterProfiles(m).density = rho;
% WaterProfiles(m).absorption = alpha;
% WaterProfiles(m).period = TempProfiles(m).period;
% WaterProfiles(m).startPoint = TempProfiles(m).startPoint;
% WaterProfiles(m).endPoint = TempProfiles(m).endPoint;
% WaterProfiles(m).maxRange = TempProfiles(m).maxRange;
% WaterProfiles(m).rangeStep = TempProfiles(m).rangeStep;
% WaterProfiles(m).soundSpeedFormula = speForm;
% WaterProfiles(m).densityFormula = denForm;
% WaterProfiles(m).absorptionFormula = absForm;

% SedTypeProfiles(k).longitude = xp0; % geodetic horizontal positions in transect k
% SedTypeProfiles(k).latitude = yp0; % geodetic vertical positions in transect k
% SedTypeProfiles(k).range = rangesInTransect; % distances in transect k [P(k),1]
% SedTypeProfiles(k).bearing = below360(round(bearing1(k),3),'deg+');
% SedTypeProfiles(k).sedimentType = interp2(X,Y,Z,xp0,yp0,'nearest');
% SedTypeProfiles(k).startPoint = single([yp0(1), xp0(1)]);
% SedTypeProfiles(k).endPoint = single([yp0(end), xp0(end)]);
% SedTypeProfiles(k).maxRange = maxRanges(k);
% SedTypeProfiles(k).rangeStep = rangeStep;
% SedTypeProfiles(k).interpMethod = 'nearest';

% SedThickProfiles(k).longitude = xp0; % geodetic horizontal positions in transect k
% SedThickProfiles(k).latitude = yp0; % geodetic vertical positions in transect k
% SedThickProfiles(k).range = rangesInTransect; % distances in transect k [P(k),1]
% SedThickProfiles(k).bearing = below360(round(bearing1(k),3),'deg+');
% SedThickProfiles(k).sedimentThickness = interp2(X,Y,Z,xp0,yp0,interpMethod);
% SedThickProfiles(k).startPoint = single([yp0(1), xp0(1)]);
% SedThickProfiles(k).endPoint = single([yp0(end), xp0(end)]);
% SedThickProfiles(k).maxRange = maxRanges(k);
% SedThickProfiles(k).rangeStep = rangeStep;
% SedThickProfiles(k).interpMethod = interpMethod;
 



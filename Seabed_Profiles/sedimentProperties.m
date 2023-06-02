function Properties = sedimentProperties(composition, varargin)

    % Variable input arguments
    region = 'avg';
    if nargin == 2
        region = varargin{1};
    end
    
    % Sediment properties by region
    if strcmpi(region, 'terrace')
        Properties = terraceProperties(composition);
    
    elseif strcmpi(region, 'hill1') % abyssal hill (terrigenous)
        Properties = hill1Properties(composition);
    
    elseif strcmpi(region, 'hill2') % abyssal hill (calcareous)
        Properties = hill2Properties(composition);
    
    elseif strcmpi(region, 'plain1') % abyssal plain (terrigenous)
        Properties = plain1Properties(composition);
    
    elseif strcmpi(region, 'plain2') % abyssal plain (siliceous)
        Properties = plain2Properties(composition);
    
    elseif strcmpi(region, 'hill') % average of 'hill1' and 'hill2'
        Properties_hill1 = hill1Properties(composition);
        Properties_hill2 = hill2Properties(composition);

        fieldNames = fieldnames(Properties_hill1);
        nFields = length(fieldNames);
        for m = 1:nFields
            if strcmp(fieldNames{m}, 'numSamples')
                Properties.numSamples = ...
                    Properties_hill1.numSamples + ...
                    Properties_hill2.numSamples;
            else
                Properties.(fieldNames{m}) = mean([...
                    Properties_hill1.(fieldNames{m}), ...
                    Properties_hill2.(fieldNames{m})]);
            end
        end

    elseif strcmpi(region, 'plain') % average of 'plain1' and 'plain2'
        Properties_plain1 = plain1Properties(composition);
        Properties_plain2 = plain2Properties(composition);

        fieldNames = fieldnames(Properties_plain1);
        nFields = length(fieldNames);
        for m = 1:nFields
            if strcmp(fieldNames{m}, 'numSamples')
                Properties.numSamples = ...
                    Properties_plain1.numSamples + ...
                    Properties_plain2.numSamples;
            else
                Properties.(fieldNames{m}) = mean([...
                    Properties_plain1.(fieldNames{m}), ...
                    Properties_plain2.(fieldNames{m})]);
            end
        end

    else % region = 'avg' (average of all regions)
        Properties_terrace = terraceProperties(composition);
        Properties_hill1 = hill1Properties(composition);
        Properties_hill2 = hill2Properties(composition);
        Properties_plain1 = plain1Properties(composition);
        Properties_plain2 = plain2Properties(composition);

        fieldNames = fieldnames(Properties_terrace);
        nFields = length(fieldNames);
        for m = 1:nFields
            if strcmp(fieldNames{m}, 'numSamples')
                Properties.numSamples = ...
                    Properties_terrace.numSamples + ...
                    Properties_hill1.numSamples + ...
                    Properties_hill2.numSamples + ...
                    Properties_plain1.numSamples + ...
                    Properties_plain2.numSamples;
            else
                Properties.(fieldNames{m}) = mean([...
                    Properties_terrace.(fieldNames{m}), ...
                    Properties_hill1.(fieldNames{m}), ...
                    Properties_hill2.(fieldNames{m}), ...
                    Properties_plain1.(fieldNames{m}), ...
                    Properties_plain2.(fieldNames{m})]);
            end
        end
    end
end

function Properties = terraceProperties(composition)

    if composition == 1 % coarse sand
        Properties.grainDiameter_mm = 0.5285;
        Properties.grainDiameter_phi = 0.92;
        Properties.grainDensity_gcm3 = 2.710;
        Properties.density_gcm3 = 2.034;
        Properties.porosityRatio = 0.386;
        Properties.velocity_ms = 1836;
        Properties.velocityRatio = 1.201;
        Properties.sandRatio = 1;
        Properties.siltRatio = 0;
        Properties.clayRatio = 0;
        Properties.numSamples = 2;

    elseif composition == 2 % fine sand
        Properties.grainDiameter_mm = 0.1593;
        Properties.grainDiameter_phi = 2.65;
        Properties.grainDensity_gcm3 = 2.704;
        Properties.density_gcm3 = 1.941;
        Properties.porosityRatio = 0.456;
        Properties.velocity_ms = 1749;
        Properties.velocityRatio = 1.145;
        Properties.sandRatio = 0.909;
        Properties.siltRatio = 0.049;
        Properties.clayRatio = 0.042;
        Properties.numSamples = 22;

    elseif composition == 3 % very fine sand
        Properties.grainDiameter_mm = 0.0960;
        Properties.grainDiameter_phi = 3.38;
        Properties.grainDensity_gcm3 = 2.684;
        Properties.density_gcm3 = 1.856;
        Properties.porosityRatio = 0.5;
        Properties.velocity_ms = 1702;
        Properties.velocityRatio = 1.115;
        Properties.sandRatio = 0.819;
        Properties.siltRatio = 0.105;
        Properties.clayRatio = 0.076;
        Properties.numSamples = 12;

    elseif composition == 4 % silty sand
        Properties.grainDiameter_mm = 0.0490;
        Properties.grainDiameter_phi = 4.35;
        Properties.grainDensity_gcm3 = 2.689;
        Properties.density_gcm3 = 1.646;
        Properties.porosityRatio = 0.553;
        Properties.velocity_ms = 1702;
        Properties.velocityRatio = 1.078;
        Properties.sandRatio = 0.576;
        Properties.siltRatio = 0.289;
        Properties.clayRatio = 0.135;
        Properties.numSamples = 27;

    elseif composition == 5 % sandy silt
        Properties.grainDiameter_mm = 0.0308;
        Properties.grainDiameter_phi = 5.02;
        Properties.grainDensity_gcm3 = 2.680;
        Properties.density_gcm3 = 1.771;
        Properties.porosityRatio = 0.541;
        Properties.velocity_ms = 1652;
        Properties.velocityRatio = 1.080;
        Properties.sandRatio = 0.280;
        Properties.siltRatio = 0.592;
        Properties.clayRatio = 0.128;
        Properties.numSamples = 26;

    elseif composition == 6 % silt
        Properties.grainDiameter_mm = 0.0237;
        Properties.grainDiameter_phi = 5.40;
        Properties.grainDensity_gcm3 = 2.661;
        Properties.density_gcm3 = 1.740;
        Properties.porosityRatio = 0.563;
        Properties.velocity_ms = 1615;
        Properties.velocityRatio = 1.057;
        Properties.sandRatio = 0.078;
        Properties.siltRatio = 0.801;
        Properties.clayRatio = 0.121;
        Properties.numSamples = 19;

    elseif composition == 7 % sand-silt-clay
        Properties.grainDiameter_mm = 0.0172;
        Properties.grainDiameter_phi = 5.86;
        Properties.grainDensity_gcm3 = 2.701;
        Properties.density_gcm3 = 1.596;
        Properties.porosityRatio = 0.663;
        Properties.velocity_ms = 1579;
        Properties.velocityRatio = 1.033;
        Properties.sandRatio = 0.323;
        Properties.siltRatio = 0.416;
        Properties.clayRatio = 0.261;
        Properties.numSamples = 23;

    elseif composition == 8 % clayey silt
        Properties.grainDiameter_mm = 0.0077;
        Properties.grainDiameter_phi = 7.02;
        Properties.grainDensity_gcm3 = 2.660;
        Properties.density_gcm3 = 1.488;
        Properties.porosityRatio = 0.716;
        Properties.velocity_ms = 1549;
        Properties.velocityRatio = 1.014;
        Properties.sandRatio = 0.073;
        Properties.siltRatio = 0.600;
        Properties.clayRatio = 0.327;
        Properties.numSamples = 62;

    elseif composition == 9 % silty clay
        Properties.grainDiameter_mm = 0.0027;
        Properties.grainDiameter_phi = 8.52;
        Properties.grainDensity_gcm3 = 2.701;
        Properties.density_gcm3 = 1.421;
        Properties.porosityRatio = 0.759;
        Properties.velocity_ms = 1520;
        Properties.velocityRatio = 0.994;
        Properties.sandRatio = 0.048;
        Properties.siltRatio = 0.412;
        Properties.clayRatio = 0.540;
        Properties.numSamples = 19;

    else % composition == 10 (clay)
        Properties.grainDiameter_mm = [];
        Properties.grainDiameter_phi = [];
        Properties.grainDensity_gcm3 = [];
        Properties.density_gcm3 = [];
        Properties.porosityRatio = [];
        Properties.velocity_ms = [];
        Properties.velocityRatio = [];
        Properties.sandRatio = [];
        Properties.siltRatio = [];
        Properties.clayRatio = [];
        Properties.numSamples = [];
    end
end

function Properties = plain1Properties(composition)

    if composition == 8 % clayey silt
        Properties.grainDiameter_mm = 0.0052;
        Properties.grainDiameter_phi = 7.59;
        Properties.grainDensity_gcm3 = 2.655;
        Properties.density_gcm3 = 1.454;
        Properties.porosityRatio = 0.742;
        Properties.velocity_ms = 1528;
        Properties.velocityRatio = 0.999;
        Properties.sandRatio = 0.42;
        Properties.siltRatio = 0.557;
        Properties.clayRatio = 0.401;
        Properties.numSamples = 24;

    elseif composition == 9 % silty clay
        Properties.grainDiameter_mm = 0.0021;
        Properties.grainDiameter_phi = 8.87;
        Properties.grainDensity_gcm3 = 2.665;
        Properties.density_gcm3 = 1.348;
        Properties.porosityRatio = 0.805;
        Properties.velocity_ms = 1515;
        Properties.velocityRatio = 0.991;
        Properties.sandRatio = 0.03;
        Properties.siltRatio = 0.353;
        Properties.clayRatio = 0.617;
        Properties.numSamples = 51;
   
    elseif composition == 10 % clay
        Properties.grainDiameter_mm = 0.0014;
        Properties.grainDiameter_phi = 9.53;
        Properties.grainDensity_gcm3 = 2.663;
        Properties.density_gcm3 = 1.352;
        Properties.porosityRatio = 0.800;
        Properties.velocity_ms = 1503;
        Properties.velocityRatio = 0.983;
        Properties.sandRatio = 0.000;
        Properties.siltRatio = 0.222;
        Properties.clayRatio = 0.778;
        Properties.numSamples = 6;
        
    else
        Properties.grainDiameter_mm = [];
        Properties.grainDiameter_phi = [];
        Properties.grainDensity_gcm3 = [];
        Properties.density_gcm3 = [];
        Properties.porosityRatio = [];
        Properties.velocity_ms = [];
        Properties.velocityRatio = [];
        Properties.sandRatio = [];
        Properties.siltRatio = [];
        Properties.clayRatio = [];
        Properties.numSamples = [];
    end
end

function Properties = plain2Properties(composition)

    if composition == 6 % silt
        Properties.grainDiameter_mm = 0.0179;
        Properties.grainDiameter_phi = 5.80;
        Properties.grainDensity_gcm3 = 2.474;
        Properties.density_gcm3 = 1.447;
        Properties.porosityRatio = 0.708;
        Properties.velocity_ms = 1546;
        Properties.velocityRatio = 1.011;
        Properties.sandRatio = 0.065;
        Properties.siltRatio = 0.763;
        Properties.clayRatio = 0.172;
        Properties.numSamples = 1;

    elseif composition == 8 % clayey silt
        Properties.grainDiameter_mm = 0.0049;
        Properties.grainDiameter_phi = 7.68;
        Properties.grainDensity_gcm3 = 2.466;
        Properties.density_gcm3 = 1.228;
        Properties.porosityRatio = 0.858;
        Properties.velocity_ms = 1534;
        Properties.velocityRatio = 1.003;
        Properties.sandRatio = 0.081;
        Properties.siltRatio = 0.491;
        Properties.clayRatio = 0.428;
        Properties.numSamples = 5;

    elseif composition == 9 % silty clay
        Properties.grainDiameter_mm = 0.0024;
        Properties.grainDiameter_phi = 8.71;
        Properties.grainDensity_gcm3 = 2.454;
        Properties.density_gcm3 = 1.214;
        Properties.porosityRatio = 0.868;
        Properties.velocity_ms = 1525;
        Properties.velocityRatio = 0.997;
        Properties.sandRatio = 0.003;
        Properties.siltRatio = 0.374;
        Properties.clayRatio = 0.596;
        Properties.numSamples = 23;

    else
        Properties.grainDiameter_mm = [];
        Properties.grainDiameter_phi = [];
        Properties.grainDensity_gcm3 = [];
        Properties.density_gcm3 = [];
        Properties.porosityRatio = [];
        Properties.velocity_ms = [];
        Properties.velocityRatio = [];
        Properties.sandRatio = [];
        Properties.siltRatio = [];
        Properties.clayRatio = [];
        Properties.numSamples = [];
    end
end

function Properties = hill1Properties(composition)

    if composition == 8 % clayey silt
        Properties.grainDiameter_mm = 0.0056;
        Properties.grainDiameter_phi = 7.49;
        Properties.grainDensity_gcm3 = 2.678;
        Properties.density_gcm3 = 1.347;
        Properties.porosityRatio = 0.813;
        Properties.velocity_ms = 1522;
        Properties.velocityRatio = 0.995;
        Properties.sandRatio = 0.039;
        Properties.siltRatio = 0.587;
        Properties.clayRatio = 0.374;
        Properties.numSamples = 17;

    elseif composition == 9 % silty clay
        Properties.grainDiameter_mm = 0.0023;
        Properties.grainDiameter_phi = 8.76;
        Properties.grainDensity_gcm3 = 2.717;
        Properties.density_gcm3 = 1.344;
        Properties.porosityRatio = 0.812;
        Properties.velocity_ms = 1508;
        Properties.velocityRatio = 0.986;
        Properties.sandRatio = 0.021;
        Properties.siltRatio = 0.322;
        Properties.clayRatio = 0.657;
        Properties.numSamples = 60;

    elseif composition == 10 % clay
        Properties.grainDiameter_mm = 0.0015;
        Properties.grainDiameter_phi = 9.43;
        Properties.grainDensity_gcm3 = 2.781;
        Properties.density_gcm3 = 1.414;
        Properties.porosityRatio = 0.777;
        Properties.velocity_ms = 1493;
        Properties.velocityRatio = 0.976;
        Properties.sandRatio = 0.001;
        Properties.siltRatio = 0.190;
        Properties.clayRatio = 0.809;
        Properties.numSamples = 45;
    else
        Properties.grainDiameter_mm = [];
        Properties.grainDiameter_phi = [];
        Properties.grainDensity_gcm3 = [];
        Properties.density_gcm3 = [];
        Properties.porosityRatio = [];
        Properties.velocity_ms = [];
        Properties.velocityRatio = [];
        Properties.sandRatio = [];
        Properties.siltRatio = [];
        Properties.clayRatio = [];
        Properties.numSamples = [];
    end
end

function Properties = hill2Properties(composition)

    if any(composition == [4, 5, 6, 7]) % sand, silt and clay
        Properties.grainDiameter_mm = 0.015;
        Properties.grainDiameter_phi = 6.1;
        Properties.grainDensity_gcm3 = 2.683;
        Properties.density_gcm3 = 1.435;
        Properties.porosityRatio = 0.753;
        Properties.velocity_ms = 1556;
        Properties.velocityRatio = 1.017;
        Properties.sandRatio = [];
        Properties.siltRatio = [];
        Properties.clayRatio = [];
        Properties.numSamples = 193;

    elseif any(composition == [8, 9]) % silt and clay
        Properties.grainDiameter_mm = 0.006;
        Properties.grainDiameter_phi = 7.3;
        Properties.grainDensity_gcm3 = 2.656;
        Properties.density_gcm3 = 1.404;
        Properties.porosityRatio = 0.769;
        Properties.velocity_ms = 1536;
        Properties.velocityRatio = 1.004;
        Properties.sandRatio = [];
        Properties.siltRatio = [];
        Properties.clayRatio = [];
        Properties.numSamples = 166;

    else
        Properties.grainDiameter_mm = [];
        Properties.grainDiameter_phi = [];
        Properties.grainDensity_gcm3 = [];
        Properties.density_gcm3 = [];
        Properties.porosityRatio = [];
        Properties.velocity_ms = [];
        Properties.velocityRatio = [];
        Properties.sandRatio = [];
        Properties.siltRatio = [];
        Properties.clayRatio = [];
        Properties.numSamples = [];
    end
end

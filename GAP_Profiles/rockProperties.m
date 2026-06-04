function Properties = rockProperties(origin, composition)

if origin == 1 % sedimentary rock

    if composition == 1 % conglomerate (terrigeneous)
        Properties.grainDensity_gcm3 = 2.718;
        Properties.density_gcm3 = 2.594;
        Properties.porosityRatio = 0.071;
        Properties.velocity_ms = 4250;
        Properties.velocityRatio = 1.932;

    elseif composition == 2 % sandstone (terrigeneous)
        Properties.grainDensity_gcm3 = 2.647;
        Properties.density_gcm3 = 2.442;
        Properties.porosityRatio = 0.130;
        Properties.velocity_ms = 4585;
        Properties.velocityRatio = 2.149; % 1.75 in Hamilton (1980)

    elseif composition == 3 % siltstone (terrigeneous)
        Properties.grainDensity_gcm3 = 2.832;
        Properties.density_gcm3 = 2.170;
        Properties.porosityRatio = 0.200;
        Properties.velocity_ms = 2489;
        Properties.velocityRatio = 2.489;

    elseif composition == 4 % claystone (terrigeneous)
        Properties.grainDensity_gcm3 = 2.604;
        Properties.density_gcm3 = 2.265;
        Properties.porosityRatio = 0.217;
        Properties.velocity_ms = 2580;
        Properties.velocityRatio = 2.457;

    elseif composition == 5 % shale (terrigeneous)
        Properties.grainDensity_gcm3 = 2.699;
        Properties.density_gcm3 = 2.443;
        Properties.porosityRatio = 0.154;
        Properties.velocity_ms = 5447;
        Properties.velocityRatio = 2.707; % 2.6 in Hamilton (1980)

    elseif composition == 6 % chalk (calcareous)
        Properties.grainDensity_gcm3 = 2.702;
        Properties.density_gcm3 = 2.380;
        Properties.porosityRatio = 0.172;
        Properties.velocity_ms = 2100;
        Properties.velocityRatio = 1.900;

    elseif composition == 7 % limestone (calcareous)
        Properties.grainDensity_gcm3 = 2.724;
        Properties.density_gcm3 = 2.639;
        Properties.porosityRatio = 0.057;
        Properties.velocity_ms = 5894;
        Properties.velocityRatio = 1.982; % 1.84 in Hamilton (1979)

    elseif composition == 8 % dolomite (calcareous)
        Properties.grainDensity_gcm3 = 2.788;
        Properties.density_gcm3 = 2.725;
        Properties.porosityRatio = 0.048;
        Properties.velocity_ms = 5450;
        Properties.velocityRatio = 1.724;
 
    elseif composition == 9 % calcite (calcareous)
        Properties.grainDensity_gcm3 = 2.613;
        Properties.density_gcm3 = 2.440;
        Properties.porosityRatio = 0.109;
        Properties.velocity_ms = 4341;
        Properties.velocityRatio = 1.886;

    elseif composition == 10 % oolite (calcareous)
        Properties.grainDensity_gcm3 = 2.661;
        Properties.density_gcm3 = 2.489;
        Properties.porosityRatio = 0.120;
        Properties.velocity_ms = 4582;
        Properties.velocityRatio = 1.871;

    elseif composition == 11 % chert (siliceous)
        Properties.grainDensity_gcm3 = 2.686;
        Properties.density_gcm3 = 2.630;
        Properties.porosityRatio = 0.033;
        Properties.velocity_ms = 5265;
        Properties.velocityRatio = 1.526;

    end

elseif origin == 2 % metamorphic rock

    if composition == 1 % amphibolite
        Properties.grainDensity_gcm3 = 3.080;
        Properties.density_gcm3 = 2.980;
        Properties.porosityRatio = 0.031;
        Properties.velocity_ms = 6229;
        Properties.velocityRatio = 1.862;

    elseif composition == 2 % gneiss
        Properties.grainDensity_gcm3 = 2.750;
        Properties.density_gcm3 = 2.710;
        Properties.porosityRatio = 0.023;
        Properties.velocity_ms = 5620;
        Properties.velocityRatio = 2.409;

    elseif composition == 3 % marble
        Properties.grainDensity_gcm3 = 2.765;
        Properties.density_gcm3 = 2.748;
        Properties.porosityRatio = 0.010;
        Properties.velocity_ms = 5886;
        Properties.velocityRatio = 1.873;

    elseif composition == 4 % quartzite
        Properties.grainDensity_gcm3 = 2.792;
        Properties.density_gcm3 = 2.733;
        Properties.porosityRatio = 0.039;
        Properties.velocity_ms = 5532;
        Properties.velocityRatio = 1.716;

    elseif composition == 5 % schist
        Properties.grainDensity_gcm3 = 2.886;
        Properties.density_gcm3 = 2.770;
        Properties.porosityRatio = 0.062;
        Properties.velocity_ms = 5677;
        Properties.velocityRatio = 2.570;

    elseif composition == 6 % slate
        Properties.grainDensity_gcm3 = 2.780;
        Properties.density_gcm3 = 2.743;
        Properties.porosityRatio = 0.024;
        Properties.velocity_ms = 5294;
        Properties.velocityRatio = 2.082;

    end

else % igneous rock
    if composition == 1 % basalt (mafic)
        Properties.grainDensity_gcm3 = 2.949;
        Properties.density_gcm3 = 2.799;
        Properties.porosityRatio = 0.078;
        Properties.velocity_ms = 5705;
        Properties.velocityRatio = 1.771;
    
    elseif composition == 2 % diabase (mafic)
        Properties.grainDensity_gcm3 = 3.003;
        Properties.density_gcm3 = 2.996;
        Properties.porosityRatio = 0.004;
        Properties.velocity_ms = 6361;
        Properties.velocityRatio = 1.807;

    elseif composition == 3 % gabbro (mafic)
        Properties.grainDensity_gcm3 = 3.024;
        Properties.density_gcm3 = 3.004;
        Properties.porosityRatio = 0.01;
        Properties.velocity_ms = 6402;
        Properties.velocityRatio = 1.893;

    elseif composition == 4 % norite (mafic)
        Properties.grainDensity_gcm3 = 3.290;
        Properties.density_gcm3 = 2.980;
        Properties.porosityRatio = 0.137;
        Properties.velocity_ms = 6456;
        Properties.velocityRatio = 1.907;
   
    elseif composition == 5 % andesite (intermediate)
        Properties.grainDensity_gcm3 = 2.843;
        Properties.density_gcm3 = 2.660;
        Properties.porosityRatio = 0.100;
        Properties.velocity_ms = 5392;
        Properties.velocityRatio = 1.774;
   
    elseif composition == 6 % diorite (intermediate)
        Properties.grainDensity_gcm3 = 2.752;
        Properties.density_gcm3 = 2.650;
        Properties.porosityRatio = 0.059;
        Properties.velocity_ms = 5340;
        Properties.velocityRatio = 1.648;
   
    elseif composition == 7 % granite (felsic)
        Properties.grainDensity_gcm3 = 2.740;
        Properties.density_gcm3 = 2.690;
        Properties.porosityRatio = 0.029;
        Properties.velocity_ms = 5417;
        Properties.velocityRatio = 1.752;
   
    elseif composition == 8 % quartz (felsic)
        Properties.grainDensity_gcm3 = 2.672;
        Properties.density_gcm3 = 2.650;
        Properties.porosityRatio = 0.015;
        Properties.velocity_ms = 5356;
        Properties.velocityRatio = 1.751;
   
    elseif composition == 9 % rhyolite (felsic)
        Properties.grainDensity_gcm3 = 2.831;
        Properties.density_gcm3 = 2.540;
        Properties.porosityRatio = 0.16;
        Properties.velocity_ms = 5545;
        Properties.velocityRatio = 1.929;
    
    elseif composition == 10 % syenite (felsic)
        Properties.grainDensity_gcm3 = 2.782;
        Properties.density_gcm3 = 2.763;
        Properties.porosityRatio = 0.011;
        Properties.velocity_ms = 5350;
        Properties.velocityRatio = 1.672;
   
    elseif composition == 11 % tonalite (felsic)
        Properties.grainDensity_gcm3 = 2.786;
        Properties.density_gcm3 = 2.762;
        Properties.porosityRatio = 0.014;
        Properties.velocity_ms = 5100;
        Properties.velocityRatio = 1.752;
    
    elseif composition == 12 % dunite (ultramafic)
        Properties.grainDensity_gcm3 = 3.322;
        Properties.density_gcm3 = 3.287;
        Properties.porosityRatio = 0.015;
        Properties.velocity_ms = 7155;
        Properties.velocityRatio = 1.611;
   
    elseif composition == 13 % peridotite (ultramafic)
        Properties.grainDensity_gcm3 = 2.868;
        Properties.density_gcm3 = 2.853;
        Properties.porosityRatio = 0.008;
        Properties.velocity_ms = 7055;
        Properties.velocityRatio = 1.841;
    end

end
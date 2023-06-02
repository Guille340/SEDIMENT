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
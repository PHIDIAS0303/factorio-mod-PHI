return {
    -- BASE 0
    -- A 7
    ['solar-panel'] = {
        name = 'solar-panel',
        max = settings.startup['PHI-MB-ENERGY'].value
    },
    -- A 7
    ['accumulator'] = {
        name = 'accumulator',
        max = settings.startup['PHI-MB-ENERGY'].value
    },
    -- A 2
    ['boiler'] = {
        name = 'boiler'
    },
    -- A 2
    ['steam-engine'] = {
        type = 'generator',
        name = 'steam-engine'
    },
    -- A 2
    ['nuclear-reactor'] = {
        type = 'reactor',
        name = 'nuclear-reactor'
    },
    -- BASE 5
    -- A 2
    ['heat-pipe'] = {
        name = 'heat-pipe'
    },
    -- A 2
    ['heat-exchanger'] = {
        type = 'boiler',
        name = 'heat-exchanger'
    },
    -- A 2
    ['steam-turbine'] = {
        type = 'generator',
        name = 'steam-turbine'
    },
    -- SPACE_AGE 0
    -- A 2
    ['fusion-reactor'] = {
        mod = 'space-age',
        name = 'fusion-reactor'
    },
    -- A 2
    ['fusion-generator'] = {
        mod = 'space-age',
        name = 'fusion-generator'
    },
    -- A 2
    ['heating-tower'] = {
        mod = 'space-age',
        type = 'reactor',
        name = 'heating-tower',
        tech = 'heating-tower'
    },
}

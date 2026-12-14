return {
    ['machine'] = {
        -- BASE 0
        -- A 2
        ['assembling-machine'] = {
            type = 'assembling-machine',
            name = 'assembling-machine',
            ref_name = 'assembling-machine-3',
            tech = 'automation-3',
            min = 4,
            max = settings.startup['PHI-MB-MACHINE'].value + 2
        },
        -- A 2
        ['electric-furnace'] = {
            type = 'furnace',
            name = 'electric-furnace',
            tech = 'advanced-material-processing-2'
        },
        -- A 2
        ['oil-refinery'] = {
            type = 'assembling-machine',
            name = 'oil-refinery',
            tech = 'oil-processing'
        },
        -- A 2
        ['chemical-plant'] = {
            type = 'assembling-machine',
            name = 'chemical-plant',
            tech = 'oil-processing'
        },
        -- A 2
        ['centrifuge'] = {
            type = 'assembling-machine',
            name = 'centrifuge',
            tech = 'uranium-processing'
        },
        -- BASE 5
        -- A 2
        ['lab'] = {
            type = 'lab',
            name = 'lab',
            tech = 'automation'
        },
        -- A 2
        ['electric-mining-drill'] = {
            type = 'mining-drill',
            name = 'electric-mining-drill',
            tech = 'automation'
        },
        -- A 2
        ['pumpjack'] = {
            type = 'mining-drill',
            name = 'pumpjack',
            tech = 'automation'
        },
        -- A 2
        ['laser-turret'] = {
            type = 'electric-turret',
            name = 'laser-turret',
            tech = 'laser-turret'
        },
        -- A 2
        ['flamethrower-turret'] = {
            type = 'fluid-turret',
            name = 'flamethrower-turret',
            tech = 'flamethrower'
        },
        -- BASE 10
        -- A 2
        ['gun-turret'] = {
            type = 'ammo-turret',
            name = 'gun-turret',
            tech = 'gun-turret'
        },
        -- A 2
        ['radar'] = {
            type = 'radar',
            name = 'radar',
            tech = 'automation'
        },
        -- SPACE_AGE 0
        -- A 2
        ['railgun-turret'] = {
            mod = 'space-age',
            type = 'ammo-turret',
            name = 'railgun-turret',
            tech = 'railgun'
        },
        -- A 2
        ['rocket-turret'] = {
            mod = 'space-age',
            type = 'ammo-turret',
            name = 'rocket-turret',
            tech = 'rocket-turret'
        },
        -- A 2
        ['tesla-turret'] = {
            mod = 'space-age',
            type = 'electric-turret',
            name = 'tesla-turret',
            tech = 'tesla-weapons'
        },
        -- A 2
        ['foundry'] = {
            mod = 'space-age',
            type = 'assembling-machine',
            name = 'foundry',
            tech = 'foundry'
        },
        -- A 2
        ['big-mining-drill'] = {
            mod = 'space-age',
            type = 'mining-drill',
            name = 'big-mining-drill',
            tech = 'big-mining-drill'
        },
        -- SPACE_AGE 5
        -- A 2
        ['biochamber'] = {
            mod = 'space-age',
            type = 'assembling-machine',
            name = 'biochamber',
            tech = 'biochamber'
        },
        -- A 2
        ['crusher'] = {
            mod = 'space-age',
            type = 'assembling-machine',
            name = 'crusher',
            tech = 'space-platform'
        },
        -- A 2
        ['biolab'] = {
            mod = 'space-age',
            type = 'lab',
            name = 'biolab',
            tech = 'biolab'
        },
        -- A 2
        ['cryogenic-plant'] = {
            mod = 'space-age',
            type = 'assembling-machine',
            name = 'cryogenic-plant',
            tech = 'cryogenic-plant'
        },
        -- A 2
        ['electromagnetic-plant'] = {
            mod = 'space-age',
            type = 'assembling-machine',
            name = 'electromagnetic-plant',
            tech = 'electromagnetic-plant'
        },
        -- SPACE_AGE 10
        -- A 2
        ['thruster'] = {
            mod = 'space-age',
            type = 'thruster',
            name = 'thruster',
            tech = 'space-platform-thruster'
        },
        -- A 2
        ['agricultural-tower'] = {
            mod = 'space-age',
            type = 'agricultural-tower',
            name = 'agricultural-tower',
            tech = 'agriculture'
        },
        -- RECYCLER 0
        -- A 2
        ['recycler'] = {
            mod = 'recycler',
            type = settings.startup['PHI-GM'].value == 'VP'
            and 'assembling-machine'
            or 'furnace',
            name = 'recycler',
            tech = 'recycling'
        },
    },
    ['turret_effect'] = {
        {
            type = 'ammo-turret',
            name = 'gun-turret',
            tech = 'physical-projectile-damage-'
        },
        {
            type = 'fluid-turret',
            name = 'flamethrower-turret',
            tech = 'refined-flammables-'
        }
    }
}

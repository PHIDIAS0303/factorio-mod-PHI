return {
    ['armor'] = {
        ['power-armor-mk3'] = {
            enabled = not mods['space-age'],
            technology = 'power-armor-mk2',
            grid = {
                width = 10,
                height = 12
            }

        },
        ['mech-armor-mk2'] = {
            enabled = mods['space-age'],
            technology = 'mech-armor',
            grid = {
                width = 12,
                height = 12
            }

        },
    },
    ['equipment'] = {
        -- BASE 0
        -- A 2
        ['battery-equipment'] = {
            type = 'battery-equipment',
            name = 'battery',
            ref_name = mods['space-age']
            and 'battery-mk3-equipment'
            or 'battery-mk2-equipment',
            tech = mods['space-age']
            and 'battery-mk3-equipment'
            or 'battery-mk2-equipment',
            min = mods['space-age']
            and 4
            or 3,
            max = settings.startup['PHI-MB-EQUIPMENT'].value + (
                mods['space-age']
                and 2
                or 1
            )
        },
        -- A 2 
        ['discharge-defense-equipment'] = {
            type = 'active-defense-equipment',
            name = 'discharge-defense',
            tech = 'discharge-defense-equipment'
        },
        -- A 2
        ['energy-shield-equipment'] = {
            type = 'energy-shield-equipment',
            name = 'energy-shield',
            ref_name = 'energy-shield-mk2-equipment',
            tech = 'energy-shield-mk2-equipment',
            min = 3,
            max = settings.startup['PHI-MB-EQUIPMENT'].value + 1
        },
        -- A 2
        ['exoskeleton-equipment'] = {
            type = 'movement-bonus-equipment',
            name = 'exoskeleton',
            tech = 'exoskeleton-equipment'
        },
        -- A 2
        ['fission-reactor-equipment'] = {
            type = 'generator-equipment',
            name = 'fission-reactor',
            ref_name = 'fission-reactor-equipment',
            tech = 'fission-reactor-equipment'
        },
        -- BASE 5
        -- A 1
        ['night-vision-equipment'] = {
            type = 'night-vision-equipment',
            name = 'night-vision',
            tech = 'night-vision-equipment',
            max = math.min(
                2,
                settings.startup['PHI-MB-EQUIPMENT'].value
            )
        },
        -- A 2
        ['personal-laser-defense-equipment'] = {
            type = 'active-defense-equipment',
            name = 'personal-laser-defense',
            tech = 'personal-laser-defense-equipment'
        },
        -- A 2
        ['personal-roboport-equipment'] = {
            type = 'roboport-equipment',
            name = 'personal-roboport',
            ref_name = 'personal-roboport-mk2-equipment',
            tech = 'personal-roboport-mk2-equipment',
            min = 3,
            max = settings.startup['PHI-MB-EQUIPMENT'].value + 1
        },
        -- A 2
        ['solar-panel-equipment'] = {
            type = 'solar-panel-equipment',
            name = 'solar-panel',
            tech = 'solar-panel-equipment',
            base = 30,
        },
        -- SPACE_AGE 0
        -- A 2
        ['fusion-reactor-equipment'] = {
            mod = 'space-age',
            type = 'generator-equipment',
            name = 'fusion-reactor',
            tech = 'fusion-reactor-equipment'
        },
        -- A 2
        ['toolbelt-equipment'] = {
            mod = 'space-age',
            type = 'inventory-bonus-equipment',
            name = 'toolbelt',
            tech = 'toolbelt-equipment'
        }
    },
    ['equipment_locale'] = {
        {
            type = 'battery-equipment',
            name_prefix = 'battery-mk',
            min = 4,
            max = settings.startup['PHI-MB-EQUIPMENT'].value + 2
        },
        {
            type = 'energy-shield-equipment',
            name_prefix = 'energy-shield-mk',
            min = 3,
            max = settings.startup['PHI-MB-EQUIPMENT'].value + 1
        },
        {
            type = 'roboport-equipment',
            name = 'personal-roboport-equipment',
            name_prefix = 'personal-roboport-mk',
            min = 3,
            max = settings.startup['PHI-MB-EQUIPMENT'].value + 1
        }
    }
}

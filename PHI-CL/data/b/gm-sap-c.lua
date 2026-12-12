return {
    ['assembling-machine'] = {
        ['electromagnetic-plant'] = {
            'assembling-machine-3',
            'electromagnetic-plant'
        },
        ['cryogenic-plant'] = {
            'oil-refinery',
            'chemical-plant',
            'cryogenic-plant'
        },
    },
    ['technology'] = {
        -- BASE 0
        ['cargo-landing-pad'] = {
            effects = {
                {type = 'cargo-landing-pad-count', modifier = 1}
            },
            icons = util.technology_icon_constant_productivity('__base__/graphics/technology/rocket-silo.png'),
            order = 'a-i-a'
        },
        -- SPACE_AGE 0
        ['landing-pad-unloading-bay'] = {
            effects = {
                {type = 'max-cargo-bay-unloading-distance', modifier = 8}
            },
            icons = util.technology_icon_constant_productivity('__space-age__/graphics/technology/cargo-unloading-bay.png'),
            order = 'a-i-b'
        }
    }
}
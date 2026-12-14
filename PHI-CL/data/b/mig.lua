local mod_graphic_location = '__PHI-CL__/graphics/'
local mod_tint = {
    [2] = {r=140, g=142, b=200},
    [3] = {r=242, g=161, b=26},
    [4] = {r=255, g=254, b=42},
    [5] = {r=54, g=228, b=255},
    [6] = {r=253, g=0, b=97},
    [7] = {r=0, g=209, b=102},
    [8] = {r=233, g=63, b=233}
}

if not (settings.startup['PHI-MI'].value and settings.startup['PHI-MI-GENERIC'].value)
and (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value == '') then return end

local local function merge_allowed_list(field, values)
    if not values then return field end

    if not field then
        field = {}
    end

    local merged = {}

    if type(field) ~= 'table' then
        field = {field}
    end

    for _, v in pairs(field) do
        merged[v] = true
    end

    for _, v in pairs(values) do
        if not merged[v] then
            merged[v] = true
            table.insert(field, v)
        end
    end

    return field
end

-- MIG C 1 BASE ARMOR_EQUIPMENT
if data.raw['active-defense-equipment'] then
    local equipment = data.raw['active-defense-equipment']['discharge-defense-equipment']

    if equipment then
        equipment.automatic = true
    end
end

-- MIG C 1 BASE ENTITY
if data.raw['programmable-speaker'] then
    local entity = data.raw['programmable-speaker']['programmable-speaker']

    if entity then
        entity.energy_source.usage_priority = 'primary-input'
    end
end

-- MIG C 1 BASE ENTITY
if data.raw['fluid-turret'] then
    local entity = data.raw['fluid-turret']['flamethrower-turret']

    if entity then
        table.insert(
            entity.attack_parameters.fluids,
            {type = 'sulfuric-acid', damage_modifier = 1.2}
        )
    end
end

-- MI C 1 BASE ENTITY
if data.raw['lamp'] then
    for _, v in pairs(data.raw['lamp']) do
        for _, c in pairs({'light', 'light_when_colored'}) do
            if not v[c] then
                v[c] = {}
            end

            v[c].color = {1, 1, 1}
        end
    end
end

-- MI C 1 BASE ENTITY
if data.raw['land-mine'] then
    for _, v in pairs(data.raw['land-mine']) do
        v.flags = {
            'placeable-player',
            'placeable-enemy',
            'player-creation',
            'not-on-map'
        }
    end
end

-- MI C 1 BASE ENTITY
if data.raw['locomotive'] then
    for _, v in pairs(data.raw['locomotive']) do
        v.reversing_power_modifier = 1
    end
end

-- MIG C 1 BASE ENTITY
if data.raw['reactor'] then
    for _, v in pairs(data.raw['reactor']) do
        v.scale_energy_usage = v.fast_replaceable_group
        and v.fast_replaceable_group == 'reactor'
        or false
    end
end

-- MIG C 3 BASE ENTITY,ITEM
-- MIG A 1 BASE RECIPE
if data.raw['valve'] then
    for _, v in pairs(data.raw['valve']) do
        local item = data.raw.item[v.name]
        item.hidden = false
        item.subgroup = 'energy-pipe-distribution'

        v.hidden = false
        v.heating_energy = nil

        data:extend({{
            type = 'recipe',
            name = v.name,
            energy_required = 1,
            enabled = true,
            categories = {
                'crafting'
            },
            icon = item.icon,
            icon_size = 64,
            order = 'zc',
            allow_productivity = false,
            ingredients = {
                {type = 'item', name = 'pipe', amount = 2},
                {type = 'item', name = 'electronic-circuit', amount = 3}
            },
            results = {
                {type = 'item', name = v.name, amount = 1}
            },
            main_product = v.name,
            localised_name = {'entity-name.' .. v.name},
            localised_description = {'entity-description.' .. v.name}
        }})
    end
end

-- MIG A 1 BASE ENTITY,ITEM,RECIPE
if data.raw['offshore-pump'] and data.raw['offshore-pump']['offshore-pump'] then
    local item = table.deepcopy(data.raw['item']['offshore-pump'])
    item.name = 'super-pump'
    item.place_result = item.name
    item.order = 'b[fluids]-a[super-pump]-o'
    item.icons = {
        {
            icon = '__base__/graphics/icons/offshore-pump.png',
            tint = mod_tint[2],
            icon_size = 64,
            icon_mipmaps = 4
        }
    }
    item.icon = nil
    item.icon_size = nil
    item.icon_mipmaps = nil
    item.localised_name = {
        '',
        {'name.super-entity'},
        {'entity-name.pump'}
    }
    data:extend({item})

    local entity = table.deepcopy(data.raw['offshore-pump']['offshore-pump'])
    entity.name = item.name
    entity.minable.result = item.name
    entity.type = 'assembling-machine'
    entity.crafting_categories = {
        'super-pump-fluid'
    }
    entity.crafting_speed = 1
    entity.energy_source = {
        type = 'void'
    }
    entity.fluid_boxes = {{
        production_type = 'output',
        pipe_covers = table.deepcopy(entity.fluid_box.pipe_covers),
        volume = 100,
        pipe_connections = {{
            flow_direction = 'output',
            connection_category = mods['space-age']
            and {'default', 'fusion-plasma'}
            or {'default'},
            direction = defines.direction.south,
            position = {0, 0}
        }}
    }}
    entity.fluid_box = nil
    entity.fluid_boxes_off_when_no_fluid_recipe = false
    entity.effect_receiver = {
        uses_module_effects = false,
        uses_beacon_effects = false
    }
    entity.allowed_effects = {
        'consumption'
    }
    entity.tile_buildability_rules = nil
    entity.fluid_source_offset = nil
    entity.localised_name = {
        '',
        {'name.super-entity'},
        {'entity-name.pump'}
    }
    data:extend({entity})
    data:extend({{
        type = 'recipe',
        name = item.name,
        energy_required = 2,
        enabled = true,
        categories = {
            'crafting'
        },
        ingredients = {
            {type = 'item', name = 'electronic-circuit', amount = 2},
            {type = 'item', name = 'pipe', amount = 1},
            {type = 'item', name = 'iron-gear-wheel', amount = 1}
        },
        results = {
            {type = 'item', name = item.name, amount = 1}
        },
        main_product = item.name,
        localised_name = {
            '',
            {'name.super-entity'},
            {'entity-name.pump'}
        }
    }})
end

-- MIG C 1 BASE ENTITY
-- MIG C 1 SPACE_AGE ENTITY
if data.raw['mining-drill'] then
    for _, v in pairs(data.raw['mining-drill']) do
        v.filter_count = 5
        v.drops_full_belt_stacks = mods['space-age']
        and true
        or nil
    end
end

-- MIG C 2 BASE MODULE
if data.raw['module'] then
    for v = 2, 3 do
        local n = 'efficiency-module-' .. v
        local module = data.raw['module'][n]

        if module and module.effect and module.effect.consumption then
            module.effect.consumption = math.min(
                -0.3 * v,
                module.effect.consumption
            )
        end
    end
end

-- MIG C 1 BASE RECIPE
local landfill = data.raw.recipe['landfill']

if landfill then
    for _, v in pairs(landfill.ingredients) do
        if v.type == 'item' and v.name == 'stone' then
            v.amount = math.min(
                20,
                v.amount
            )
            break
        end
    end
end

-- MIG C 1 BASE RECIPE
local selector_combinator = data.raw.recipe['selector-combinator']

if selector_combinator then
    selector_combinator.ingredients = {
        {type = 'item', name = 'advanced-circuit', amount = 5},
        {type = 'item', name = 'decider-combinator', amount = 2}
    }
end

-- MIG A 1 BASE RECIPE_CATEGORY
data:extend({{
    type='recipe-category',
    name='super-pump-fluid'
}})

-- MIG A 8 BASE RECIPE
-- MIG A 14 SPACE_AGE RECIPE
for _, v in pairs(data.raw.fluid) do
    if v.subgroup == 'fluid' then
        data:extend({{
            type = 'recipe',
            name = 'super-pump-' .. v.name,
            categories = {
                'super-pump-fluid'
            },
            energy_required = 1,
            enabled = false,
            ingredients = {},
            results = {
                {type = 'fluid', name = v.name, amount = 12000, temperature = v.default_temperature or 15}
            },
            main_product = v.name,
            hide_from_player_crafting = true,
            hidden = false,
            hidden_in_factoriopedia = true,
            allow_productivity = false,
            localised_name = {'fluid-name.' .. v.name}
        }})
    end
end

if data.raw.fluid['water'] then
    local recipe = data.raw.recipe['super-pump-water']

    if recipe then
        recipe.enabled = true
    end
end

-- MIG A 72 BASE VIRTUAL_SIGNAL
local vir_sig = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ'
local s = {}

for i = 1, #vir_sig do
    local char = vir_sig:sub(i, i)
    local is_number = i < 11

    for _, j in pairs({'A', 'B'}) do
        table.insert(s, {
            type = 'virtual-signal',
            name = 'signal-' .. char .. j,
            icon = string.format(
                '__PHI-CL__/graphics/signal-%s/signal_%s.png',
                j,
                char
            ),
            icon_size = j == 'B'
            and 32
            or 64,
            subgroup = is_number
            and 'virtual-signal-number-2'
            or 'virtual-signal-letter-2',
            order = string.format(
                '%s-[%s-%s]',
                is_number
                and 'b[numbers]'
                or 'c[letters]',
                j,
                char
            ),
            localised_name = {
                'phi-cl.combine',
                {'virtual-signal-name.signal-' .. char},
                j == 'A'
                and '(II)'
                or '(III)'
            }
        })
    end
end

data:extend(s)

-- MIG A 3 BASE ITEM_CATEGORY
data:extend({
{
    type = 'item-group',
    name = 'signals-2',
    order = 'g2',
    localised_name = {
        'phi-cl.combine',
        {'item-group-name.signals'},
        '(II)'
    },
    localised_description = {'item-group-description.signals'},
    icon = '__PHI-CL__/graphics/signals.png',
    icon_size = 64,
},
{
    type = 'item-subgroup',
    name = 'virtual-signal-number-2',
    group = 'signals-2',
    order = 'b',
    localised_name = {
        'phi-cl.combine',
        {'item-subgroup-name.virtual-signal-number'},
        '(II)'
    },
    localised_description = {'item-subgroup-description.virtual-signal-number'}
},
{
    type = 'item-subgroup',
    name = 'virtual-signal-letter-2',
    group = 'signals-2',
    order = 'c',
    localised_name = {
        'phi-cl.combine',
        {'item-subgroup-name.virtual-signal-letter'},
        '(II)'
    },
    localised_description = {'item-subgroup-description.virtual-signal-letter'}
}})

-- MIG A 1 ELEVATED_RAILS ENTITY
if mods['elevated-rails'] and data.raw['electric-pole'] and data.raw['electric-pole']['big-electric-pole'] then
    local entity = table.deepcopy(data.raw['electric-pole']['big-electric-pole'])
    entity.name = 'rail-support-pole-electric'
    entity.hidden = true
    entity.hidden_in_factoriopedia = true
    entity.minable.result = nil
    entity.maximum_wire_distance = math.floor(data.raw['rail-support']['rail-support'].support_range * 2)
    entity.supply_area_distance = 0
    entity.water_reflection = nil
    entity.pictures = nil
    entity.active_picture = nil
    entity.collision_box = {
        {0, 0},
        {0, 0}
    }
    entity.selection_box = nil
    entity.collision_mask = {
        colliding_with_tiles_only = true,
        layers = {},
        not_colliding_with_itself = true
    }
    entity.flags = {
        'hide-alt-info',
        'not-blueprintable',
        'not-deconstructable',
        'not-flammable',
        'not-on-map',
        'not-selectable-in-game',
        'placeable-off-grid',
        'placeable-player'
    }
    entity.next_upgrade = nil
    entity.selection_priority = 49
    entity.order = 'zz'
    data:extend({entity})
end

-- MIG A 1 SPACE_AGE ENTITY
if mods['space-age'] and data.raw['lightning-attractor'] and data.raw['lightning-attractor']['lightning-rod'] then
    local entity = table.deepcopy(data.raw['lightning-attractor']['lightning-rod'])
    entity.name = 'rail-support-pole-lightning'
    entity.enabled = false
    entity.hidden = true
    entity.hidden_in_factoriopedia = true
    entity.minable.result = nil
    entity.range_elongation = math.floor(data.raw['rail-support']['rail-support'].support_range * 2)
    entity.water_reflection = nil
    entity.chargable_graphics = nil
    entity.collision_box = {
        {0, 0},
        {0, 0}
    }
    entity.selection_box = nil
    entity.collision_mask = {
        colliding_with_tiles_only = true,
        layers = {},
        not_colliding_with_itself = true
    }
    entity.flags = {
        'hide-alt-info',
        'not-blueprintable',
        'not-deconstructable',
        'not-flammable',
        'not-on-map',
        'not-selectable-in-game',
        'placeable-off-grid',
        'placeable-player'
    }
    entity.next_upgrade = nil
    entity.selection_priority = 49
    entity.order = 'zz'
    data:extend({entity})
end

-- MIG A 1 BASE ENTITY,ITEM,RECIPE,RESEARCH_EFFECT
local steel_chest = data.raw['container'] and data.raw['container']['steel-chest']

if steel_chest then
    local steel_processing = data.raw.technology['steel-processing']
    local item = table.deepcopy(data.raw['item']['steel-chest'])
    item.name = 'trash-chest'
    item.place_result = item.name
    item.subgroup = 'storage'
    item.order = 'b[storage]-h[trash-chest]'
    item.icons = {
        {
            icon = item.icon or '__base__/graphics/icons/steel-chest.png',
            tint = mod_tint[8],
            icon_size = item.icon_size
            or 64,
            icon_mipmaps = item.icon_mipmaps
            or 4
        }
    }
    item.icon = nil
    item.icon_size = nil
    item.icon_mipmaps = nil
    item.localised_name = {
        '',
        {'name.trash-entity'},
        {'entity-name.steel-chest'}
    }
    data:extend({item})

    local entity = table.deepcopy(steel_chest)
    entity.name = item.name
    entity.minable.result = item.name
    entity.inventory_size = 1
    entity.max_logistic_slots = 0
    entity.trash_inventory_size = 0
    entity.type = 'infinity-container'
    entity.gui_mode = 'none'
    entity.erase_contents_when_mined = true
    entity.preserve_contents_when_created = true
    entity.quality_affects_inventory_size = false
    entity.logistic_mode = nil
    entity.next_upgrade = nil
    entity.surface_conditions = nil
    entity.picture.layers[1].tint = mod_tint[8]
    entity.localised_name = {
        '',
        {'name.trash-entity'},
        {'entity-name.steel-chest'}
    }
    data:extend({entity})

    data:extend({{
        type = 'recipe',
        name = item.name,
        energy_required = 2,
        enabled = steel_processing
        and false
        or true,
        categories = {
            'crafting'
        },
        ingredients = {
            {type = 'item', name = 'steel-chest', amount = 1}
        },
        results = {
            {type = 'item', name = item.name, amount = 1}
        },
        main_product = item.name,
        localised_name = {
            '',
            {'name.trash-entity'},
            {'entity-name.steel-chest'}
        }
    }})

    if steel_processing then
        table.insert(
            steel_processing.effects,
            {type = 'unlock-recipe', recipe = item.name}
        )
    end
end

-- MIG A 1 BASE ENTITY,ITEM,RECIPE,RESEARCH_EFFECT
if data.raw['pipe'] then
    local pipe = data.raw['pipe']['pipe']

    if pipe then
        local automation = data.raw.technology['automation']
        local item = table.deepcopy(data.raw['item']['pipe'])
        item.name = 'trash-pipe'
        item.place_result = item.name
        item.subgroup = 'energy-pipe-distribution'
        item.order = 'a[pipe]-c[trash-pipe]'
        item.icons = {
            {
                icon = item.icon or '__base__/graphics/icons/pipe.png',
                tint = mod_tint[8],
                icon_size = item.icon_size
                or 64,
                icon_mipmaps = item.icon_mipmaps
                or 4
            }
        }
        item.icon = nil
        item.icon_size = nil
        item.icon_mipmaps = nil
        item.localised_name = {
            '',
            {'name.trash-entity'},
            {'entity-name.pipe'}
        }
        data:extend({item})

        local entity = table.deepcopy(pipe)
        entity.name = item.name
        entity.minable.result = item.name
        entity.type = 'infinity-pipe'
        entity.gui_mode = 'none'
        entity.erase_contents_when_mined = true
        entity.next_upgrade = nil

        for _, v in pairs(entity.pictures) do
            v.tint = mod_tint[8]

            if v.hr_version then
                v.hr_version.tint = mod_tint[8]
            end
        end

        entity.localised_name = {
            '',
            {'name.trash-entity'},
            {'entity-name.pipe'}
        }
        data:extend({entity})

        data:extend({{
            type = 'recipe',
            name = item.name,
            energy_required = 2,
            enabled = automation
            and false
            or true,
            categories = {
                'crafting'
            },
            ingredients = {
                {type = 'item', name = 'iron-plate', amount = 1}
            },
            results = {
                {type = 'item', name = item.name, amount = 1}
            },
            main_product = item.name,
            localised_name = {
                '',
                {'name.trash-entity'},
                {'entity-name.pipe'}
            }
        }})

        if automation then
            table.insert(
                automation.effects,
                {type = 'unlock-recipe', recipe = item.name}
            )
        end
    end
end

-- MIG A 1 BASE ENTITY,ITEM,RECIPE

if data.raw['boiler'] then
    local boiler = data.raw['boiler']['boiler']

    if boiler then
        local item = table.deepcopy(data.raw['item']['boiler'])
        item.name = 'electric-boiler'
        item.place_result = item.name
        item.subgroup = 'energy'
        item.order = 'b[steam-power]-a[electric-boiler]'
        item.localised_name = {
            '',
            {'name.electric-entity'},
            {'entity-name.boiler'}
        }
        data:extend({item})

        local entity = table.deepcopy(boiler)
        entity.name = item.name
        local energy_consumption = entity.energy_consumption

        entity.energy_consumption = tostring(tonumber(string.match(energy_consumption, '[%d%.]+')) * 4) .. string.match(energy_consumption, '%a+')

        entity.target_temperature = 165
        entity.emissions_per_minute = {
            pollution = 0
        }
        entity.minable.result = entity.name
        entity.energy_source = {
            type = 'electric',
            usage_priority = 'secondary-input',
            buffer_capacity = tostring(tonumber(string.match(entity.energy_consumption, '[%d%.]+')) * 8) .. 'kJ',
            light_flicker = {
                color = {r = 0.5, g = 1, b = 1, a = 0.5},
                minimum_light_size = 0.1,
                light_intensity_to_size_coefficient = 1
            }
        }
        entity.fire_flicker_enabled = false
        entity.fire_glow_flicker_enabled = false
        entity.localised_name = {
            '',
            {'name.electric-entity'},
            {'entity-name.boiler'}
        }
        data:extend({entity})

        data:extend({{
            type = 'recipe',
            name = item.name,
            energy_required = 2,
            enabled = true,
            categories = {
                'crafting'
            },
            ingredients = {
                {type = 'item', name = 'boiler', amount = 1},
                {type = 'item', name = 'electronic-circuit', amount = 1}
            },
            results = {
                {type = 'item', name = item.name, amount = 1}
            },
            main_product = item.name,
            localised_name = {
                '',
                {'name.electric-entity'},
                {'entity-name.boiler'}
            }
        }})

        boiler.fast_replaceable_group = 'boiler'
        data.raw['boiler']['electric-boiler'].fast_replaceable_group = boiler.fast_replaceable_group
    end
end

-- MIG A 1 SPACE_AGE ENTITY,ITEM,RECIPE,RESEARCH_EFFECT
if data.raw['reactor'] then
    local heating_tower = data.raw['reactor']['heating-tower']

    if heating_tower then
        local item = table.deepcopy(data.raw['item']['heating-tower'])
        item.name = 'electric-heating-tower'
        item.place_result = item.name
        item.subgroup = 'environmental-protection'
        item.order = 'c[heating-tower]-e'
        item.localised_name = {
            '',
            {'name.electric-entity'},
            {'entity-name.heating-tower'}
        }
        data:extend({item})

        local entity = table.deepcopy(heating_tower)
        entity.name = item.name
        local energy_consumption = entity.consumption

        entity.consumption = tostring(tonumber(string.match(energy_consumption, '[%d%.]+')) * 4) .. string.match(energy_consumption, '%a+')
        entity.heat_buffer.max_temperature = 500
        entity.scale_energy_usage = true
        entity.minable.result = entity.name
        entity.energy_source = {
            type = 'electric',
            usage_priority = 'secondary-input',
            buffer_capacity = tostring(tonumber(string.match(entity.consumption, '[%d%.]+')) * 8) .. 'kJ',
            light_flicker = {
                color = {r = 0.5, g = 1, b = 1, a = 0.5},
                minimum_light_size = 0.1,
                light_intensity_to_size_coefficient = 1
            }
        }
        entity.localised_name = {
            '',
            {'name.electric-entity'},
            {'entity-name.heating-tower'}
        }
        data:extend({entity})

        data:extend({{
            type = 'recipe',
            name = item.name,
            energy_required = 2,
            enabled = false,
            categories = {
                'crafting'
            },
            ingredients = {
                {type = 'item', name = 'heating-tower', amount = 1},
                {type = 'item', name = 'electronic-circuit', amount = 1}
            },
            results = {
                {type = 'item', name = item.name, amount = 1}
            },
            main_product = item.name,
            localised_name = {
                '',
                {'name.electric-entity'},
                {'entity-name.heating-tower'}
            }
        }})

        heating_tower.fast_replaceable_group = 'heating-tower'
        data.raw['reactor']['electric-heating-tower'].fast_replaceable_group = heating_tower.fast_replaceable_group
        table.insert(
            data.raw.technology['heating-tower'].effects,
            {type = 'unlock-recipe', recipe = item.name}
        )
    end
end

-- MIG A 1 BASE ENTITY,ITEM,RECIPE,RESEARCH_EFFECT
if data.raw['locomotive'] then
    local locomotive = data.raw['locomotive']['locomotive']

    if locomotive then
        local item = table.deepcopy(data.raw['item-with-entity-data']['locomotive'])
        item.name = 'electric-locomotive'
        item.place_result = item.name
        item.subgroup = 'train-transport'
        item.order = 'c[rolling-stock]-aa[locomotive]'
        item.localised_name = {
            '',
            {'name.electric-entity'},
            {'entity-name.locomotive'}
        }
        data:extend({item})

        local entity = table.deepcopy(locomotive)
        entity.name = item.name
        entity.minable.result = entity.name
        entity.energy_source = {
            type = 'electric',
            usage_priority = 'secondary-input',
            buffer_capacity = '2GJ',
            render_no_network_icon = false
        }
        entity.localised_name = {
            '',
            {'name.electric-entity'},
            {'entity-name.locomotive'}
        }

        data:extend({entity})
        data:extend({{
            type = 'recipe',
            name = item.name,
            energy_required = 2,
            enabled = false,
            categories = {
                'crafting'
            },
            ingredients = {
                {type = 'item', name = 'locomotive', amount = 1},
                {type = 'item', name = 'electronic-circuit', amount = 1}
            },
            results = {
                {type = 'item', name = item.name, amount = 1}
            },
            main_product = item.name,
            localised_name = {
                '',
                {'name.electric-entity'},
                {'entity-name.locomotive'}
            }
        }})

        table.insert(
            data.raw.technology['railway'].effects,
            {type = 'unlock-recipe', recipe = item.name}
        )
    end
end

-- MIG C 3 BASE ENTITY,ITEM,RECIPE
-- MIG C 1 SPACE_AGE ENTITY,ITEM,RECIPE
if data.raw['loader'] then
    local stack_inserter = data.raw['inserter']['stack-inserter']

    for _, ln in pairs(data.raw['loader']) do
        local l = ln.name
        ln.hidden = false
        ln.hidden_in_factoriopedia = false
        ln.filter_count = 2
        ln.per_lane_filters = true
        ln.adjustable_belt_stack_size = stack_inserter
        and true
        or false
        ln.max_belt_stack_size = stack_inserter
        and stack_inserter.max_belt_stack_size
        or 1

        for _, c in pairs({'item', 'recipe'}) do
            local prototype = data.raw[c][l]

            if prototype then
                prototype.hidden = false
                prototype.hidden_in_factoriopedia = false
            end
        end
    end
end

-- MIG A 3 BASE RESEARCH_EFFECT
-- MIG A 1 SPACE_AGE RESEARCH_EFFECT
for _, v in pairs({{'logistics', 'loader'}, {'logistics-2', 'fast-loader'}, {'logistics-3', 'express-loader'}, {'turbo-transport-belt', 'turbo-loader'}}) do
    local technology_name = v[1]
    local loader_name = v[2]

    if data.raw['loader'] and data.raw['loader'][loader_name] then
        local technology = data.raw.technology[technology_name]

        if technology then
            table.insert(
                technology.effects,
                {type = 'unlock-recipe', recipe = loader_name}
            )

        else
            data.raw.recipe[loader_name].enabled = true
        end
    end
end

-- MIG C 1 BASE ENTITY
-- MIG C 1 BASE ARMOR_EQUIPMENT
for _, w in pairs({'roboport', 'roboport-equipment'}) do
    if data.raw[w] then
        for _, v in pairs(data.raw[w]) do
            local energy_source = v.energy_source

            if energy_source then
                energy_source.input_flow_limit = nil
            end

            if w == 'roboport' then
                v.robot_slots_count = 10
                v.material_slots_count = 2
            end

            local charging_energy = v.charging_energy

            v.charging_energy = tostring(tonumber(string.match(charging_energy, '[%d%.]+')) * 2) .. string.match(charging_energy, '%a+')
            v.charging_station_count = math.max(
                8,
                v.charging_station_count
                or 4
            )
            v.charging_station_count_affected_by_quality = true
        end
    end
end

if data.raw['roboport-equipment'] then
    local equipment = data.raw['roboport-equipment']['personal-roboport-equipment']

    if equipment then
        local charging_energy = equipment.charging_energy

        equipment.charging_energy = tostring(
            tonumber(string.match(charging_energy, '[%d%.]+')) / 2
        ) ..
        string.match(charging_energy, '%a+')
    end
end

-- MIG C 1 SPAGE_AGE ENTITY
if data.raw['thruster'] then
    local entity = data.raw['thruster']['thruster']

    if entity then
        table.insert(
            entity.fuel_fluid_box.pipe_connections,
            {flow_direction = 'input-output', direction = defines.direction.west, position = {-1.5, 2}}
        )
        table.insert(
            entity.oxidizer_fluid_box.pipe_connections,
            {flow_direction = 'input-output', direction = defines.direction.east, position = {1.5, 2}}
        )
    end
end

-- MIG C 1 SPAGE_AGE ENTITY
if data.raw['fusion-generator'] then
    local entity = data.raw['fusion-generator']['fusion-generator']

    if entity then
        for _, fb in pairs({'input_fluid_box', 'output_fluid_box'}) do
            for _, v in pairs(entity[fb].pipe_connections) do
                v.flow_direction = 'input-output'
            end
        end
    end
end

-- MIG A 2 BASE ITEM,RECIPE
-- MIG C 1 BASE ENTITY
if data.raw.item['depleted-uranium-fuel-cell'] and data.raw.item['nuclear-fuel'] then
    local item = table.deepcopy(data.raw.item['depleted-uranium-fuel-cell'])
    item.name = 'empty-train-battery'
    item.icon = mod_graphic_location .. 'battery.png'
    item.order = 'qa'
    item.stack_size = 100
    item.localised_name = {'name.empty-train-battery'}
    item.localised_description = {'', ''}
    data:extend({item})

    data:extend({{
        type = 'recipe',
        name = 'empty-train-battery',
        energy_required = 20,
        enabled = true,
        categories = {
            'crafting'
        },
        icon = mod_graphic_location .. 'battery.png',
        icon_size = 64,
        subgroup = 'intermediate-product',
        order = 'zc',
        allow_productivity = false,
        ingredients = {
            {type = 'item', name = 'battery', amount = 100}
        },
        results = {
            {type = 'item', name = 'empty-train-battery', amount = 1}
        },
        main_product = 'empty-train-battery',
        localised_name = {'name.empty-train-battery'},
        localised_description = {'', ''}
    }})

    item = table.deepcopy(data.raw.item['nuclear-fuel'])
    item.name = 'charged-train-battery'
    item.burnt_result = 'empty-train-battery'
    item.fuel_value = '1GJ'
    item.icon = mod_graphic_location .. 'battery.png'
    item.stack_size = 10
    item.localised_name = {'name.charged-train-battery'}
    item.localised_description = {'', ''}
    data:extend({item})

    data:extend({{
        type = 'recipe',
        name = 'charged-train-battery',
        energy_required = 30,
        enabled = true,
        categories = {'crafting'},
        icon = mod_graphic_location .. 'battery.png',
        icon_size = 64,
        subgroup = 'intermediate-product',
        order = 'zd',
        allow_productivity = false,
        ingredients = {
            {type = 'item', name = 'empty-train-battery', amount = 1}
        },
        results = {
            {type = 'item', name = 'charged-train-battery',independent_probability = 0.995, amount = 1},
            {type = 'item', name = 'battery', independent_probability = 0.005, amount = 5}
        },
        main_product = 'charged-train-battery',
        localised_name = {'name.charged-train-battery'},
        localised_description = {'description.charged-train-battery'}
    }})

    if data.raw['locomotive'] then
        for _, v in pairs(data.raw['locomotive']) do
            local energy_source = v.energy_source

            if energy_source then
                energy_source.burnt_inventory_size = energy_source.burnt_inventory_size
                and math.max(
                    1,
                    energy_source.burnt_inventory_size
                )
                or 1
            end
        end
    end
end

-- MIG C 1 BASE ENTITY
if data.raw['proxy-container'] then
    local entity = data.raw['proxy-container']['proxy-container']

    if entity then
        entity.flags = {
            'not-blueprintable',
            'hide-alt-info',
            'not-deconstructable',
            'not-flammable',
            'not-on-map',
            'placeable-off-grid',
            'placeable-player',
            'no-automated-item-insertion',
            'no-automated-item-removal'
        }
        entity.draw_inventory_content = false
    end
end

-- MIG A 1 BASE ITEM,ENTITY,RECIPE,RESEARCH_EFFECT
if data.raw['container'] and data.raw['container']['steel-chest'] and data.raw['item']['steel-chest'] then
    local rocket_silo = data.raw.technology['rocket-silo']
    local item = table.deepcopy(data.raw['item']['steel-chest'])
    item.name = 'proxy-cargo-landing-chest'
    item.place_result = item.name
    item.order = 'c[cargo-landing-pad]-2'
    item.icons = {
        {
            icon = item.icon or '__base__/graphics/icons/cargo-landing-pad.png',
            tint = mod_tint[5],
            icon_size = item.icon_size
            or 64,
            icon_mipmaps = item.icon_mipmaps
            or 4
        }
    }
    item.icon = nil
    item.icon_size = nil
    item.icon_mipmaps = nil
    item.localised_name = {
        'phi-cl.combine',
        {'entity-name.cargo-landing-pad'},
        ' (II)'
    }
    item.localised_description = {'entity-description.cargo-landing-pad'}
    data:extend({item})

    local entity = table.deepcopy(data.raw['container']['steel-chest'])
    entity.name = item.name
    entity.minable.result = item.name
    entity.type = 'proxy-container'
    entity.picture.layers[1].tint = mod_tint[5]
    entity.flags = {
        'placeable-player',
        'player-creation',
        'no-automated-item-insertion',
        'hide-alt-info'
    }
    entity.localised_name = {
        'phi-cl.combine',
        {'entity-name.cargo-landing-pad'},
        ' (II)'
    }
    entity.localised_description = {'entity-description.cargo-landing-pad'}
    data:extend({entity})

    data:extend({{
        type = 'recipe',
        name = item.name,
        energy_required = 2,
        enabled = rocket_silo
            and false
            or true,
        categories = {
            'crafting'
        },
        ingredients = {
            {type = 'item', name = 'steel-chest', amount = 1}
        },
        results = {
            {type = 'item', name = item.name, amount = 1}
        },
        main_product = item.name
    }})

    if rocket_silo then
        table.insert(
            rocket_silo.effects,
            {type = 'unlock-recipe', recipe = 'proxy-cargo-landing-chest'}
        )
    end
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['agricultural-tower'] then
    local entity = data.raw['agricultural-tower']['agricultural-tower']

    if entity then
        entity.input_inventory_size = math.max(
            5,
            entity.input_inventory_size
            or 0
        )
        entity.output_inventory_size = math.max(
            5,
            entity.output_inventory_size
            or 0
        )
        entity.module_slots = math.max(
            2,
            entity.module_slots
            or 0
        )

        entity.allowed_effects = merge_allowed_list(entity.allowed_effects, {
            'speed',
            'productivity',
            'consumption',
            'pollution'
        })

        entity.allowed_module_categories = merge_allowed_list(entity.allowed_module_categories, {
            'speed',
            'productivity',
            'efficiency'
        })
    end
end

-- GM-VP C 1 BASE ENTITY
if data.raw['wall'] then
    for _, v in pairs(data.raw['wall']) do
        if v.pictures then
            v.pictures.water_connection_patch = nil
        end
    end
end

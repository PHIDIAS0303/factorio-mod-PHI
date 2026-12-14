local config = require('mbe-c')
local mod_tint = {
    [2] = {r=140, g=142, b=200},
    [3] = {r=242, g=161, b=26},
    [4] = {r=255, g=254, b=42},
    [5] = {r=54, g=228, b=255},
    [6] = {r=253, g=0, b=97},
    [7] = {r=0, g=209, b=102},
    [8] = {r=233, g=63, b=233}
}

if not settings.startup['PHI-MB'].value then return end

local phi_mb_energy = tonumber(settings.startup['PHI-MB-ENERGY'].value)

if phi_mb_energy <= 1 then return end

-- MBE C 1 BASE FLUID
if data.raw['fluid'] then
    local steam = data.raw['fluid']['steam']

    if steam then
        steam.max_temperature = math.max(
            phi_mb_energy > 1
            and 2000
            or 500,
            steam.max_temperature
        )
    end
end

-- MBE A 7 BASE RESEARCH
for i = 1, 7 do
    data:extend({{
        type = 'technology',
        name = 'compound-energy-' .. i,
        enabled = i <= phi_mb_energy,
        prerequisites = i > 1
        and {'compound-energy-' .. (i - 1)}
        or {'solar-energy', 'advanced-circuit', 'electric-energy-accumulators'},
        effects = {},
        upgrade = true,
        unit = {
            count = math.floor(125 * (i ^ 2)),
            ingredients = {
                {'automation-science-pack', 1},
                {'logistic-science-pack', 1}
            },
            time = 30
        },
        icons = {
            {
                icon = '__base__/graphics/technology/solar-energy.png',
                icon_size = 256,
                tint = mod_tint[i]
            },
            {
                icon = '__base__/graphics/icons/signal/signal_' .. i .. '.png',
                icon_size = 64,
                floating = true,
                scale = 0.5,
                shift = {48, 48}
            }
        },
        order = 'a-h-' .. i,
        localised_name = {
            'phi-cl.combine',
            {'technology-name.compound-energy'},
            tostring(i)
        },
        localised_description = {'technology-description.compound-energy'}
    }})
end

function main_entity(source, tier)
    local entity = table.deepcopy(data.raw[source.type][source.ref_name])
    local level = tier - source.min + 1
    local multiplier = 2 ^ level
    entity.name = source.name .. '-' .. tier
    entity.minable.result = entity.name
    entity.max_health = entity.max_health * (level + 1)
    entity.next_upgrade = tier < source.max
    and (source.name .. '-' .. (tier + 1))
    or nil

    if source.ref_name == 'solar-panel' then
        local production = entity.production

        if production then
            production = tostring(
                tonumber(
                    string.match(production, '[%d%.]+')
                ) *
                (settings.startup['PHI-MB-ENERGY-SOLAR-RATIO'].value ^ level)
            ) ..
            string.match(production, '%a+')
        end

    elseif source.ref_name == 'accumulator' then
        local energy_source = entity.energy_source

        if energy_source then
            for _, v in pairs({'buffer_capacity', 'input_flow_limit', 'output_flow_limit'}) do
                local value = energy_source[v]

                if value then
                    value = tostring(
                        tonumber(
                            string.match(value, '[%d%.]+')
                        ) *
                        (
                            (settings.startup['PHI-MB-ENERGY-SOLAR-RATIO'].value ^ level)
                            or multiplier
                        )
                    ) ..
                    (string.match(value, '%a+') or '')
                end
            end
        end

    elseif source.ref_name == 'boiler' then
        local energy_consumption = entity.energy_consumption

        if energy_consumption then
            energy_consumption = tostring(
                tonumber(
                    string.match(energy_consumption, '[%d%.]+')
                ) *
                2 * level
            ) ..
            string.match(energy_consumption, '%a+')
        end

        local target_temperature = entity.target_temperature

        if target_temperature then
            target_temperature = 15 + (target_temperature - 15) * 2 * level
        end

        local energy_source = entity.energy_source

        if energy_source then
            local min_working_temperature = energy_source.min_working_temperature

            if min_working_temperature then
                min_working_temperature = 15 + (min_working_temperature - 15) * 2 * level
            end

            local max_temperature = energy_source.max_temperature

            if max_temperature then
                max_temperature = max_temperature * 2 * level
            end

            local max_transfer = energy_source.max_transfer

            if max_transfer then
                max_transfer = tostring(
                    tonumber(
                        string.match(max_transfer, '[%d%.]+')
                    ) *
                    2 * level
                ) ..
                string.match(max_transfer, '%a+')
            end
        end

    elseif source.ref_name == 'generator' then
        local max_power_output = entity.max_power_output

        if max_power_output then
            max_power_output = tostring(
                tonumber(
                    string.match(max_power_output, '[%d%.]+')
                ) *
                2 * level
            ) ..
            string.match(max_power_output, '%a+')
        end

        local maximum_temperature = entity.maximum_temperature

        if maximum_temperature then
            maximum_temperature = 15 + (maximum_temperature - 15) * 2 * level
        end

    elseif source.ref_name == 'reactor' or source.ref_name == 'heat-pipe' then
        local consumption = entity.consumption

        if consumption then
            consumption = tostring(
                tonumber(
                    string.match(consumption, '[%d%.]+')
                ) *
                2 * level
            ) ..
            string.match(consumption, '%a+')
        end

        local heat_buffer = entity.heat_buffer

        if heat_buffer then
            local max_temperature = heat_buffer.max_temperature

            if max_temperature then
                max_temperature = max_temperature * 2 * level
            end

            local max_transfer = heat_buffer.max_transfer

            if max_transfer then
                max_transfer = tostring(
                    tonumber(
                        string.match(max_transfer, '[%d%.]+')
                    ) *
                    2 * level
                ) ..
                string.match(max_transfer, '%a+')
            end
        end

    elseif source.ref_name == 'fusion-reactor' or source.ref_name == 'fusion-generator' then
        local power_input = entity.power_input

        if power_input then
            power_input = tostring(
                tonumber(
                    string.match(power_input, '[%d%.]+')
                ) *
                2 * level
            ) ..
            string.match(power_input, '%a+')
        end

        local max_fluid_usage = entity['max_fluid_usage']

        if max_fluid_usage then
            max_fluid_usage = max_fluid_usage * 2 * level
        end
    end

    local energy_source = entity.energy_source

    if energy_source then
        local emissions = energy_source.emissions_per_minute

        if emissions then
            for k, _ in pairs(emissions) do
                emissions[k] = emissions[k] * multiplier
            end
        end
    end

    if mods['space-age'] and (not (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value == 'VP')) then
        local surface_conditions = entity.surface_conditions

        if not surface_conditions then
            surface_conditions = {}
        end

        table.insert(
            surface_conditions,
            {property = 'gravity', min = 0.01}
        )
    end

    local picture = entity.picture

    if picture then
        local layers = picture.layers

        if layers then
            for _, l in pairs(layers) do
                if not l.draw_as_shadow then
                    l.tint = mod_tint[tier]
                end
            end
        end
    end

    local pictures = entity['pictures']

    if pictures then
        for _, c in pairs({'north', 'east', 'south', 'west'}) do
            local pictures_d = pictures[c]

            if pictures_d then
                local structure = pictures_d.structure

                if structure then
                    local layers = structure.layers

                    if layers then
                        for _, l in pairs(layers) do
                            if not l.draw_as_shadow then
                                l.tint = mod_tint[tier]
                            end
                        end
                    end
                end

                local animation = pictures_d.animation

                if animation then
                    local layers = animation.layers

                    if layers then
                        for _, l in pairs(layers) do
                            if not l.draw_as_shadow then
                                l.tint = mod_tint[tier]
                            end
                        end
                    end
                end
            end
        end
    end

    local graphics_set = entity['graphics_set']

    if graphics_set then
        local structure = graphics_set['structure']

        if structure then
            local layers = structure.layers

            if layers then
                for _, l in pairs(layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end
        end

        for _, c in pairs({'north_graphics_set', 'east_graphics_set', 'south_graphics_set', 'west_graphics_set'}) do
            local graphics_set_d = graphics_set[c]

            if graphics_set_d then
                local animation = graphics_set_d.animation

                if animation then
                    local layers = animation.layers

                    if layers then
                        for _, l in pairs(layers) do
                            if not l.draw_as_shadow then
                                l.tint = mod_tint[tier]
                            end
                        end
                    end
                end
            end
        end
    end

    local connection_sprites = entity['connection_sprites']

    if connection_sprites then
        for _, c in pairs({'single', 'straight_vertical', 'straight_horizontal', 'corner_right_up', 'corner_left_up', 'corner_right_down', 'corner_left_down', 't_up', 't_down', 't_right', 't_left', 'cross', 'ending_up', 'ending_down', 'ending_right', 'ending_left'}) do
            local sprites = connection_sprites[c]

            if sprites then
                for _, l in pairs(sprites) do
                    l.tint = mod_tint[tier]
                end
            end
        end
    end

    local chargable_graphics = entity['chargable_graphics']

    if chargable_graphics then
        local c_picture = chargable_graphics['picture']

        if c_picture then
            local layers = c_picture.layers

            if layers then
                for _, l in pairs(layers) do
                    if not l.draw_as_glow then
                        l.tint = mod_tint[tier]
                    end
                end
            end
        end

        for _, c in pairs({'charge_animation', 'discharge_animation'}) do
            local animation = chargable_graphics[c]

            if animation then
                local layers = animation.layers

                if layers then
                    for _, l in pairs(layers) do
                        local ll = l.layers

                        if ll then
                            for _, l_3 in pairs(ll) do
                                if not l_3.draw_as_glow then
                                    l_3.tint = mod_tint[tier]
                                end
                            end
                        end

                        if not l.draw_as_glow then
                            l.tint = mod_tint[tier]
                        end
                    end
                end
            end
        end
    end

    if entity.icons and entity.icons[1] then
        entity.icons[1].tint = mod_tint[tier]

    elseif entity.icon then
        entity.icons = {
            {
                icon = entity.icon,
                icon_size = entity.icon_size
                and entity.icon_size
                or nil,
                tint = mod_tint[tier]
            }
        }
        entity.icon = nil
    end

    table.insert(
        entity.icons,
        {
            icon = '__base__/graphics/icons/signal/signal_' .. tier .. '.png',
            icon_size = 64,
            floating = true,
            scale = 0.25,
            shift = {-12, 12}
        }
    )
    entity.localised_name = tier > 1
    and {
        'phi-cl.combine',
        {
            '?',
            {'entity-name.' .. source.ref_name},
            {'name.' .. source.ref_name}
        },
        tostring(tier)
    }
    or {
        '?',
        {'entity-name.' .. source.ref_name},
        {'name.' .. source.ref_name}
    }
    entity.localised_description = {
        '?',
        {'entity-description.' .. source.ref_name},
        {'description.' .. source.ref_name}
    }

    data:extend({entity})
end

function main_item(source, tier)
    local item = table.deepcopy(data.raw.item[source.ref_name])
    item.name = source.name .. (
        tier > 1
        and ('-' .. tier)
        or ''
    )
    item['place_result'] = item.name

    local icons = item.icons

    if icons and icons[1] then
        icons[1].tint = mod_tint[tier]

    elseif item.icon then
        item.icons = {
            {
                icon = item.icon,
                icon_size = item.icon_size,
                tint = mod_tint[tier]
            }
        }
        item.icon = nil
    end

    table.insert(
        item.icons,
        {
            icon = '__base__/graphics/icons/signal/signal_' .. tier .. '.png',
            icon_size = 64,
            floating = true,
            scale = 0.25,
            shift = {-12, 12}
        }
    )
    item.order = item.order .. tier
    item.localised_name = tier > 1
    and {
        'phi-cl.combine',
        {
            '?',
            {'entity-name.' .. source.ref_name},
            {'equipment-name.' .. source.ref_name},
            {'item-name.' .. source.ref_name},
            {'name.' .. source.ref_name}
        },
        tostring(tier)
    }
    or {
        '?',
        {'entity-name.' .. source.ref_name},
        {'equipment-name.' .. source.ref_name},
        {'item-name.' .. source.ref_name},
        {'name.' .. source.ref_name}
    }
    item.localised_description = {
        '?',
        {'entity-description.' .. source.ref_name},
        {'equipment-description.' .. source.ref_name},
        {'item-description.' .. source.ref_name},
        {'description.' .. source.ref_name}
    }

    data:extend({item})
end

function main_recipe(source, tier)
    local recipe = table.deepcopy(data.raw.recipe[source.ref_name])
    recipe.name = source.name .. '-' .. tier
    recipe.icons = table.deepcopy(data.raw.item[source.ref_name].icons)
    recipe.energy_required = 2
    recipe.enabled = data.raw.technology[source.tech]
    and false
    or true
    recipe.categories = {
        'crafting'
    }
    recipe.ingredients = {
        {
            type = 'item',
            name = tier > source.min
            and (source.name .. '-' .. (tier - 1))
            or source.ref_name,
            amount = source.tech == (
                'compound-energy'
                and (source.type == 'solar-panel' or source.type == 'accumulator')
            )
            and (
                tonumber(settings.startup['PHI-MB-ENERGY-SOLAR-RATIO'].value)
                or 4
            )
            or 2
        }
    }

    recipe.results = {
        {type = 'item', name = recipe.name, amount = 1}
    }
    recipe.main_product = recipe.name
    local entity = data.raw[source.type][recipe.name]

    recipe.localised_name = {
        '?',
        entity.localised_name,
        ''
    }
    recipe.localised_description = {
        '?',
        entity.localised_description,
        ''
    }

    data:extend({recipe})
end

function main_replace_group(source)
    local entity = data.raw[source.type]
    local base = entity[source.ref_name]

    if not base.fast_replaceable_group then
        base.fast_replaceable_group = source.ref_name
    end

    if source.max > 2 then
        entity[source.name .. '-' .. 2].fast_replaceable_group = base.fast_replaceable_group
    end

    if source.max <= source.min then return end

    for j=source.min + 1, source.max do
        entity[source.name .. '-' .. j].fast_replaceable_group = entity[source.name .. '-' .. (j - 1)].fast_replaceable_group
    end
end

-- MBE A 26 BASE ENTITY,RECIPE,RESEARCH_EFFECT
-- MBE A 6 SPACE_AGE ENTITY,RECIPE,RESEARCH_EFFECT
for _, v in pairs(config) do
    v.mod = v.mod
    or 'base'
    v.min = v.min
    or 2
    v.max = v.max
    or math.min(
        3,
        tonumber(settings.startup['PHI-MB-ENERGY'].value)
        or 1
    )
    v.ref_name = v.ref_name
    or v.name
    v.type = v.type
    or v.name

    local entity = data.raw[v.type] and data.raw[v.type][v.ref_name]

    if v.mod and mods[v.mod] and v.max >= v.min and entity and not entity.hidden then
        v.category = v.category
        or 'item'
        v.tech = v.tech
        or 'compound-energy'

        for j=v.min, v.max, 1 do
            main_entity(v, j)
            main_item(v, j)
            main_recipe(v, j)

            table.insert(
                data.raw.technology['compound-energy-' .. (j - 1)].effects,
                {type='unlock-recipe', recipe=v.name .. '-' .. j}
            )
        end

        main_replace_group(v)
    end
end

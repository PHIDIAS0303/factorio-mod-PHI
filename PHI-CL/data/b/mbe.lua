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
if data.raw['fluid']
and data.raw['fluid']['steam'] then
    data.raw['fluid']['steam'].max_temperature = math.max(
        2000,
        data.raw['fluid']['steam'].max_temperature
    )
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

local function main_entity(source, tier)
    local entity = table.deepcopy(data.raw[source.type][source.ref_name])
    local level = tier - source.min + 1
    local multiplier = 2 ^ level

    entity.name = source.name .. '-' .. tier
    entity.minable.result = entity.name
    entity.max_health = entity.max_health * (level + 1)
    entity.next_upgrade = tier < source.max
    and (source.name .. '-' .. (tier + 1))
    or nil

    local production = entity.production

    if production then
        entity.production = tostring(
            tonumber(
                string.match(production, '[%d%.]+')
            ) *
            (settings.startup['PHI-MB-ENERGY-SOLAR-RATIO'].value ^ level)
        ) ..
        string.match(production, '%a+')
    end

    local energy_source = entity.energy_source

    if energy_source then
        for _, v in pairs({'buffer_capacity', 'input_flow_limit', 'output_flow_limit'}) do
            local value = energy_source[v]

            if value then
                energy_source[v] = tostring(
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

        if energy_source.min_working_temperature then
            entity.energy_source.min_working_temperature = 15 + (energy_source.min_working_temperature - 15) * 2 * level
        end

        if energy_source.max_temperature then
            entity.energy_source.max_temperature = energy_source.max_temperature * 2 * level
        end

        local max_transfer = energy_source.max_transfer

        if max_transfer then
            entity.energy_source.max_transfer = tostring(
                tonumber(
                    string.match(max_transfer, '[%d%.]+')
                ) *
                2 * level
            ) ..
            string.match(max_transfer, '%a+')
        end

        local emissions = energy_source.emissions_per_minute

        if emissions then
            for k, _ in pairs(emissions) do
                entity.energy_source.emissions_per_minute[k] = emissions[k] * multiplier
            end
        end
    end

    local heat_buffer = entity.heat_buffer

    if heat_buffer then
        local max_temperature = heat_buffer.max_temperature

        if max_temperature then
            heat_buffer.max_temperature = max_temperature * 2 * level
        end

        local max_transfer = heat_buffer.max_transfer

        if max_transfer then
            heat_buffer.max_transfer = tostring(
                tonumber(
                    string.match(max_transfer, '[%d%.]+')
                ) *
                2 * level
            ) ..
            string.match(max_transfer, '%a+')
        end
    end

    for _, v in pairs({'energy_consumption', 'consumption', 'max_power_output', 'power_input'}) do
        local value = entity[v]

        if value then
            entity[v] = tostring(
                tonumber(
                    string.match(value, '[%d%.]+')
                ) *
                2 * level
            ) ..
            string.match(value, '%a+')
        end
    end

    for _, v in pairs({'target_temperature', 'maximum_temperature'}) do
        local value = entity[v]

        if value then
            entity[v] = 15 + (value - 15) * 2 * level
        end
    end

    local max_fluid_usage = entity.max_fluid_usage

    if max_fluid_usage then
        entity.max_fluid_usage = max_fluid_usage * 2 * level
    end

    if entity.picture 
    and entity.picture.layers then
        for _, l in pairs(entity.picture.layers) do
            if not l.draw_as_shadow then
                l.tint = mod_tint[tier]
            end
        end
    end

    if entity['pictures'] then
        for _, c in pairs({'north', 'east', 'south', 'west'}) do
            if entity['pictures'][c] then
                if entity['pictures'][c].structure
                and entity['pictures'][c].structure.layers then
                    for _, l in pairs(entity['pictures'][c].structure.layers) do
                        if not l.draw_as_shadow then
                            l.tint = mod_tint[tier]
                        end
                    end
                end

                if entity['pictures'][c].animation
                and entity['pictures'][c].animation.layers then
                    for _, l in pairs(entity['pictures'][c].animation.layers) do
                        if not l.draw_as_shadow then
                            l.tint = mod_tint[tier]
                        end
                    end
                end
            end
        end
    end

    if entity['graphics_set'] then
        if entity['graphics_set']['structure'] and entity['graphics_set']['structure'].layers then
            for _, l in pairs(entity['graphics_set']['structure'].layers) do
                if not l.draw_as_shadow then
                    l.tint = mod_tint[tier]
                end
            end
        end

        for _, c in pairs({'north_graphics_set', 'east_graphics_set', 'south_graphics_set', 'west_graphics_set'}) do
            if entity['graphics_set'][c]
            and entity['graphics_set'][c].animation
            and entity['graphics_set'][c].animation.layers then
                for _, l in pairs(entity['graphics_set'][c].animation.layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end
        end
    end

    if entity['connection_sprites'] then
        for _, c in pairs({'single', 'straight_vertical', 'straight_horizontal', 'corner_right_up', 'corner_left_up', 'corner_right_down', 'corner_left_down', 't_up', 't_down', 't_right', 't_left', 'cross', 'ending_up', 'ending_down', 'ending_right', 'ending_left'}) do
            if entity['connection_sprites'][c] then
                for _, l in pairs(entity['connection_sprites'][c]) do
                    l.tint = mod_tint[tier]
                end
            end
        end
    end

    if entity['chargable_graphics'] then
        if entity['chargable_graphics']['picture'] 
        and entity['chargable_graphics']['picture'].layers then
            if entity['chargable_graphics']['picture'].layers then
                for _, l in pairs(entity['chargable_graphics']['picture'].layers) do
                    if not l.draw_as_glow then
                        l.tint = mod_tint[tier]
                    end
                end
            end
        end

        for _, c in pairs({'charge_animation', 'discharge_animation'}) do
            if entity['chargable_graphics'][c]
            and entity['chargable_graphics'][c].layers then
                for _, l in pairs(entity['chargable_graphics'][c].layers) do
                    if l.layers then
                        for _, ll in pairs(l.layers) do
                            if not ll.draw_as_glow then
                                ll.tint = mod_tint[tier]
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

local function main_item(source, tier)
    local item = table.deepcopy(data.raw.item[source.ref_name])
    item.name = source.name .. (
        tier > 1
        and ('-' .. tier)
        or ''
    )
    item['place_result'] = item.name

    if item.icons and item.icons[1] then
        item.icons[1].tint = mod_tint[tier]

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

local function main_recipe(source, tier)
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
            amount = (
                source.tech == 'compound-energy'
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

local function main_replace_group(source)
    if not data.raw[source.type][source.ref_name].fast_replaceable_group then
        data.raw[source.type][source.ref_name].fast_replaceable_group = source.ref_name
    end

    if source.max > 1 then
        data.raw[source.type][source.name .. '-' .. 2].fast_replaceable_group = data.raw[source.type][source.ref_name].fast_replaceable_group
    end

    if source.max <= source.min then return end

    for j=source.min + 1, source.max do
        data.raw[source.type][source.name .. '-' .. j].fast_replaceable_group = data.raw[source.type][source.name .. '-' .. (j - 1)].fast_replaceable_group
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

    if v.mod
    and mods[v.mod]
    and v.max >= v.min
    and entity
    and not entity.hidden then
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

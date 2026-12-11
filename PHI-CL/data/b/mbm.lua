local config = require('mbm-c')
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
if settings.startup['PHI-MB-MACHINE'].value <= 1 then return end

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

    for _, v in pairs({'energy_usage', 'heating_energy', 'energy_per_shot'}) do
        local value = entity[v]

        if value then
            entity[v] = (
                tonumber(string.match(value, '[%d%.]+')) *
                multiplier
            ) ..
            (string.match(value, '%a+') or '')
        end
    end

    if entity.energy_source then
        local energy_source = entity.energy_source

        for _, v in pairs({'buffer_capacity', 'input_flow_limit', 'output_flow_limit'}) do
            local value = energy_source[v]

            if value then
                energy_source[v] = tonumber(
                    string.match(value, '[%d%.]+')) *
                    multiplier ..
                string.match(value, '%a+')
            end
        end

        local emissions = energy_source.emissions_per_minute

        if emissions then
            for k, _ in pairs(emissions) do
                emissions[k] = emissions[k] * multiplier
            end
        end
    end

    if entity.attack_parameters then
        local attack_parameters = entity.attack_parameters

        if attack_parameters.damage_modifier then
            attack_parameters.damage_modifier = multiplier
        end

        if attack_parameters.range then
            attack_parameters.range = attack_parameters.range + (2 * level)
        end

        if attack_parameters.cooldown then
            attack_parameters.cooldown = attack_parameters.cooldown *
            ((25 - level) / 25)
        end
    end

    if entity.call_for_help_radius then
        entity.call_for_help_radius = entity.call_for_help_radius + (2 * level)
    end

    if source.type == 'assembling-machine' then
        if entity['crafting_speed'] then
            entity['crafting_speed'] = tonumber(
                string.match(entity['crafting_speed'], '[%d%.]+')
            ) *
            (2 ^ (tier - source.min + 1))
        end

        if source.name == 'assembling-machine' or source.name == 'biochamber' or source.name == 'foundry' or source.name == 'cryogenic-plant' then
            if entity['graphics_set'] and entity['graphics_set']['animation'] and entity['graphics_set']['animation'].layers then
                for _, l in pairs(entity['graphics_set']['animation'].layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end

        elseif source.name == 'oil-refinery' or source.name == 'chemical-plant' or source.name == 'crusher' then
            if entity['graphics_set'] and entity['graphics_set']['animation'] then
                for _, d in pairs({'north', 'east', 'south', 'west'}) do
                    if entity['graphics_set']['animation'][d] and entity['graphics_set']['animation'][d].layers then
                        for _, l in pairs(entity['graphics_set']['animation'][d].layers) do
                            if not l.draw_as_shadow then
                                l.tint = mod_tint[tier]
                            end
                        end
                    end
                end
            end

        elseif source.name == 'centrifuge' or source.name == 'electromagnetic-plant' then
            if entity['graphics_set'] and entity['graphics_set']['idle_animation'] and entity['graphics_set']['idle_animation'].layers then
                for _, l in pairs(entity['graphics_set']['idle_animation'].layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end

            if source.name == 'electromagnetic-plant' then
                if entity['graphics_set'] and entity['graphics_set']['working_visualisations'] then
                    for _, d in pairs(entity['graphics_set']['working_visualisations']) do
                        if d.animation and d.animation.layers then
                            for _, l in pairs(d.animation.layers) do
                                if not l.draw_as_shadow then
                                    l.tint = mod_tint[tier]
                                end
                            end
                        end
                    end
                end
            end
        end

    elseif source.type == 'furnace' then
        if entity['crafting_speed'] then
            entity['crafting_speed'] = tonumber(
                string.match(entity['crafting_speed'], '[%d%.]+')
            ) *
            (2 ^ (tier - source.min + 1))
        end

        if source.name == 'electric-furnace' then
            if entity['graphics_set'] and entity['graphics_set']['animation'] and entity['graphics_set']['animation'].layers then
                for _, l in pairs(entity['graphics_set']['animation'].layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end

        elseif source.name == 'recycler' then
            if entity['graphics_set'] and entity['graphics_set']['animation'] then
                for _, d in pairs({'north', 'east', 'south', 'west'}) do
                    if entity['graphics_set']['animation'][d] and entity['graphics_set']['animation'][d].layers then
                        for _, l in pairs(entity['graphics_set']['animation'][d].layers) do
                            if not l.draw_as_shadow then
                                l.tint = mod_tint[tier]
                            end
                        end
                    end
                end
            end
        end

    elseif source.type == 'lab' then
        if entity['researching_speed'] then
            entity['researching_speed'] = tonumber(
                string.match(entity['researching_speed'], '[%d%.]+')
            ) *
            (2 ^ (tier - source.min + 1))
        end

        for _, c in pairs({'on_animation', 'off_animation'}) do
            if entity[c] and entity[c].layers then
                for _, l in pairs(entity[c].layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end
        end

    elseif source.type == 'mining-drill' then
        if entity['mining_speed'] then
            entity['mining_speed'] = tonumber(
                string.match(entity['mining_speed'], '[%d%.]+')
            ) *
            (2 ^ (tier - source.min + 1))
        end

        if source.name == 'mining-drill' or source.name == 'big-mining-drill' then
            for _, e in pairs({'graphics_set', 'wet_mining_graphics_set'}) do
                if entity[e] and entity[e]['animation'] then
                    for _, d in pairs(entity[e]['animation']) do
                        if d.layers then
                            for _, l in pairs(d.layers) do
                                if not l.draw_as_shadow then
                                    l.apply_runtime_tint = true
                                    l.tint = mod_tint[tier]
                                end
                            end
                        end
                    end
                end
            end

        elseif source.name == 'pumpjack' then
            if entity['graphics_set'] and entity['graphics_set']['animation'] then
                for _, d in pairs({'north', 'east', 'south', 'west'}) do
                    if entity['graphics_set']['animation'][d] and entity['graphics_set']['animation'][d].layers then
                        for _, l in pairs(entity['graphics_set']['animation'][d].layers) do
                            if not l.draw_as_shadow then
                                l.apply_runtime_tint = true
                                l.tint = mod_tint[tier]
                            end
                        end
                    end
                end
            end

            if entity['base_picture'] and entity['base_picture']['sheets'] then
                for _, l in pairs(entity['base_picture']['sheets']) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end
        end

    elseif source.type == 'radar' then
        if entity.max_distance_of_sector_revealed then
            entity.max_distance_of_sector_revealed = entity.max_distance_of_sector_revealed +
            (2 * (tier - source.min + 1))
        end

        if entity.max_distance_of_nearby_sector_revealed then
            entity.max_distance_of_nearby_sector_revealed = entity.max_distance_of_nearby_sector_revealed +
            (2 * (tier - source.min + 1))
        end

        if entity['pictures'] and entity['pictures'].layers then
            for _, l in pairs(entity['pictures'].layers) do
                if not l.draw_as_shadow then
                    l.tint = mod_tint[tier]
                end
            end
        end

        if entity['integration_patch'] then
            entity['integration_patch'].tint = mod_tint[tier]
        end

    elseif source.type == 'thruster' then
        for _, v in pairs({'min_performance', 'max_performance'}) do
            if entity[v] and entity[v].fluid_usage then
                entity[v].fluid_usage = entity[v].fluid_usage *
                    (2 ^ (tier - source.min + 1))
            end
        end

        if entity['graphics_set'] then
            if entity['graphics_set']['animation'] then
                entity['graphics_set']['animation'].tint = mod_tint[tier]
            end

            if entity['graphics_set']['integration_patch'] then
                entity['graphics_set']['integration_patch'].tint = mod_tint[tier]
            end
        end

    elseif source.type == 'agricultural-tower' then
        if entity['crane_energy_usage'] then
            entity['crane_energy_usage'] = (
                tonumber(string.match(entity['crane_energy_usage'], '[%d%.]+')) *
                (2 ^ (tier - source.min + 1))
            ) ..
            (string.match(entity['crane_energy_usage'], '%a+') or '')
        end

        if entity['radius'] then
            entity['radius'] = entity['radius'] +
            (1 * (tier - source.min + 1))
        end

        if entity['graphics_set'] and entity['graphics_set']['animation'] and entity['graphics_set']['animation'].layers then
            for _, l in pairs(entity['graphics_set']['animation'].layers) do
                if not l.draw_as_shadow then
                    l.tint = mod_tint[tier]
                end
            end
        end

    elseif source.type == 'electric-turret' then
        if (source.name == 'laser-turret') then
            if entity['graphics_set'] and entity['graphics_set']['base_visualisation'] and entity['graphics_set']['base_visualisation']['animation'] and entity['graphics_set']['base_visualisation']['animation'].layers then
                for _, l in pairs(entity['graphics_set']['base_visualisation']['animation'].layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end

        elseif (source.name == 'tesla-turret') then
            if entity['graphics_set'] and entity['graphics_set']['base_visualisation'] then
                for _, v in pairs(entity['graphics_set']['base_visualisation']) do
                    if v.animation and v.animation.layers then
                        for _, l in pairs(v.animation.layers) do
                            if not l.draw_as_shadow then
                                l.tint = mod_tint[tier]
                            end
                        end
                    end
                end
            end
        end

        entity.glow_light_intensity = 1

        if entity.attack_parameters then
            entity.attack_parameters.damage_modifier = (entity.attack_parameters.damage_modifier and (entity.attack_parameters.damage_modifier * 2)) or (2 ^ (tier - source.min + 1))

            if entity.attack_parameters.ammo_type then
                if entity.attack_parameters.ammo_type.action and entity.attack_parameters.ammo_type.action.action_delivery and entity.attack_parameters.ammo_type.action.action_delivery.max_length then
                    entity.attack_parameters.ammo_type.action.action_delivery.max_length = entity.attack_parameters.ammo_type.action.action_delivery.max_length + (2 * (tier - source.min + 1))
                end

                if entity.attack_parameters.ammo_type.energy_consumption then
                    entity.attack_parameters.ammo_type.energy_consumption = tonumber(
                        string.match(entity.attack_parameters.ammo_type.energy_consumption, '[%d%.]+')) *
                        (2 ^ (tier - source.min + 1)
                    ) ..
                    string.match(entity.attack_parameters.ammo_type.energy_consumption, '%a+')
                end
            end
        end

    elseif source.type == 'ammo-turret' then
        if entity.attack_parameters then
            entity.attack_parameters.damage_modifier = entity.attack_parameters.damage_modifier
            and (entity.attack_parameters.damage_modifier * 2)
            or (2 ^ (tier - source.min + 1))
        end

        if (source.name == 'gun-turret' or source.name == 'rocket-turret') then
            if entity['graphics_set'] and entity['graphics_set']['base_visualisation'] and entity['graphics_set']['base_visualisation']['animation'] and entity['graphics_set']['base_visualisation']['animation'].layers then
                for _, l in pairs(entity['graphics_set']['base_visualisation']['animation'].layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end

        elseif (source.name == 'railgun-turret') then
            if entity['graphics_set'] and entity['graphics_set']['base_visualisation'] and entity['graphics_set']['base_visualisation']['animation'] then
                for _, d in pairs({'north', 'north_east', 'east', 'south_east', 'south', 'south_west', 'west', 'north_west'}) do
                    if entity['graphics_set']['base_visualisation']['animation'][d] then
                        for _, l in pairs(entity['graphics_set']['base_visualisation']['animation'][d].layers) do
                            if not l.draw_as_shadow then
                                l.tint = mod_tint[tier]
                            end
                        end
                    end
                end
            end
        end

    elseif source.type == 'fluid-turret' then
        if entity.attack_parameters then
            entity.attack_parameters.damage_modifier = entity.attack_parameters.damage_modifier
            and (entity.attack_parameters.damage_modifier * 2)
            or (2 ^ (tier - source.min + 1))
        end

        entity.prepare_range = entity.prepare_range + (2 * (tier - source.min + 1))

        if entity['graphics_set'] and entity['graphics_set']['base_visualisation'] and entity['graphics_set']['base_visualisation']['animation'] then
            for _, d in pairs({'north', 'north_east', 'east', 'south_east', 'south', 'south_west', 'west', 'north_west'}) do
                if entity['graphics_set']['base_visualisation']['animation'][d] then
                    for _, l in pairs(entity['graphics_set']['base_visualisation']['animation'][d].layers) do
                        if not l.draw_as_shadow then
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
            amount = 2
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

function main_technology(source, tier)
    local technology = data.raw.technology[source.tech]

    if not technology then return end

    if not technology.effects then
        technology.effects = {}
    end

    table.insert(
        technology.effects,
        {type = 'unlock-recipe', recipe = source.name .. '-' .. tier}
    )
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

-- MBE A 24 BASE ENTITY,RECIPE,RESEARCH_EFFECT
-- MBE A 24 SPACE_AGE ENTITY,RECIPE,RESEARCH_EFFECT
-- MBE A 2 RECYCLER ENTITY,RECIPE,RESEARCH_EFFECT
for _, v in pairs(config) do
    v.mod = v.mod
    or 'base'
    v.min = v.min
    or 2
    v.max = v.max
    or settings.startup['PHI-MB-MACHINE'].value
    v.ref_name = v.ref_name
    or v.name

    local entity = data.raw[v.type] and data.raw[v.type][v.ref_name]

    if v.mod and mods[v.mod] and v.max >= v.min and entity and not entity.hidden then
        v.category = v.category
        or 'item'

        for j=v.min, v.max, 1 do
            main_entity(v, j)
            main_item(v, j)
            main_recipe(v, j)
            main_technology(v, j)
        end

        main_replace_group(v)
    end
end

if settings.startup['PHI-MB-MACHINE'].value == 0 then return end

if data.raw['assembling-machine'] and data.raw['assembling-machine']['assembling-machine-1'] then
    local machine_count = settings.startup['PHI-MB-MACHINE'].value

    for i = 4, machine_count + 2 do
        local name = 'assembling-machine-' .. i
        local prototype = data.raw['assembling-machine'][name]

        if prototype then
            prototype.localised_name = {
                'phi-cl.combine',
                {'entity-name.assembling-machine-1'},
                tostring(i)
            }
            data.raw['item'][name].localised_name = {
                'phi-cl.combine',
                {'entity-name.assembling-machine-1'},
                tostring(i)
            }
            data.raw['recipe'][name].localised_name = {
                'phi-cl.combine',
                {'entity-name.assembling-machine-1'},
                tostring(i)
            }
        end
    end
end

if data.raw['ammo-turret'] and data.raw['ammo-turret']['gun-turret'] then
    local machine_count = settings.startup['PHI-MB-MACHINE'].value

    for i = 1, 7 do
        local technology = data.raw.technology['physical-projectile-damage-' .. i]

        if technology and technology.effects then
            for _, j in pairs(technology.effects) do
                if j.type and j.turret_id and j.type == 'turret-attack' and j.turret_id == 'gun-turret' then
                    for k = 2, machine_count do
                        if data.raw['ammo-turret']['gun-turret-' .. k] then
                            table.insert(
                                technology.effects,
                                {type = 'turret-attack', turret_id = 'gun-turret-' .. k, modifier = j.modifier}
                            )
                        end
                    end
                end
            end
        end
    end
end

if data.raw['fluid-turret'] and data.raw['fluid-turret']['flamethrower-turret'] then
    local machine_count = settings.startup['PHI-MB-MACHINE'].value

    for i = 1, 7 do
        local technology = data.raw.technology['refined-flammables-' .. i]

        if technology and technology.effects then
            for _, j in pairs(technology.effects) do
                if j.type and j.turret_id and j.type == 'turret-attack' and j.turret_id == 'flamethrower-turret' then
                    for k = 2, machine_count do
                        if data.raw['fluid-turret']['flamethrower-turret-' .. k] then
                            table.insert(
                                technology.effects,
                                {type = 'turret-attack', turret_id = 'flamethrower-turret-' .. k, modifier = j.modifier}
                            )
                        end
                    end
                end
            end
        end
    end
end

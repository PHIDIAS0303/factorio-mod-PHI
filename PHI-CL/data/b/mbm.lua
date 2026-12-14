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

    for _, v in pairs({'energy_usage', 'heating_energy', 'energy_per_shot', 'crane_energy_usage'}) do
        local value = entity[v]

        if value then
            entity[v] = tostring(
                tonumber(
                    string.match(
                        value,
                        '[%d%.]+'
                    )
                ) *
                multiplier
            ) ..
            (string.match(value, '%a+') or '')
        end
    end

    for _, v in pairs({'crafting_speed', 'researching_speed', 'mining_speed'}) do
        local value = entity[v]

        if value then
            entity[v] = tonumber(
                string.match(value, '[%d%.]+')
            ) *
            multiplier
        end
    end

    if entity.energy_source then
        local energy_source = entity.energy_source

        for _, v in pairs({'buffer_capacity', 'input_flow_limit', 'output_flow_limit'}) do
            local value = energy_source[v]

            if value then
                energy_source[v] = tostring(
                    tonumber(
                        string.match(
                            value,
                            '[%d%.]+'
                        )
                    ) *
                    multiplier
                ) ..
                string.match(value, '%a+')
            end
        end

        local emissions = energy_source.emissions_per_minute

        if emissions then
            for k, _ in pairs(emissions) do
                energy_source.emissions_per_minute[k] = emissions[k] * multiplier
            end
        end
    end

    if entity.attack_parameters then
        local attack_parameters = entity.attack_parameters

        if attack_parameters.damage_modifier then
            entity.attack_parameters.damage_modifier = multiplier
        end

        if attack_parameters.range then
            entity.attack_parameters.range = attack_parameters.range + (2 * level)
        end

        if attack_parameters.cooldown then
            entity.attack_parameters.cooldown = attack_parameters.cooldown * ((25 - level) / 25)
        end
    end

    for _, v in pairs({'call_for_help_radius', 'max_distance_of_sector_revealed', 'max_distance_of_nearby_sector_revealed', 'prepare_range'}) do
        local value = entity[v]

        if value then
            entity[v] = value + (2 * level)
        end
    end

    for _, v in pairs({'min_performance', 'max_performance'}) do
        local value = entity[v]

        if value and value.fluid_usage then
            entity[v].fluid_usage = value.fluid_usage * multiplier
        end
    end

    local radius = entity.radius

    if radius then
        entity.radius = radius + level
    end

    local attack_parameters = entity.attack_parameters

    if attack_parameters then
        local damage_modifier = attack_parameters.damage_modifier

        entity.attack_parameters.damage_modifier = damage_modifier
        and (damage_modifier * 2)
        or multiplier

        if source.type == 'electric-turret' then
            local ammo_type = attack_parameters.ammo_type

            if ammo_type then
                if ammo_type.action and ammo_type.action.action_delivery then
                    local max_length = ammo_type.action.action_delivery.max_length

                    if max_length then
                        entity.attack_parameters.ammo_type.action.action_delivery.max_length = max_length + (2 * level)
                    end
                end

                local energy_consumption = ammo_type.energy_consumption

                if energy_consumption then
                    entity.attack_parameters.ammo_type.energy_consumption = tostring(
                        tonumber(
                            string.match(energy_consumption, '[%d%.]+')
                        ) *
                        multiplier
                    ) ..
                    string.match(energy_consumption, '%a+')
                end
            end
        end
    end

    local graphics_set = entity['graphics_set']

    if graphics_set then
        local animation = graphics_set['animation']

        if animation then
            local layers = animation.layers

            if layers then
                for _, l in pairs(layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end

            for _, d in pairs({'north', 'east', 'south', 'west'}) do
                if animation[d] then
                    local a_layers = animation[d].layers

                    if a_layers then
                        for _, l in pairs(a_layers) do
                            if not l.draw_as_shadow then
                                l.tint = mod_tint[tier]
                            end
                        end
                    end
                end
            end

            if source.type == 'thruster' then
                animation.tint = mod_tint[tier]
            end
        end

        local idle_animation = graphics_set['idle_animation']

        if idle_animation then
            local layers = idle_animation.layers

            if layers then
                for _, l in pairs(layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end
        end

        local working_visualisations = graphics_set['working_visualisations']

        if working_visualisations then
            for _, d in pairs(working_visualisations) do
                if d.animation then
                    local layers = d.animation.layers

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

        local base_visualisation = graphics_set['base_visualisation']

        if base_visualisation then
            local base_visualisation_animation = base_visualisation['animation']

            if base_visualisation_animation then
                local layers = base_visualisation_animation.layers

                if layers then
                    for _, l in pairs(layers) do
                        if not l.draw_as_shadow then
                            l.tint = mod_tint[tier]
                        end
                    end
                end

                for _, d in pairs({'north', 'north_east', 'east', 'south_east', 'south', 'south_west', 'west', 'north_west'}) do
                    if base_visualisation_animation[d] then
                        local a_layers = base_visualisation_animation[d].layers

                        if a_layers then
                            for _, l in pairs(a_layers) do
                                if not l.draw_as_shadow then
                                    l.tint = mod_tint[tier]
                                end
                            end
                        end
                    end
                end
            end

            for _, v in pairs(entity['graphics_set']['base_visualisation']) do
                if type(v) == 'table' then
                    local v_animation = v.animation

                    if v_animation then
                        local animation_layers = v_animation.layers

                        if animation_layers then
                            for _, l in pairs(animation_layers) do
                                if not l.draw_as_shadow then
                                    l.tint = mod_tint[tier]
                                end
                            end
                        end
                    end
                end
            end
        end

        local integration_patch = graphics_set['integration_patch']

        if integration_patch then
            integration_patch.tint = mod_tint[tier]
        end
    end

    local wet_mining_graphics_set = entity['wet_mining_graphics_set']

    if wet_mining_graphics_set then
        local animation = wet_mining_graphics_set['animation']

        if animation then
            local layers = animation['layers']

            if layers then
                for _, l in pairs(layers) do
                    if not l.draw_as_shadow then
                        l.tint = mod_tint[tier]
                    end
                end
            end
        end
    end

    local base_picture = entity['base_picture']

    if base_picture then
        local sheets = base_picture['sheets']

        if sheets then
            for _, l in pairs(sheets) do
                if not l.draw_as_shadow then
                    l.tint = mod_tint[tier]
                end
            end
        end
    end

    local integration_patch = entity['integration_patch']

    if integration_patch then
        integration_patch.tint = mod_tint[tier]
    end

    for _, c in pairs({'pictures', 'on_animation', 'off_animation'}) do
        local animation = entity[c]

        if animation then
            local layers = animation['layers']

            if layers then
                for _, l in pairs(layers) do
                    if not l.draw_as_shadow then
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

local function main_technology(source, tier)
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

local function main_replace_group(source)
    local entity = data.raw[source.type]
    local base = entity[source.ref_name]

    if not base.fast_replaceable_group then
        base.fast_replaceable_group = source.ref_name
    end

    if source.max > 1 then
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

local machine_count = settings.startup['PHI-MB-MACHINE'].value

if data.raw['assembling-machine'] and data.raw['assembling-machine']['assembling-machine-1'] then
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

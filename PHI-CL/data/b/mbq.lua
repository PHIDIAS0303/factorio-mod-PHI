local config = require('mbq-c')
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

local equipment_tier = settings.startup['PHI-MB-EQUIPMENT'].value

if equipment_tier <= 1 then return end

-- MBQ A 1 BASE ARMOR_GRID,ARMOR,RECIPE.RESEARCH_EFFECT
-- MBQ A 1 SPACE_AGE ARMOR_GRID,ARMOR,RECIPE.RESEARCH_EFFECT
if settings.startup['PHI-MB-EQUIPMENT-ARMOR'].value and config.armor then
    for k, v in pairs(config.armor) do
        if v.enabled then
            local v_tier = tonumber(string.match(k, '[%d%.]+'))
            local v_grid = v.grid
            local grid = table.deepcopy(data.raw['equipment-grid']['large-equipment-grid'])
            grid.width = v_grid.width
            grid.height = v_grid.height
            grid.name = 'equipment-grid-' .. v_grid.width .. 'x' .. v_grid.height
            data:extend({grid})

            local armor = table.deepcopy(data.raw['armor'][v.technology])
            armor.name = k
            armor.order = armor.order .. '-' .. v_tier
            armor.equipment_grid = grid.name
            armor.inventory_size_bonus = armor.inventory_size_bonus + 10
            armor.icons = {
                {
                    icon = armor.icon,
                    tint = mod_tint[v_tier],
                    icon_size = armor.icon_size
                },
                {
                    icon = '__base__/graphics/icons/signal/signal_' .. v_tier .. '.png',
                    icon_size = 64,
                    floating = true,
                    scale = 0.25,
                    shift = {-12, 12}
                }
            }
            armor.icon = nil
            armor.icon_size = nil
            armor.localised_name = {
                'phi-cl.combine-gen',
                {'item-name.' .. v.technology},
                tostring(v_tier)
            }

            for _, r in pairs(armor.resistances) do
                r.decrease = r.decrease + 10
                r.percent = r.percent < 90
                and r.percent + 10
                or r.percent
            end

            data:extend({armor})
            data:extend({{
                type = 'recipe',
                name = armor.name,
                energy_required = 2,
                enabled = false,
                categories = {
                    'crafting'
                },
                ingredients = {
                    {type = 'item', name = v.technology, amount = 2}
                },
                results = {
                    {type = 'item', name = armor.name, amount = 1}
                },
                main_product = armor.name,
                localised_name = {
                    'phi-cl.combine-gen',
                    {'item-name.' .. v.technology},
                    tostring(v_tier)
                }
            }})

            table.insert(
                data.raw.technology[v.technology].effects,
                {type = 'unlock-recipe', recipe = armor.name}
            )
        end
    end

    for _, an in ipairs(data.raw['character']['character']['animations']) do
        if an.armors then
            for _, ar in ipairs(an.armors) do
                if ar == 'power-armor-mk2' and not mods['space-age'] then
                    table.insert(an.armors, 'power-armor-mk3')

                elseif ar == 'mech-armor' then
                    table.insert(an.armors, 'mech-armor-mk2')
                end
            end
        end
    end
end

local function main_equipment(source, tier)
    local equipment = table.deepcopy(data.raw[source.type][source.ref_name])
    local level = tier - source.min + 1
    local multiplier = 2 ^ level

    equipment.name = source.name .. '-mk' .. tier .. '-equipment'
    equipment.take_result = equipment.name

    for _, v in pairs({'power', 'energy_consumption', 'energy_input', 'charging_energy'}) do
        local value = equipment[v]

        equipment[v] = value
        and (
            tostring(
                tonumber(string.match(value, '[%d%.]+')) *
                multiplier
            ) ..
            string.match(value, '%a+')
        )
        or nil
    end

    if equipment.energy_source then
        local energy_source = equipment.energy_source

        for _, v in pairs({'buffer_capacity', 'input_flow_limit', 'output_flow_limit'}) do
            local value = energy_source[v]

            if value then
                equipment.energy_source[v] = tostring(
                    tonumber(string.match(value, '[%d%.]+')) *
                    multiplier
                ) ..
                string.match(value, '%a+')
            end
        end
    end

    for _, v in pairs({'max_shield_value', 'movement_bonus', 'inventory_size_bonus'}) do
        local value = equipment[v]

        if value then
            equipment[v] = value * multiplier
        end
    end

    if equipment.darkness_to_turn_on and equipment.color_lookup then
        equipment.darkness_to_turn_on = 0
        equipment.color_lookup = {{0, '__core__/graphics/color_luts/lut-sunset.png'}}
    end

    if equipment.attack_parameters then
        local attack_parameters = equipment.attack_parameters

        equipment.attack_parameters.cooldown = attack_parameters.cooldown
        and (attack_parameters.cooldown * ((25 - level) / 25))
        or nil
        equipment.attack_parameters.damage_modifier = attack_parameters.damage_modifier
        and (attack_parameters.damage_modifier * multiplier)
        or nil
        equipment.attack_parameters.range = attack_parameters.range
        and (attack_parameters.range + level)
        or nil

        local ammo_type = attack_parameters.ammo_type

        if ammo_type then
            local energy_consumption = ammo_type.energy_consumption

            equipment.attack_parameters.ammo_type.energy_consumption = energy_consumption
            and (
                tostring(
                    tonumber(string.match(energy_consumption, '[%d%.]+')) *
                    multiplier
                ) ..
                string.match(energy_consumption, '%a+')
            )
            or nil

            local action_delivery = ammo_type.action_delivery

            if action_delivery then
                equipment.attack_parameters.ammo_type.action_delivery.max_length = action_delivery.max_length + level
            end
        end
    end

    if equipment.sprite then
        equipment.sprite.tint = mod_tint[tier]
    end

    equipment.localised_name = tier > 1
    and {
        'phi-cl.combine',
        {'?',
            {'equipment-name.' .. source.ref_name},
            {'name.' .. source.ref_name}
        },
        tostring(tier)
    }
    or {
        '?',
        {'equipment-name.' .. source.ref_name},
        {'name.' .. source.ref_name}
    }

    equipment.localised_description = {
        '?',
        {'equipment-description.' .. source.ref_name},
        {'description.' .. source.ref_name}
    }

    data:extend({equipment})
end

local function main_item(source, tier)
    local item = table.deepcopy(data.raw.item[source.ref_name])
    item.name = source.name .. '-mk' .. tier .. '-equipment'
    item['place_as_equipment_result'] = item.name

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
        tostring(tier)}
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
    recipe.name = source.name .. '-mk' .. tier .. '-equipment'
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
            name = tier == source.min
            and source.ref_name
            or (source.name .. '-mk' .. (tier - 1) .. '-equipment'),
            amount = 2
        }
    }
    recipe.results = {
        {type = 'item', name = recipe.name, amount = 1}
    }
    recipe.main_product = recipe.name

    local equipment = data.raw[source.type][recipe.name]

    recipe.localised_name = {
        '?',
        equipment.localised_name,
        ''
    }

    recipe.localised_description = {
        '?',
        equipment.localised_description,
        ''
    }

    data:extend({recipe})
end

local function main_technology(source, tier)
    local technology = data.raw.technology[source.tech]

    if not technology then return end

    if not technology.effects then
        data.raw.technology[source.tech].effects = {}
    end

    table.insert(
        data.raw.technology[source.tech].effects,
        {type = 'unlock-recipe', recipe = source.name .. '-mk' .. tier .. '-equipment'}
    )
end

-- MBQ A 17 BASE ARMOR_EQUIPMENT,RECIPE,RESEARCH_EFFECT
-- MBQ A 4 SPACE_AGE ARMOR_EQUIPMENT,RECIPE,RESEARCH_EFFECT
for _, v in pairs(config.equipment) do
    v.mod = v.mod
    or 'base'
    v.min = v.min
    or 2
    v.max = v.max
    or equipment_tier
    v.ref_name = v.ref_name
    or v.name .. '-equipment'

    local equipment = data.raw[v.type] and data.raw[v.type][v.ref_name]

    if v.mod
    and mods[v.mod]
    and v.max >= v.min
    and equipment
    and not equipment.hidden then
        for j=v.min, v.max, 1 do
            main_equipment(v, j)
            main_item(v, j)
            main_recipe(v, j)
            main_technology(v, j)
        end
    end
end

-- MBQ C 9 BASE ARMOR_EQUIPMENT
-- MBQ C 2 SPACE_AGE ARMOR_EQUIPMENT
if settings.startup['PHI-MB-EQUIPMENT-SIZE'].value then
    for _, e in pairs({'night-vision-equipment', 'energy-shield-equipment', 'battery-equipment', 'solar-panel-equipment', 'generator-equipment','active-defense-equipment', 'movement-bonus-equipment', 'roboport-equipment', 'belt-immunity-equipment', 'inventory-bonus-equipment'}) do
        if data.raw[e] then
            for _, v in pairs(data.raw[e]) do
                v.shape = {
                    width = 1,
                    height = 1,
                    type = 'full',
                    points = {{0, 0}}
                }
            end
        end
    end
end

if data.raw['battery-equipment'] and data.raw['battery-equipment']['battery-equipment'] then
    for i = 4, equipment_tier + 2 do
        local name = 'battery-mk' .. i .. '-equipment'

        if data.raw['battery-equipment'][name] then
            data.raw['battery-equipment'][name].localised_name = {
                'phi-cl.combine',
                {'equipment-name.battery-equipment'},
                tostring(i)
            }
            data.raw['item'][name].localised_name = {
                'phi-cl.combine',
                {'equipment-name.battery-equipment'},
                tostring(i)
            }
            data.raw['recipe'][name].localised_name = {
                'phi-cl.combine',
                {'equipment-name.battery-equipment'},
                tostring(i)
            }
        end
    end
end

if data.raw['energy-shield-equipment'] and data.raw['energy-shield-equipment']['energy-shield-equipment'] then
    for i = 3, equipment_tier + 1 do
        local name = 'energy-shield-mk' .. i .. '-equipment'

        if data.raw['energy-shield-equipment'][name] then
            data.raw['energy-shield-equipment'][name].localised_name = {
                'phi-cl.combine',
                {'equipment-name.energy-shield-equipment'},
                tostring(i)
            }
            data.raw['item'][name].localised_name = {
                'phi-cl.combine',
                {'equipment-name.energy-shield-equipment'},
                tostring(i)
            }
            data.raw['recipe'][name].localised_name = {
                'phi-cl.combine',
                {'equipment-name.energy-shield-equipment'},
                tostring(i)
            }
        end
    end
end

if data.raw['roboport-equipment'] and data.raw['roboport-equipment']['personal-roboport-equipment'] then
    for i = 3, equipment_tier + 1 do
        local name = 'personal-roboport-mk' .. i .. '-equipment'

        if data.raw['roboport-equipment'][name] then
            data.raw['roboport-equipment'][name].localised_name = {
                'phi-cl.combine',
                {'equipment-name.personal-roboport-equipment'},
                tostring(i)
            }
            data.raw['item'][name].localised_name = {
                'phi-cl.combine',
                {'equipment-name.personal-roboport-equipment'},
                tostring(i)
            }
            data.raw['recipe'][name].localised_name = {
                'phi-cl.combine',
                {'equipment-name.personal-roboport-equipment'},
                tostring(i)
            }
        end
    end
end

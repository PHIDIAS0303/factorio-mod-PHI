local items = require('gm-vp-c')
local mbm = require('mbm-c')
local item_sounds = require('__base__/prototypes/item_sounds')
local resource_autoplace = require('resource-autoplace')

if settings.startup['PHI-GM'].value ~= 'VP' then return end

for c, _ in pairs(defines.prototypes.entity) do
    if data.raw[c] then
        for _, v in pairs(data.raw[c]) do
            v.surface_conditions = nil
        end
    end
end

for c, _ in pairs(defines.prototypes.item) do
    if data.raw[c] then
        for _, v in pairs(data.raw[c]) do
            v.auto_recycle = false
        end
    end
end

for _, v in pairs(data.raw.recipe) do
    v.surface_conditions = nil
    v.maximum_productivity = nil
    v.auto_recycle = false
end

-- GM-VP C 1 BASE UTILITY_CONSTANTS
data.raw['utility-constants'].default.default_pipeline_extent = math.max(
    ---@diagnostic disable-next-line: param-type-mismatch
    settings.startup['PHI-MI-PIPE-EXTENT'].value,
    960
)

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['inserter']['stack-inserter'] then
    data.raw['inserter']['stack-inserter'].grab_less_to_match_belt_stack = true
    data.raw['inserter']['stack-inserter'].enter_drop_mode_if_held_stack_spoiled = true
end

-- GM-VP C 1 BASE TOOL
if data.raw.item['space-science-pack'] then
    data.raw.item['space-science-pack'].rocket_launch_products = {
        {type = 'item', name = 'raw-fish', amount = 1}
    }
    data.raw.item['space-science-pack'].send_to_orbit_mode = 'automated'
end

-- GM-VP C 1 BASE ENTITY
if data.raw['rocket-silo'] and data.raw['rocket-silo']['rocket-silo'] then
    data.raw['rocket-silo']['rocket-silo'].launch_to_space_platforms = false
    data.raw['rocket-silo']['rocket-silo'].to_be_inserted_to_rocket_inventory_size = 1
    data.raw['rocket-silo']['rocket-silo'].logistic_trash_inventory_size = 0
end

-- GM-VP A 2 BASE RECIPE
data:extend({
    {
        type = 'item',
        name = 'satellite',
        icon = '__base__/graphics/icons/satellite.png',
        subgroup = 'space-related',
        order = 'd[rocket-parts]-e[satellite]',
        inventory_move_sound = item_sounds.mechanical_inventory_move,
        pick_sound = item_sounds.mechanical_inventory_pickup,
        drop_sound = item_sounds.mechanical_inventory_move,
        stack_size = 1,
        weight = 1 * tons,
        rocket_launch_products = {
            {type = 'item', name = 'space-science-pack', amount = 1000}
        },
        send_to_orbit_mode = 'automated'
    },
    {
        type = 'recipe',
        name = 'satellite',
        energy_required = 5,
        enabled = false,
        categories = {
            'crafting'
        },
        ingredients = {
            {type = 'item', name = 'low-density-structure', amount = 100},
            {type = 'item', name = 'rocket-fuel', amount = 50},
            {type = 'item', name = 'processing-unit', amount = 100},
            {type = 'item', name = 'solar-panel', amount = 100},
            {type = 'item', name = 'accumulator', amount = 100},
            {type = 'item', name = 'radar', amount = 5}
        },
        results = {
            {type = 'item', name = 'satellite', amount = 1}
        },
        requester_paste_multiplier = 1
    }
})

-- GM-VP A 9 BASE RESEARCH
-- GM-VP A 3 SPACE_AGE RESEARCH
if items['technology_productivity'] then
    for k, v in pairs(items['technology_productivity']) do
        local base_prerequisites = v.prerequisites
        local base_ingredient = {
            {'automation-science-pack', 1},
            {'logistic-science-pack', 1},
            {'chemical-science-pack', 1},
            {'production-science-pack', 1},
            {'utility-science-pack', 1}
        }
        local base_effect = {}

        for _, v2 in pairs(v.ingredients) do
            table.insert(base_ingredient, {v2, 1})
            table.insert(base_prerequisites, v2)
        end

        for _, v2 in pairs(v.effects) do
            table.insert(
                base_effect,
                {type = 'change-recipe-productivity', recipe = v2, change = 0.05}
            )
        end

        local icon = (v.mod and v.mod == 'base')
        and ('__base__/graphics/technology/' .. k ..'.png')
        or ('__space-age__/graphics/technology/' .. k ..'.png')

        data:extend({{
            type = 'technology',
            name = k .. '-productivity',
            prerequisites = base_prerequisites,
            effects = base_effect,
            unit = {
                count_formula = '1000 * (1.5 ^ (L - 1))',
                ingredients = base_ingredient,
                time = 60
            },
            icons = {
                {
                    icon = icon,
                    icon_size = 256
                },
                {
                    icon = '__core__/graphics/icons/technology/constants/constant-recipe-productivity.png',
                    icon_size = 128,
                    scale = 0.5,
                    shift = {50, 50}
                }
            },
            order = 'a-i-d',
            max_level = 10,
            upgrade = true,
            localised_name = {'technology-name.' .. k}
        }})
    end
end

data.raw.technology['automation-productivity'].icons[1].icon = '__base__/graphics/technology/automation-2.png'

-- GM-VP A 1 SPACE_AGE RESEARCH_EFFECT
if data.raw.technology['automation'] and data.raw.technology['automation'].effects then
    table.insert(
        data.raw.technology['automation'].effects,
        {type = 'create-ghost-on-entity-death', modifier = true}
    )
end

-- GM-VP C 2 BASE ENTITY
if data.raw['unit-spawner'] then
    for _, v in pairs(data.raw['unit-spawner']) do
        v.captured_spawner_entity = nil
    end
end

-- GM-VP H 4 QUALITY QUALITY
-- GM-VP H 20 SPACE_AGE ENTITY
-- GM-VP H 9 SPACE_AGE SPACE_CONNECTION
-- GM-VP H 3 SPACE_AGE SPACE_LOCATION
for _, c in pairs({'space-connection', 'space-location', 'asteroid', 'asteroid-chunk', 'quality'}) do
    if data.raw[c] then
        for _, v in pairs(data.raw[c]) do
            v.hidden = true
            v.hidden_in_factoriopedia = true
        end
    end
end

-- GM-VP H 18 SPACE_AGE MENU_SIMULATION
if data.raw['utility-constants'] and data.raw['utility-constants']['default'] and data.raw['utility-constants']['default']['main_menu_simulations'] then
    for _, v in pairs({'platform_science', 'platform_moving', 'platform_messy_nuclear', 'vulcanus_lava_forge', 'vulcanus_crossing', 'vulcanus_punishmnent', 'vulcanus_sulfur_drop', 'gleba_agri_towers', 'gleba_pentapod_ponds', 'gleba_egg_escape', 'gleba_farm_attack', 'gleba_grotto', 'fulgora_city_crossing', 'fulgora_recycling_hell', 'fulgora_nightfall', 'fulgora_race', 'aquilo_send_help', 'aquilo_starter'}) do
        if data.raw['utility-constants']['default']['main_menu_simulations'][v] then
            data.raw['utility-constants']['default']['main_menu_simulations'][v] = nil
        end
    end
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['agricultural-tower'] and data.raw['agricultural-tower']['agricultural-tower'] then
    data.raw['agricultural-tower']['agricultural-tower'].energy_source.emissions_per_minute = {pollution = -1}
end

-- GM-VP C 3 SPACE_AGE ENTITY
if data.raw['plant'] then
    if data.raw['plant']['tree-plant'] then
        if data.raw['plant']['tree-plant'].autoplace then
            data.raw['plant']['tree-plant'].autoplace.tile_restriction = nil
        end

        if data.raw['plant']['tree-plant'].minable then
            data.raw['plant']['tree-plant'].minable.results = {
                {type = 'item', name = 'wood', amount = 20}
            }
        end
    end

    if data.raw['plant']['yumako-tree'] then
        data.raw['plant']['yumako-tree'].harvest_emissions = nil

        if data.raw['plant']['yumako-tree'].autoplace then
            data.raw['plant']['yumako-tree'].autoplace.tile_restriction = {
                'artificial-yumako-soil'
            }
        end

        if data.raw['plant']['yumako-tree'].minable then
            data.raw['plant']['yumako-tree'].minable.results = {
                {type = 'item', name = 'yumako', amount = 100}
            }
        end
    end

    if data.raw['plant']['jellystem'] then
        data.raw['plant']['jellystem'].harvest_emissions = nil

        if data.raw['plant']['jellystem'].autoplace then
            data.raw['plant']['jellystem'].autoplace.tile_restriction = {
                'artificial-jellynut-soil'
            }
        end

        if data.raw['plant']['jellystem'].minable then
            data.raw['plant']['jellystem'].minable.results = {
                {type = 'item', name = 'jellynut', amount = 100}
            }
        end
    end
end

-- GM-VP C 2 SPACE_AGE ITEM
if data.raw.item['artificial-yumako-soil'] and data.raw.item['artificial-yumako-soil'].place_as_tile then
    data.raw.item['artificial-yumako-soil'].place_as_tile.condition = {
        ['layers'] = {['water_tile'] = true}
    }
    data.raw.item['artificial-yumako-soil'].place_as_tile.tile_condition = nil
end

if data.raw.item['artificial-jellynut-soil'] and data.raw.item['artificial-jellynut-soil'].place_as_tile then
    data.raw.item['artificial-jellynut-soil'].place_as_tile.condition = {
        ['layers'] = {['water_tile'] = true}
    }
    data.raw.item['artificial-jellynut-soil'].place_as_tile.tile_condition = nil
end

-- GM-VP C 3 SPACE_AGE ENTITY
if data.raw['assembling-machine'] then
    if data.raw['assembling-machine']['electromagnetic-plant'] then
        data.raw['assembling-machine']['electromagnetic-plant'].effect_receiver = nil
        data.raw['assembling-machine']['electromagnetic-plant'].crafting_speed = 2.5
        data.raw['assembling-machine']['electromagnetic-plant'].energy_usage = '872kW'
        data.raw['assembling-machine']['electromagnetic-plant'].energy_source.emissions_per_minute.pollution = 4
        local cc = {}

        if data.raw['assembling-machine']['assembling-machine-3'] and data.raw['assembling-machine']['assembling-machine-3'].crafting_categories then
            for _, v in pairs(data.raw['assembling-machine']['assembling-machine-3'].crafting_categories) do
                table.insert(
                    cc,
                    v
                )
            end
        end

        table.insert(
            cc,
            'electromagnetics'
        )
        data.raw['assembling-machine']['electromagnetic-plant'].crafting_categories = cc
    end

    if data.raw['assembling-machine']['foundry'] then
        data.raw['assembling-machine']['foundry'].effect_receiver = nil
        data.raw['assembling-machine']['foundry'].crafting_speed = 6
        data.raw['assembling-machine']['foundry'].energy_usage = '930kW'
        data.raw['assembling-machine']['foundry'].energy_source.emissions_per_minute.pollution = 3
        local cc = {}

        if data.raw['furnace'] and data.raw['furnace']['electric-furnace'] and data.raw['furnace']['electric-furnace'].crafting_categories then
            for _, v in pairs(data.raw['furnace']['electric-furnace'].crafting_categories) do
                table.insert(
                    cc,
                    v
                )
            end
        end

        table.insert(
            cc,
            'metallurgy'
        )
        data.raw['assembling-machine']['foundry'].crafting_categories = cc
    end

    if data.raw['assembling-machine']['cryogenic-plant'] then
        data.raw['assembling-machine']['cryogenic-plant'].crafting_speed = 3
        data.raw['assembling-machine']['cryogenic-plant'].energy_usage = '1302kW'
        data.raw['assembling-machine']['cryogenic-plant'].energy_source.emissions_per_minute.pollution = 12
        local cct = {}
        local cc = {}

        if data.raw['assembling-machine']['oil-refinery'] and data.raw['assembling-machine']['oil-refinery'].crafting_categories then
            for _, v in pairs(data.raw['assembling-machine']['oil-refinery'].crafting_categories) do
                cct[v] = true
                table.insert(
                    cc,
                    v
                )
            end
        end

        if data.raw['assembling-machine']['chemical-plant'] and data.raw['assembling-machine']['chemical-plant'].crafting_categories then
            for _, v in pairs(data.raw['assembling-machine']['chemical-plant'].crafting_categories) do
                if not cct[v] then
                    cct[v] = true
                    table.insert(
                        cc,
                        v
                    )
                end
            end
        end

        table.insert(
            cc,
            'cryogenics'
        )
        data.raw['assembling-machine']['cryogenic-plant'].crafting_categories = cc
    end
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['lab'] and data.raw['lab']['biolab'] then
    data.raw['lab']['biolab'].science_pack_drain_rate_percent = 100
    data.raw['lab']['biolab'].researching_speed = 3
    data.raw['lab']['biolab'].energy_usage = '180kW'
    data.raw['lab']['biolab'].energy_source.emissions_per_minute = nil
end

-- GM-VP C 1 RECYCLER ENTITY
if data.raw['furnace'] and data.raw['furnace']['recycler'] then
    local asm = table.deepcopy(data.raw['furnace']['recycler'])
    asm.type = 'assembling-machine'
    asm.fixed_recipe = 'scrap-recycling'
    data.extend({asm})
    data.raw['furnace']['recycler'] = nil
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['electric-turret'] and data.raw['electric-turret']['tesla-turret'] then
    data.raw['electric-turret']['tesla-turret'].energy_source.drain = '250kW'
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['chain-active-trigger'] and data.raw['chain-active-trigger']['chain-tesla-turret-chain'] then
    data.raw['chain-active-trigger']['chain-tesla-turret-chain'].fork_chance = 0.3
end

-- GM-VP C 4 SPACE_AGE MAP_GEN_SETTING
-- GM-VP H 4 SPACE_AGE PLANET
if data.raw.planet then
    for _, v in pairs({'vulcanus', 'gleba', 'fulgora', 'aquilo'}) do
        if data.raw.planet[v] then
            data.raw.planet[v].map_gen_settings = nil
            data.raw.planet[v].hidden = true
            data.raw.planet[v].hidden_in_factoriopedia = true
        end
    end
end

-- GM-VP H 1 QUALITY ENTITY
-- GM-VP H 66 SPACE_AGE ENTITY
-- GM-VP H 5 SPACE_AGE FLUID
-- GM-VP H 2 SPACE_AGE ITEM
-- GM-VP H 17 SPACE_AGE MAP_GENERATION
-- GM-VP H 3 SPACE_AGE TILE
if items['hidden'] then
    for k, v in pairs(items['hidden']) do
        if data.raw[v] and data.raw[v][k] then
            data.raw[v][k].hidden = true
            data.raw[v][k].hidden_in_factoriopedia = true
        end
    end
end

local nauvis_control = data.raw.planet and data.raw.planet['nauvis'] and data.raw.planet['nauvis'].map_gen_settings and data.raw.planet['nauvis'].map_gen_settings.autoplace_controls
local nauvis_setting = data.raw.planet and data.raw.planet['nauvis'] and data.raw.planet['nauvis'].map_gen_settings and data.raw.planet['nauvis'].map_gen_settings.autoplace_settings and data.raw.planet['nauvis'].map_gen_settings.autoplace_settings.entity and data.raw.planet['nauvis'].map_gen_settings.autoplace_settings.entity.settings

-- GM-VP H 12 SPACE_AGE RESOURCE_GENERATION
if items['hidden_resource'] and data.raw['resource'] then
    for _, v in pairs(items['hidden_resource']) do
        if data.raw['resource'][v] then
            data.raw['resource'][v].hidden = true
            data.raw['resource'][v].hidden_in_factoriopedia = true
            data.raw['resource'][v].autoplace = nil
            nauvis_control[v:gsub('-', '_')] = nil
            nauvis_setting[v] = nil
        end
    end
end

-- GM-VP C 4 SPACE_AGE RESOURCE_GENERATION
if data.raw['resource'] then
    for _, v in pairs({'tungsten-ore', 'scrap'}) do
        if data.raw['resource'][v] and data.raw['resource'][v].autoplace then
            nauvis_control[v:gsub('-', '_')] = {}
            nauvis_setting[v] = {}
            data.raw['resource'][v].autoplace = resource_autoplace.resource_autoplace_settings{
                name = v,
                order = 'b',
                base_density = 6,
                base_spots_per_km2 = 1.35,
                has_starting_area_placement = false,
                regular_rq_factor_multiplier = 1.0,
                starting_rq_factor_multiplier = 1.1
            }
        end
    end

    for _, v in pairs({'lithium-brine', 'fluorine-vent'}) do
        if data.raw['resource'][v] and data.raw['resource'][v].autoplace then
            nauvis_control[v:gsub('-', '_')] = {}
            nauvis_setting[v] = {}
            data.raw['resource'][v].minable.results[1].amount_min = 10
            data.raw['resource'][v].minable.results[1].amount_max = 10
            data.raw['resource'][v].autoplace = resource_autoplace.resource_autoplace_settings{
                name = v,
                order = 'c',
                base_density = 8.2,
                has_starting_area_placement = false,
                regular_rq_factor_multiplier = 1.0,
                base_spots_per_km2 = 1.35,
                random_probability = 1/48,
                random_spot_size_minimum = 1,
                random_spot_size_maximum = 1,
                additional_richness = 220000,
            }
        end
    end
end

-- GM-VP H 93 SPACE_AGE TILE
if data.raw['tile'] then
    for _, v in pairs(data.raw['tile']) do
        if v.subgroup and (v.subgroup == 'vulcanus-tiles' or v.subgroup == 'gleba-tiles' or v.subgroup == 'gleba-water-tiles' or v.subgroup == 'fulgora-tiles' or v.subgroup == 'aquilo-tiles') then
            v.hidden = true
            v.hidden_in_factoriopedia = true
        end
    end

    for _, v in pairs({'artificial-yumako-soil', 'artificial-jellynut-soil'}) do
        if data.raw.tile[v] then
            data.raw.tile[v].hidden = false
            data.raw.tile[v].hidden_in_factoriopedia = false
        end
    end
end

-- GM-VP C 1 SPACE_AGE RECIPE
if data.raw.recipe['ice-melting'] then
    data.raw.recipe['ice-melting'].enabled = true
    data.raw.recipe['ice-melting'].energy_required = 0.5
    data.raw.recipe['ice-melting'].allow_productivity = false
    data.raw.recipe['ice-melting'].results = {
        {type = 'fluid', name = 'water', amount = 10}
    }
end

-- GM-VP A 1 SPACE_AGE RECIPE
if data.raw.item['ice'] then
    data:extend({{
        type = 'recipe',
        name = 'ice',
        energy_required = 0.5,
        enabled = true,
        icon = data.raw.item['ice'].icon,
        categories = {
            'chemistry'
        },
        ingredients = {
            {type = 'fluid', name = 'water', amount = 10, fluidbox_multiplier = 10}
        },
        results = {
            {type = 'item', name = 'ice', amount = 1}
        },
        main_product = 'ice',
        allow_productivity = false,
        localised_name = {'item-name.ice'}
    }})
end

-- GM-VP H 30 SPACE_AGE RESEARCH
-- GM-VP H 5 QUALITY RESEARCH
if items['technology'] then
    for t, _ in pairs(items['technology']) do
        if data.raw.technology[t] then
            data.raw.technology[t].hidden = true
            data.raw.technology[t].hidden_in_factoriopedia = true
            data.raw.technology[t].effects = nil
            data.raw.technology[t].research_trigger = nil
            data.raw.technology[t].unit = {
                count = 1000,
                time = 30,
                ingredients = {
                    {'automation-science-pack', 1}
                }
            }
        end
    end
end

-- GM-VP C 27 BASE RESEARCH
-- GM-VP C 39 SPACE_AGE RESEARCH
if items['technology_reform'] then
    for t, l in pairs(items['technology_reform']) do
        if data.raw.technology[t] then
            for _, c in pairs({'prerequisites', 'effects', 'max_level', 'unit'}) do
                if l[c] then
                    data.raw.technology[t][c] = l[c]
                end
            end

            if data.raw.technology[t]['unit'] then
                data.raw.technology[t].research_trigger = nil

                for _, c in pairs({'ingredients', 'count', 'count_formula'}) do
                    if l['unit_' .. c] then
                        data.raw.technology[t]['unit'][c] = l['unit_' .. c]
                    end
                end
            end
        end
    end
end

-- GM-VP C 1 BASE ENTITY
-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['lab'] then
    for _, v in pairs(data.raw['lab']) do
        for i = #v.inputs, 1, -1 do
            if data.raw.item[v.inputs[i]] and data.raw.item[v.inputs[i]].hidden then
                table.remove(
                    v.inputs,
                    i
                )
            end
        end
    end
end

for _, v in pairs(data.raw.technology) do
    if v.unit and v.unit.ingredients then
        for i = #v.unit.ingredients, 1, -1 do
            if data.raw.item[v.unit.ingredients[i][1]].hidden then
                table.remove(
                    v.unit.ingredients,
                    i
                )
            end
        end
    end
end

if settings.startup['PHI-MB-MACHINE'].value and settings.startup['PHI-MB-MACHINE'].value > 1 and mbm and data.raw.technology and data.raw.recipe then
    for i = 2, settings.startup['PHI-MB-MACHINE'].value do
        for _, v in pairs({'foundry', 'electromagnetic-plant', 'cryogenic-plant'}) do
            if mbm[v] and mbm[v].max and mbm[v].max >= i and mbm[v].tech and data.raw.technology[mbm[v].tech] and data.raw.recipe[v .. '-' .. i] then
                table.insert(
                    data.raw.technology[mbm[v].tech].effects,
                    {type = 'unlock-recipe', recipe = v .. '-' .. i}
                )
            end
        end
    end
end

-- GM-VP H 22 SPACE_AGE ITEM
-- GM-VP H 1 QUALITY ITEM
if items['item'] then
    for i, _ in pairs(items['item']) do
        if data.raw.item[i] then
            data.raw.item[i].hidden = true
            data.raw.item[i].hidden_in_factoriopedia = true
        end
    end
end

-- GM-VP C 17 BASE RECIPE
-- GM-VP C 63 SPACE_AGE RECIPE
if items['recipe_reform'] then
    for r, t in pairs(items['recipe_reform']) do
        if data.raw.recipe[r] then
            for k, v in pairs(t) do
                if k == 'ingredients' or k == 'results' then
                    for _, i in pairs(v) do
                        if not i.type then
                            i.type = 'item'
                        end

                        if not i.amount then
                            i.amount = 1
                        end
                    end
                end

                data.raw.recipe[r][k] = v
            end
        end
    end
end

-- GM-VP H 52 SPACE_AGE RECIPE
-- GM-VP H 1 QUALITY RECIPE
if items['recipe'] then
    for r, _ in pairs(items['recipe']) do
        if data.raw.recipe[r] then
            data.raw.recipe[r].hidden = true
            data.raw.recipe[r].hidden_in_factoriopedia = true
        end
    end
end

-- GM-VP C 3 QUALITY MODULE,RECIPE
for _, v in pairs({'quality-module', 'quality-module-2', 'quality-module-3'}) do
    for _, c in pairs({'module', 'recipe'}) do
        if data.raw[c][v] then
            data.raw[c][v].hidden = true
            data.raw[c][v].hidden_in_factoriopedia = true
        end
    end
end

-- GM-VP H 4 QUALITY QUALITY
for _, v in pairs({'uncommon', 'rare', 'epic', 'legendary'}) do
    if data.raw.quality[v] then
        data.raw.quality[v].next = nil
        data.raw.quality[v].next_probability = nil
        data.raw.quality[v].hidden = true
        data.raw.quality[v].hidden_in_factoriopedia = true
    end
end

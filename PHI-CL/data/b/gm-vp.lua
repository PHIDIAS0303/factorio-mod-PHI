local config = require('gm-vp-c')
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

-- GM-VP C 2 SPACE_AGE ENTITY
if data.raw['cargo-bay'] then
    if data.raw['cargo-bay']['cargo-bay'] then
        data.raw['cargo-bay']['cargo-bay'].inventory_size_bonus = 40
    end

    if data.raw['cargo-bay']['landing-pad-unloading-bay'] then
        data.raw['cargo-bay']['landing-pad-unloading-bay'].inventory_size_bonus = 5
        data.raw['cargo-bay']['landing-pad-unloading-bay'].use_unloading_distance_limit = false
    end
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['inserter']
and data.raw['inserter']['stack-inserter'] then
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
if data.raw['rocket-silo']
and data.raw['rocket-silo']['rocket-silo'] then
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
if config['technology_productivity'] then
    for k, v in pairs(config['technology_productivity']) do
        local base_ingredient = {
            {'automation-science-pack', 1},
            {'logistic-science-pack', 1},
            {'chemical-science-pack', 1},
            {'production-science-pack', 1},
            {'utility-science-pack', 1}
        }
        local base_effect = {}

        for _, v2 in pairs(v.ingredients) do
            table.insert(
                base_ingredient,
                {v2, 1}
            )
            table.insert(
                v.prerequisites,
                v2
            )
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
            prerequisites = v.prerequisites,
            effects = base_effect,
            unit = {
                count_formula = '1000 * (1.5 ^ (L - 1))',
                ingredients = base_ingredient,
                time = 60
            },
            icons = util.technology_icon_constant_recipe_productivity(icon),
            order = 'a-i-d',
            max_level = 10,
            upgrade = true,
            localised_name = {'technology-name.' .. k}
        }})
    end
end

data.raw.technology['automation-productivity'].icons = util.technology_icon_constant_recipe_productivity('__base__/graphics/technology/automation-2.png')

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
if data.raw['utility-constants']
and data.raw['utility-constants']['default']
and data.raw['utility-constants']['default']['main_menu_simulations'] then
    for _, v in pairs({'platform_science', 'platform_moving', 'platform_messy_nuclear', 'vulcanus_lava_forge', 'vulcanus_crossing', 'vulcanus_punishmnent', 'vulcanus_sulfur_drop', 'gleba_agri_towers', 'gleba_pentapod_ponds', 'gleba_egg_escape', 'gleba_farm_attack', 'gleba_grotto', 'fulgora_city_crossing', 'fulgora_recycling_hell', 'fulgora_nightfall', 'fulgora_race', 'aquilo_send_help', 'aquilo_starter'}) do
        data.raw['utility-constants']['default']['main_menu_simulations'][v] = nil
    end
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['agricultural-tower']
and data.raw['agricultural-tower']['agricultural-tower']
and data.raw['agricultural-tower']['agricultural-tower'].energy_source then
    data.raw['agricultural-tower']['agricultural-tower'].energy_source.emissions_per_minute = {pollution = -1}
end

-- GM-VP C 3 SPACE_AGE ENTITY
if data.raw['plant'] then
    local tree_plant = data.raw['plant']['tree-plant']

    if tree_plant then
        if tree_plant.autoplace then
            data.raw['plant']['tree-plant'].autoplace.tile_restriction = nil
        end

        if tree_plant.minable then
            data.raw['plant']['tree-plant'].minable.results = {
                {type = 'item', name = 'wood', amount = 20}
            }
        end
    end

    local yumako_tree = data.raw['plant']['yumako-tree']

    if yumako_tree then
        data.raw['plant']['yumako-tree'].harvest_emissions = nil

        if data.raw['plant']['yumako-tree'].autoplace then
            yumako_tree.autoplace.tile_restriction = {
                'artificial-yumako-soil'
            }
        end

        if yumako_tree.minable then
            data.raw['plant']['yumako-tree'].minable.results = {
                {type = 'item', name = 'yumako', amount = 100}
            }
        end
    end

    local jellystem = data.raw['plant']['jellystem']

    if jellystem then
        data.raw['plant']['jellystem'].harvest_emissions = nil

        if jellystem.autoplace then
            data.raw['plant']['jellystem'].autoplace.tile_restriction = {
                'artificial-jellynut-soil'
            }
        end

        if jellystem.minable then
            data.raw['plant']['jellystem'].minable.results = {
                {type = 'item', name = 'jellynut', amount = 100}
            }
        end
    end
end

-- GM-VP C 2 SPACE_AGE ITEM
for _, v in pairs({'artificial-yumako-soil', 'artificial-jellynut-soil'}) do
    local item = data.raw.item[v]

    if item and item.place_as_tile then
        data.raw.item[v].place_as_tile.condition = {
            ['layers'] = {['water_tile'] = true}
        }
        data.raw.item[v].place_as_tile.tile_condition = nil
    end
end

-- GM-VP C 3 SPACE_AGE ENTITY
if data.raw['assembling-machine'] then
    local electromagnetic_plant = data.raw['assembling-machine']['electromagnetic-plant']

    if electromagnetic_plant then
        data.raw['assembling-machine']['electromagnetic-plant'].effect_receiver = nil
        data.raw['assembling-machine']['electromagnetic-plant'].crafting_speed = 2.5
        data.raw['assembling-machine']['electromagnetic-plant'].energy_usage = '872kW'
        data.raw['assembling-machine']['electromagnetic-plant'].energy_source.emissions_per_minute.pollution = 4
        local cc = {}
        local asm = data.raw['assembling-machine']['assembling-machine-3']

        if asm and asm.crafting_categories then
            for _, v in pairs(asm.crafting_categories) do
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

    local foundry = data.raw['assembling-machine']['foundry']

    if foundry then
        data.raw['assembling-machine']['foundry'].effect_receiver = nil
        data.raw['assembling-machine']['foundry'].crafting_speed = 6
        data.raw['assembling-machine']['foundry'].energy_usage = '930kW'
        data.raw['assembling-machine']['foundry'].energy_source.emissions_per_minute.pollution = 3
        local cc = {}

        if data.raw['furnace'] then
            local electric_furnace = data.raw['furnace']['electric-furnace']

            if electric_furnace and electric_furnace.crafting_categories then
                for _, v in pairs(electric_furnace.crafting_categories) do
                    table.insert(
                        cc,
                        v
                    )
                end
            end
        end

        table.insert(
            cc,
            'metallurgy'
        )
        data.raw['assembling-machine']['foundry'].crafting_categories = cc
    end

    local cryogenic_plant = data.raw['assembling-machine']['cryogenic-plant']

    if cryogenic_plant then
        data.raw['assembling-machine']['cryogenic-plant'].crafting_speed = 3
        data.raw['assembling-machine']['cryogenic-plant'].energy_usage = '1302kW'
        data.raw['assembling-machine']['cryogenic-plant'].energy_source.emissions_per_minute.pollution = 12
        local cct = {}
        local cc = {}

        for _, c in pairs({'oil-refinery', 'chemical-plant'}) do
            local m = data.raw['assembling-machine'][c]

            if m and m.crafting_categories then
                local mc = m.crafting_categories

                for _, v in pairs(mc) do
                    if not cct[v] then
                        cct[v] = true
                        table.insert(
                            cc,
                            v
                        )
                    end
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
if data.raw['lab']
and data.raw['lab']['biolab'] then
    data.raw['lab']['biolab'].science_pack_drain_rate_percent = 100
    data.raw['lab']['biolab'].researching_speed = 3
    data.raw['lab']['biolab'].energy_usage = '180kW'
    data.raw['lab']['biolab'].energy_source.emissions_per_minute = nil
end

-- GM-VP C 1 RECYCLER ENTITY
if data.raw['furnace']
and data.raw['furnace']['recycler'] then
    local asm = table.deepcopy(data.raw['furnace']['recycler'])
    asm.type = 'assembling-machine'
    asm.fixed_recipe = 'scrap-recycling'
    data.extend({asm})
    data.raw['furnace']['recycler'] = nil
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['electric-turret']
and data.raw['electric-turret']['tesla-turret'] then
    data.raw['electric-turret']['tesla-turret'].energy_source.drain = '250kW'
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['chain-active-trigger']
and data.raw['chain-active-trigger']['chain-tesla-turret-chain'] then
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
if config['hidden'] then
    for k, v in pairs(config['hidden']) do
        if data.raw[v]
        and data.raw[v][k] then
            data.raw[v][k].hidden = true
            data.raw[v][k].hidden_in_factoriopedia = true
        end
    end
end

-- GM-VP C 4 SPACE_AGE RESOURCE_GENERATION
-- GM-VP H 12 SPACE_AGE RESOURCE_GENERATION
if config['hidden_resource'] then
    for _, v in pairs(config['hidden_resource']) do
        if data.raw['resource'][v] then
            data.raw['resource'][v].hidden = true
            data.raw['resource'][v].hidden_in_factoriopedia = true
            data.raw['resource'][v].autoplace = nil

            if data.raw.planet then
                for _, p in pairs(data.raw.planet) do
                    if p.map_gen_settings then
                        if p.map_gen_settings.autoplace_controls then
                            p.map_gen_settings.autoplace_controls[v:gsub('-', '_')] = nil
                        end

                        if p.map_gen_settings.autoplace_settings
                        and p.map_gen_settings.autoplace_settings.entity
                        and p.map_gen_settings.autoplace_settings.entity.settings then
                            p.map_gen_settings.autoplace_settings.entity.settings[v] = nil
                        end
                    end
                end
            end
        end
    end
end

for _, v in pairs({'tungsten-ore', 'scrap'}) do
    if data.raw['resource'][v] and data.raw['resource'][v].autoplace then
        if data.raw.planet then
            for _, p in pairs(data.raw.planet) do
                if p.map_gen_settings then
                    if p.map_gen_settings.autoplace_controls then
                        p.map_gen_settings.autoplace_controls[v:gsub('-', '_')] = {}
                    end

                    if p.map_gen_settings.autoplace_settings
                    and p.map_gen_settings.autoplace_settings.entity
                    and p.map_gen_settings.autoplace_settings.entity.settings then
                        p.map_gen_settings.autoplace_settings.entity.settings[v] = {}
                    end
                end
            end
        end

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
        if data.raw.planet then
            for _, p in pairs(data.raw.planet) do
                if p.map_gen_settings then
                    if p.map_gen_settings.autoplace_controls then
                        p.map_gen_settings.autoplace_controls[v:gsub('-', '_')] = {}
                    end

                    if p.map_gen_settings.autoplace_settings
                    and p.map_gen_settings.autoplace_settings.entity
                    and p.map_gen_settings.autoplace_settings.entity.settings then
                        p.map_gen_settings.autoplace_settings.entity.settings[v] = {}
                    end
                end
            end
        end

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

-- GM-VP H 93 SPACE_AGE TILE
if data.raw['tile'] then
    for _, v in pairs(data.raw['tile']) do
        if v.subgroup and (
            v.subgroup == 'vulcanus-tiles'
            or v.subgroup == 'gleba-tiles'
            or v.subgroup == 'gleba-water-tiles'
            or v.subgroup == 'fulgora-tiles'
            or v.subgroup == 'aquilo-tiles'
        ) then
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
            {type = 'fluid', name = 'water', amount = 10}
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
if config['technology'] then
    for t, _ in pairs(config['technology']) do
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

-- GM-VP C 28 BASE RESEARCH
-- GM-VP C 39 SPACE_AGE RESEARCH
if config['technology_reform'] then
    for t, l in pairs(config['technology_reform']) do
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
            local item = data.raw.item[v.inputs[i]]

            if item and item.hidden then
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
        local ingredients = v.unit.ingredients

        for i = #ingredients, 1, -1 do
            if data.raw.item[ingredients[i][1]].hidden then
                table.remove(
                    v.unit.ingredients,
                    i
                )
            end
        end
    end
end

local machine_count = settings.startup['PHI-MB-MACHINE'].value

if machine_count
and machine_count > 1
and mbm
and data.raw.technology
and data.raw.recipe then
    for i = 2, machine_count do
        for _, v in pairs({'foundry', 'electromagnetic-plant', 'cryogenic-plant'}) do
            local machine = mbm[v]

            if machine
            and machine.max
            and machine.max >= i
            and machine.tech
            and data.raw.technology[machine.tech]
            and data.raw.recipe[v .. '-' .. i] then
                table.insert(
                    data.raw.technology[machine.tech].effects,
                    {type = 'unlock-recipe', recipe = v .. '-' .. i}
                )
            end
        end
    end
end

-- GM-VP H 22 SPACE_AGE ITEM
-- GM-VP H 1 QUALITY ITEM
if config['item'] then
    for i, _ in pairs(config['item']) do
        if data.raw.item[i] then
            data.raw.item[i].hidden = true
            data.raw.item[i].hidden_in_factoriopedia = true
        end
    end
end

-- GM-VP C 17 BASE RECIPE
-- GM-VP C 64 SPACE_AGE RECIPE
if config['recipe_reform'] then
    for r, t in pairs(config['recipe_reform']) do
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
if config['recipe'] then
    for r, _ in pairs(config['recipe']) do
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

    -- data.raw.quality[v].icon = 64x64
end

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
    local bay = data.raw['cargo-bay']
    local cargo_bay = bay['cargo-bay']
    local unloading_bay = bay['landing-pad-unloading-bay']

    if cargo_bay then
        cargo_bay.inventory_size_bonus = 40
    end

    if unloading_bay then
        unloading_bay.inventory_size_bonus = 5
        unloading_bay.use_unloading_distance_limit = false
    end
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['inserter'] then
    local stack_inserter = data.raw['inserter']['stack-inserter']

    if stack_inserter then
        stack_inserter.grab_less_to_match_belt_stack = true
        stack_inserter.enter_drop_mode_if_held_stack_spoiled = true
    end
end

-- GM-VP C 1 BASE TOOL
local space_science_pack = data.raw.item['space-science-pack']

if space_science_pack then
    space_science_pack.rocket_launch_products = {
        {type = 'item', name = 'raw-fish', amount = 1}
    }
    space_science_pack.send_to_orbit_mode = 'automated'
end

-- GM-VP C 1 BASE ENTITY
if data.raw['rocket-silo'] then
    local rocket_silo = data.raw['rocket-silo']['rocket-silo']

    if rocket_silo then
        rocket_silo.launch_to_space_platforms = false
        rocket_silo.to_be_inserted_to_rocket_inventory_size = 1
        rocket_silo.logistic_trash_inventory_size = 0
    end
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
            table.insert(
                base_ingredient,
                {v2, 1}
            )
            table.insert(
                base_prerequisites,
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
            prerequisites = base_prerequisites,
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
if data.raw['utility-constants'] and data.raw['utility-constants']['default'] then
    local main_menu_simulations = data.raw['utility-constants']['default']['main_menu_simulations']

    if main_menu_simulations then
        for _, v in pairs({'platform_science', 'platform_moving', 'platform_messy_nuclear', 'vulcanus_lava_forge', 'vulcanus_crossing', 'vulcanus_punishmnent', 'vulcanus_sulfur_drop', 'gleba_agri_towers', 'gleba_pentapod_ponds', 'gleba_egg_escape', 'gleba_farm_attack', 'gleba_grotto', 'fulgora_city_crossing', 'fulgora_recycling_hell', 'fulgora_nightfall', 'fulgora_race', 'aquilo_send_help', 'aquilo_starter'}) do
            main_menu_simulations[v] = nil
        end
    end
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['agricultural-tower'] then
    local agricultural_tower = data.raw['agricultural-tower']['agricultural-tower']

    if agricultural_tower then
        agricultural_tower.energy_source.emissions_per_minute = {pollution = -1}
    end
end

-- GM-VP C 3 SPACE_AGE ENTITY
if data.raw['plant'] then
    local tree_plant = data.raw['plant']['tree-plant']

    if tree_plant then
        if tree_plant.autoplace then
            tree_plant.autoplace.tile_restriction = nil
        end

        if tree_plant.minable then
            tree_plant.minable.results = {
                {type = 'item', name = 'wood', amount = 20}
            }
        end
    end

    local yumako_tree = data.raw['plant']['yumako-tree']

    if yumako_tree then
        yumako_tree.harvest_emissions = nil

        if yumako_tree.autoplace then
            yumako_tree.autoplace.tile_restriction = {
                'artificial-yumako-soil'
            }
        end

        if yumako_tree.minable then
            yumako_tree.minable.results = {
                {type = 'item', name = 'yumako', amount = 100}
            }
        end
    end

    local jellystem = data.raw['plant']['jellystem']

    if jellystem then
        jellystem.harvest_emissions = nil

        if jellystem.autoplace then
            jellystem.autoplace.tile_restriction = {
                'artificial-jellynut-soil'
            }
        end

        if jellystem.minable then
            jellystem.minable.results = {
                {type = 'item', name = 'jellynut', amount = 100}
            }
        end
    end
end

-- GM-VP C 2 SPACE_AGE ITEM
for _, v in pairs({'artificial-yumako-soil', 'artificial-jellynut-soil'}) do
    local item = data.raw.item[v]

    if item and item.place_as_tile then
        item.place_as_tile.condition = {
            ['layers'] = {['water_tile'] = true}
        }
        item.place_as_tile.tile_condition = nil
    end
end

-- GM-VP C 3 SPACE_AGE ENTITY
if data.raw['assembling-machine'] then
    local electromagnetic_plant = data.raw['assembling-machine']['electromagnetic-plant']

    if electromagnetic_plant then
        electromagnetic_plant.effect_receiver = nil
        electromagnetic_plant.crafting_speed = 2.5
        electromagnetic_plant.energy_usage = '872kW'
        electromagnetic_plant.energy_source.emissions_per_minute.pollution = 4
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
        electromagnetic_plant.crafting_categories = cc
    end

    local foundry = data.raw['assembling-machine']['foundry']

    if foundry then
        foundry.effect_receiver = nil
        foundry.crafting_speed = 6
        foundry.energy_usage = '930kW'
        foundry.energy_source.emissions_per_minute.pollution = 3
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
        foundry.crafting_categories = cc
    end

    local cryogenic_plant = data.raw['assembling-machine']['cryogenic-plant']

    if cryogenic_plant then
        cryogenic_plant.crafting_speed = 3
        cryogenic_plant.energy_usage = '1302kW'
        cryogenic_plant.energy_source.emissions_per_minute.pollution = 12
        local cct = {}
        local cc = {}
        local oil_refinery = data.raw['assembling-machine']['oil-refinery']

        if oil_refinery and oil_refinery.crafting_categories then
            for _, v in pairs(oil_refinery.crafting_categories) do
                cct[v] = true
                table.insert(
                    cc,
                    v
                )
            end
        end

        local chemical_plant = data.raw['assembling-machine']['chemical-plant']

        if chemical_plant and chemical_plant.crafting_categories then
            for _, v in pairs(chemical_plant.crafting_categories) do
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
        cryogenic_plant.crafting_categories = cc
    end
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['lab'] then
    local biolab = data.raw['lab']['biolab']

    if biolab then
        biolab.science_pack_drain_rate_percent = 100
        biolab.researching_speed = 3
        biolab.energy_usage = '180kW'
        biolab.energy_source.emissions_per_minute = nil
    end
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
if data.raw['electric-turret'] then
    local tesla_turret = data.raw['electric-turret']['tesla-turret']

    if tesla_turret then
        tesla_turret.energy_source.drain = '250kW'
    end
end

-- GM-VP C 1 SPACE_AGE ENTITY
if data.raw['chain-active-trigger'] then
    local chain_trigger = data.raw['chain-active-trigger']['chain-tesla-turret-chain']

    if chain_trigger then
        chain_trigger.fork_chance = 0.3
    end
end

-- GM-VP C 4 SPACE_AGE MAP_GEN_SETTING
-- GM-VP H 4 SPACE_AGE PLANET
if data.raw.planet then
    for _, v in pairs({'vulcanus', 'gleba', 'fulgora', 'aquilo'}) do
        local planet = data.raw.planet[v]

        if planet then
            planet.map_gen_settings = nil
            planet.hidden = true
            planet.hidden_in_factoriopedia = true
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
        if data.raw[v] then
            local datum = data.raw[v][k]

            if datum then
                datum.hidden = true
                datum.hidden_in_factoriopedia = true
            end
        end
    end
end

local nauvis = data.raw.planet and data.raw.planet['nauvis']
local nauvis_map_gen = nauvis and nauvis.map_gen_settings

local nauvis_control = nauvis_map_gen and nauvis_map_gen.autoplace_controls
local nauvis_setting = nauvis_map_gen and nauvis_map_gen.autoplace_settings and nauvis_map_gen.autoplace_settings.entity and nauvis_map_gen.autoplace_settings.entity.settings

-- GM-VP H 12 SPACE_AGE RESOURCE_GENERATION
if config['hidden_resource'] and data.raw['resource'] then
    for _, v in pairs(config['hidden_resource']) do
        local resource = data.raw['resource'][v]

        if resource then
            resource.hidden = true
            resource.hidden_in_factoriopedia = true
            resource.autoplace = nil
            nauvis_control[v:gsub('-', '_')] = nil
            nauvis_setting[v] = nil
        end
    end
end

-- GM-VP C 4 SPACE_AGE RESOURCE_GENERATION
if data.raw['resource'] then
    for _, v in pairs({'tungsten-ore', 'scrap'}) do
        local resource = data.raw['resource'][v]

        if resource and resource.autoplace then
            nauvis_control[v:gsub('-', '_')] = {}
            nauvis_setting[v] = {}
            resource.autoplace = resource_autoplace.resource_autoplace_settings{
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
        local resource = data.raw['resource'][v]

        if resource and resource.autoplace then
            nauvis_control[v:gsub('-', '_')] = {}
            nauvis_setting[v] = {}
            resource.minable.results[1].amount_min = 10
            resource.minable.results[1].amount_max = 10
            resource.autoplace = resource_autoplace.resource_autoplace_settings{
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
        local tile = data.raw.tile[v]

        if tile then
            tile.hidden = false
            tile.hidden_in_factoriopedia = false
        end
    end
end

-- GM-VP C 1 SPACE_AGE RECIPE
local ice_melting = data.raw.recipe['ice-melting']

if ice_melting then
    ice_melting.enabled = true
    ice_melting.energy_required = 0.5
    ice_melting.allow_productivity = false
    ice_melting.results = {
        {type = 'fluid', name = 'water', amount = 10}
    }
end

-- GM-VP A 1 SPACE_AGE RECIPE
local ice = data.raw.item['ice']

if ice then
    data:extend({{
        type = 'recipe',
        name = 'ice',
        energy_required = 0.5,
        enabled = true,
        icon = ice.icon,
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
if config['technology'] then
    for t, _ in pairs(config['technology']) do
        local technology = data.raw.technology[t]

        if technology then
            technology.hidden = true
            technology.hidden_in_factoriopedia = true
            technology.effects = nil
            technology.research_trigger = nil
            technology.unit = {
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
        local technology = data.raw.technology[t]

        if technology then
            for _, c in pairs({'prerequisites', 'effects', 'max_level', 'unit'}) do
                if l[c] then
                    technology[c] = l[c]
                end
            end

            if technology['unit'] then
                technology.research_trigger = nil

                for _, c in pairs({'ingredients', 'count', 'count_formula'}) do
                    if l['unit_' .. c] then
                        technology['unit'][c] = l['unit_' .. c]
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
                    ingredients,
                    i
                )
            end
        end
    end
end

local machine_count = settings.startup['PHI-MB-MACHINE'].value

if machine_count and machine_count > 1 and mbm and data.raw.technology and data.raw.recipe then
    for i = 2, machine_count do
        for _, v in pairs({'foundry', 'electromagnetic-plant', 'cryogenic-plant'}) do
            local machine = mbm[v]

            if machine and machine.max and machine.max >= i and machine.tech and data.raw.technology[machine.tech] and data.raw.recipe[v .. '-' .. i] then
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
        local item = data.raw.item[i]

        if item then
            item.hidden = true
            item.hidden_in_factoriopedia = true
        end
    end
end

-- GM-VP C 17 BASE RECIPE
-- GM-VP C 64 SPACE_AGE RECIPE
if config['recipe_reform'] then
    for r, t in pairs(config['recipe_reform']) do
        local recipe = data.raw.recipe[r]

        if recipe then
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

                recipe[k] = v
            end
        end
    end
end

-- GM-VP H 52 SPACE_AGE RECIPE
-- GM-VP H 1 QUALITY RECIPE
if config['recipe'] then
    for r, _ in pairs(config['recipe']) do
        local recipe = data.raw.recipe[r]

        if recipe then
            recipe.hidden = true
            recipe.hidden_in_factoriopedia = true
        end
    end
end

-- GM-VP C 3 QUALITY MODULE,RECIPE
for _, v in pairs({'quality-module', 'quality-module-2', 'quality-module-3'}) do
    for _, c in pairs({'module', 'recipe'}) do
        local datum = data.raw[c][v]

        if datum then
            datum.hidden = true
            datum.hidden_in_factoriopedia = true
        end
    end
end

-- GM-VP H 4 QUALITY QUALITY
for _, v in pairs({'uncommon', 'rare', 'epic', 'legendary'}) do
    local quality = data.raw.quality[v]

    if quality then
        quality.next = nil
        quality.next_probability = nil
        quality.hidden = true
        quality.hidden_in_factoriopedia = true
    end
end

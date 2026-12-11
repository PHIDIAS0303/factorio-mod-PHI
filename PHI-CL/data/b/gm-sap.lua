
if settings.startup['PHI-GM'].value ~= 'SAP' then return end

-- GM-SAP C 16 SPACE_AGE ENTITY
if data.raw['asteroid'] then
    for _, asteroid in pairs(data.raw['asteroid']) do
        if asteroid.dying_trigger_effect then
            for _, trigger in pairs(asteroid.dying_trigger_effect) do
                if trigger.type == 'create-asteroid-chunk' then
                    trigger.probability = (trigger.probability or 1) / 4
                end
            end
        end

        for _, r in pairs(asteroid.resistances) do
            r.percent = math.max(r.percent, 98)
        end
    end
end

-- GM-SAP C 4 SPACE_AGE ENTITY
if data.raw['asteroid-chunk'] and data.raw.item then
    for _, chunk in pairs({'carbonic-asteroid-chunk', 'metallic-asteroid-chunk', 'promethium-asteroid-chunk', 'oxide-asteroid-chunk'}) do
        local asteroid_chunk = data.raw['asteroid-chunk'][chunk]

        if asteroid_chunk and asteroid_chunk.minable then
            asteroid_chunk.minable.count = (asteroid_chunk.minable.count or 1) * 4
        end

        local item = data.raw.item[chunk]

        if item then
            item.stack_size = data.raw['inserter']['stack-inserter'].max_belt_stack_size
        end
    end
end

-- GM-SAP C 1 BASE ENTITY
if data.raw['rocket-silo'] then
    local rocket_silo = data.raw['rocket-silo']['rocket-silo']

    if rocket_silo then
        rocket_silo.to_be_inserted_to_rocket_inventory_size = math.max(
            40,
            rocket_silo.to_be_inserted_to_rocket_inventory_size
            or 0
        )
    end
end

-- GM-SAP C 1 BASE ENTITY
if data.raw['rocket-silo-rocket'] then
    local rocket = data.raw['rocket-silo-rocket']['rocket-silo-rocket']

    if rocket then
        rocket.inventory_size = math.max(
            40,
            rocket.inventory_size
            or 0
        )
    end
end

-- GM-SAP C 1 SPACE_AGE ENTITY
if data.raw['space-platform-hub'] then
    local hub = data.raw['space-platform-hub']['space-platform-hub']

    if hub then
        hub.platform_repair_speed_modifier = math.max(
            2,
            hub.platform_repair_speed_modifier
            or 0
        )
        hub.inventory_size = math.max(
            119,
            hub.inventory_size
            or 0
        )
    end
end

-- GM-SAP C 1 SPACE_AGE TILE
local foundation_tile = data.raw.tile['space-platform-foundation']

if foundation_tile then
    foundation_tile.max_health = (foundation_tile.max_health or 0) * 2
end

-- GM-SAP C 1 SPACE_AGE ITEM
local foundation_item = data.raw.item['space-platform-foundation']

if foundation_item then
    foundation_item.stack_size = math.max(
        100,
        foundation_item.stack_size
        or 0
    )
end

-- GM-SAP A 1 BASE RESEARCH
data:extend({{
    type = 'technology',
    name = 'cargo-landing-pad',
    prerequisites = {
        'space-science-pack'
    },
    effects = {
        {type = 'cargo-landing-pad-count', modifier = 1}
    },
    unit = {
        count_formula = '1000 * L',
        time = 60,
        ingredients = {
            {'automation-science-pack', 1},
            {'logistic-science-pack', 1},
            {'military-science-pack', 1},
            {'chemical-science-pack', 1},
            {'production-science-pack', 1},
            {'utility-science-pack', 1},
            {'space-science-pack', 1}
        }
    },
    icons = util.technology_icon_constant_productivity('__base__/graphics/technology/rocket-silo.png'),
    order = 'a-i-a',
    max_level = 'infinite',
    upgrade = true,
    localised_name = {'entity-name.cargo-landing-pad'}
}})

-- GM-SAP A 1 SPACE_AGE RESEARCH
data:extend({{
    type = 'technology',
    name = 'landing-pad-unloading-bay',
    prerequisites = {
        'space-science-pack'
    },
    effects = {
        {type = 'max-cargo-bay-unloading-distance', modifier = 8}
    },
    unit = {
        count_formula = '1000 * L',
        time = 60,
        ingredients = {
            {'automation-science-pack', 1},
            {'logistic-science-pack', 1},
            {'military-science-pack', 1},
            {'chemical-science-pack', 1},
            {'production-science-pack', 1},
            {'utility-science-pack', 1},
            {'space-science-pack', 1}
        }
    },
    icons = util.technology_icon_constant_productivity('__space-age__/graphics/technology/cargo-unloading-bay.png'),
    order = 'a-i-a',
    max_level = 'infinite',
    upgrade = true,
    localised_name = {'entity-name.landing-pad-unloading-bay'}
}})

-- GM C 3 SPACE_AGE ENTITY
if data.raw['assembling-machine'] then
    local electromagnetic_plant = data.raw['assembling-machine']['electromagnetic-plant']

    if electromagnetic_plant then
        local cct = {}
        local cc = {}

        for _, c in pairs({'assembling-machine-3', 'electromagnetic-plant'}) do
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

        electromagnetic_plant.crafting_categories = cc
    end

    local foundry = data.raw['assembling-machine']['foundry']

    if foundry then
        local cct = {}
        local cc = {}

        if data.raw['furnace'] then
            local electric_furnace = data.raw['furnace']['electric-furnace']

            if electric_furnace and electric_furnace.crafting_categories then
                for _, v in pairs(electric_furnace.crafting_categories) do
                    cct[v] = true
                    table.insert(
                        cc,
                        v
                    )
                end
            end
        end

        if foundry.crafting_categories then
            for _, v in pairs(foundry.crafting_categories) do
                if not cct[v] then
                    cct[v] = true
                    table.insert(
                        cc,
                        v
                    )
                end
            end
        end

        foundry.crafting_categories = cc
    end

    local cryogenic_plant = data.raw['assembling-machine']['cryogenic-plant']

    if cryogenic_plant then
        local cct = {}
        local cc = {}

        for _, c in pairs({'oil-refinery', 'chemical-plant', 'cryogenic-plant'}) do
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

        cryogenic_plant.crafting_categories = cc
    end
end

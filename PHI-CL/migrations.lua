local mbe = require('data.b.mbe-c')
local mbm = require('data.b.mbm-c')
local mbq = require('data.b.mbq-c')

for _, force in pairs(game.forces) do
    local technologies = force.technologies
    local recipes = force.recipes

    for _, v in pairs(mbe) do
        v.mod = v.mod
        or 'base'

        if v.mod and mods[v.mod] and v.max >= (v.min or 2) then
            v.tech = v.tech
            or 'compound-energy'

            if (v.tech == 'compound-energy') then
                for j=v.min, v.max, 1 do
                    local vn = (v.ref_name
                    or v.name) ..
                    '-' .. j
                    local technology = technologies['compound-energy-' .. j]
                    local recipe = recipes[vn]

                    if (not technology or technology.researched) and recipe then
                        recipe.enabled = true
                        recipe.reload()
                    end
                end

            else
                local technology = technologies[v.tech]

                if not technology or technology.researched then
                    for j=v.min, v.max, 1 do
                        local vn = (v.ref_name or v.name) .. '-' .. j
                        local recipe = recipes[vn]

                        if recipe then
                            recipe.enabled = true
                            recipe.reload()
                        end
                    end
                end
            end
        end
    end

    for _, v in pairs(mbm) do
        v.mod = v.mod
        or 'base'

        if v.mod and mods[v.mod] and v.max >= (v.min or 2) then
            local technology = technologies[v.tech]

            if not technology or technology.researched then
                for j=v.min, v.max, 1 do
                    local vn = (v.ref_name
                    or v.name) ..
                    '-' ..
                    j
                    local recipe = recipes[vn]

                    if recipe then
                        recipe.enabled = true
                        recipe.reload()
                    end
                end
            end
        end
    end

    for _, v in pairs(mbq) do
        v.mod = v.mod
        or 'base'

        if v.mod and mods[v.mod] and v.max >= (v.min or 2) then
            v.category = 'equipment'
            local technology = technologies[v.tech]

            if not technology or technology.researched then
                for j=v.min, v.max, 1 do
                    local vn = (v.ref_name
                    or v.name) ..
                    '-' ..
                    j ..
                    '-equipment'
                    local recipe = recipes[vn]

                    if recipe then
                        recipe.enabled = true
                        recipe.reload()
                    end
                end
            end
        end
    end

    if settings.startup['PHI-MB-EQUIPMENT-ARMOR'].value then
        local power_armor = technologies['power-armor-mk2']
        local power_armor_recipe = recipes['power-armor-mk3']

        if power_armor and power_armor.researched and power_armor_recipe then
            power_armor_recipe.enabled = true
            power_armor_recipe.reload()
        end

        local mech_armor = technologies['mech-armor']
        local mech_armor_recipe = recipes['mech-armor-mk2']

        if mech_armor and mech_armor.researched and mech_armor_recipe then
            mech_armor_recipe.enabled = true
            mech_armor_recipe.reload()
        end
    end

    if (settings.startup['PHI-MI'].value and settings.startup['PHI-MI-GENERIC'].value) or (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value ~= '') then
        local steel_processing = technologies['steel-processing']
        local trash_chest = recipes['trash-chest']

        if steel_processing and steel_processing.researched and trash_chest then
            trash_chest.enabled = true
            trash_chest.reload()
        end

        local automation = technologies['automation']
        local trash_pipe = recipes['trash-pipe']

        if automation and automation.researched and trash_pipe then
            trash_pipe.enabled = true
            trash_pipe.reload()
        end

        local heating_tower = technologies['heating-tower']
        local electric_heating_tower = recipes['electric-heating-tower']

        if heating_tower and heating_tower.researched and electric_heating_tower then
            electric_heating_tower.enabled = true
            electric_heating_tower.reload()
        end

        local rocket_silo = technologies['rocket-silo']
        local proxy_cargo_landing_chest = recipes['proxy-cargo-landing-chest']

        if rocket_silo and rocket_silo.researched and proxy_cargo_landing_chest then
            proxy_cargo_landing_chest.enabled = true
            proxy_cargo_landing_chest.reload()
        end

        for _, v in pairs({{'logistics', 'loader'}, {'logistics-2', 'fast-loader'}, {'logistics-3', 'express-loader'}, {'turbo-transport-belt', 'turbo-loader'}}) do
            local technology = technologies[v[1]]
            local recipe = recipes[v[2]]

            if technology and technology.researched and recipe then
                recipe.enabled = true
                recipe.reload()
            end
        end
    end

    if settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value == 'VP' then
        local space_science_pack = technologies['space-science-pack']
        local satellite = recipes['satellite']

        if space_science_pack and space_science_pack.researched and satellite then
            satellite.enabled = true
            satellite.reload()
        end
    end
end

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
                    local vn = (v.ref_name or v.name) .. '-' .. j
                    local technology = technologies['compound-energy-' .. j]

                    if (not technology or technology.researched) and recipes[vn] then
                        recipes[vn].enabled = true
                        recipes[vn].reload()
                    end
                end

            else
                local technology = technologies[v.tech]

                if not technology or technology.researched then
                    for j=v.min, v.max, 1 do
                        local vn = (v.ref_name or v.name) .. '-' .. j

                        if recipes[vn] then
                            recipes[vn].enabled = true
                            recipes[vn].reload()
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
                    local vn = (v.ref_name or v.name) .. '-' .. j

                    if recipes[vn] then
                        recipes[vn].enabled = true
                        recipes[vn].reload()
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
                    local vn = (v.ref_name or v.name) .. '-' .. j .. '-equipment'

                    if recipes[vn] then
                        recipes[vn].enabled = true
                        recipes[vn].reload()
                    end
                end
            end
        end
    end

    if settings.startup['PHI-MB-EQUIPMENT-ARMOR'].value then
        local power_armor = technologies['power-armor-mk2']
        local mech_armor = technologies['mech-armor']

        if power_armor and power_armor.researched and recipes['power-armor-mk3'] then
            recipes['power-armor-mk3'].enabled = true
            recipes['power-armor-mk3'].reload()
        end

        if mech_armor and mech_armor.researched and recipes['mech-armor-mk2'] then
            recipes['mech-armor-mk2'].enabled = true
            recipes['mech-armor-mk2'].reload()
        end
    end

    if (settings.startup['PHI-MI'].value and settings.startup['PHI-MI-GENERIC'].value) or (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value ~= '') then
        local steel_processing = technologies['steel-processing']
        local automation = technologies['automation']
        local heating_tower = technologies['heating-tower']
        local rocket_silo = technologies['rocket-silo']

        if steel_processing and steel_processing.researched and recipes['trash-chest'] then
            recipes['trash-chest'].enabled = true
            recipes['trash-chest'].reload()
        end

        if automation and automation.researched and recipes['trash-pipe'] then
            recipes['trash-pipe'].enabled = true
            recipes['trash-pipe'].reload()
        end

        if heating_tower and heating_tower.researched and recipes['electric-heating-tower'] then
            recipes['electric-heating-tower'].enabled = true
            recipes['electric-heating-tower'].reload()
        end

        if rocket_silo and rocket_silo.researched and recipes['proxy-cargo-landing-chest'] then
            recipes['proxy-cargo-landing-chest'].enabled = true
            recipes['proxy-cargo-landing-chest'].reload()
        end

        for _, v in pairs({{'logistics', 'loader'}, {'logistics-2', 'fast-loader'}, {'logistics-3', 'express-loader'}, {'turbo-transport-belt', 'turbo-loader'}}) do
            local technology = technologies[v[1]]

            if technology and technology.researched and recipes[v[2]] then
                recipes[v[2]].enabled = true
                recipes[v[2]].reload()
            end
        end
    end

    if settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value == 'VP' then
        local space_science_pack = technologies['space-science-pack']

        if space_science_pack and space_science_pack.researched and recipes['satellite'] then
            recipes['satellite'].enabled = true
            recipes['satellite'].reload()
        end
    end
end

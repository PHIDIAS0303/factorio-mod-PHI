local main = {}

function main.build(event)
    if not event.entity then return end
    if not event.entity.valid then return end

    local entity = event.entity
    local surface = entity.surface

    if entity.type == 'proxy-container' and entity.name == 'proxy-cargo-landing-chest' then
        if not prototypes.entity['cargo-landing-pad'] then return end

        local ec = surface.find_entities_filtered{
            type = 'cargo-landing-pad',
            name = 'cargo-landing-pad'
        }

        if not ec then return end

        entity.proxy_target_entity = ec[1]
        entity.proxy_target_inventory = defines.inventory.cargo_landing_pad_main

    elseif entity.type == 'cargo-landing-pad' and entity.name == 'cargo-landing-pad' then
        if not prototypes.entity['proxy-cargo-landing-chest'] then return end

        local ec = surface.find_entities_filtered{
            type = 'cargo-landing-pad',
            name = 'cargo-landing-pad'
        }

        if ec and #ec > 1 then return end

        local ep = surface.find_entities_filtered{
            type = 'proxy-container',
            name = 'proxy-cargo-landing-chest'
        }

        if not ep then return end

        for _, v in pairs(ep) do
            v.proxy_target_entity = ec[1]
            v.proxy_target_inventory = defines.inventory.cargo_landing_pad_main
        end
    end
end

return main

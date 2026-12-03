local main = {}
local chest_filter = {}
local hide = {
    ['parameters'] = true,
    ['spawnables'] = true,
}

do
    for _, q in pairs(prototypes.quality) do
        chest_filter[q.name] = {}
    end

    local j = 1

    for _, i in pairs(prototypes.item) do
        if not (i.hidden or (i.subgroup and i.subgroup.name and hide[i.subgroup.name])) then
            for _, q in pairs(prototypes.quality) do
                table.insert(
                    chest_filter[q.name],
                    {
                        index = j,
                        name = i.name,
                        quality = q.name,
                        mode = 'exactly',
                        count = i.stack_size
                    }
                )
            end

            j = j + 1
        end
    end
end

function main.build(event)
    if not event.entity then return end
    if not event.entity.valid then return end

    local entity = event.entity
    local quality = entity.quality

    if entity.type == 'infinity-container' and entity.name == 'super-infinity-chest' then
        entity.remove_unfiltered_items = true
        entity.infinity_container_filters = chest_filter[quality.name]
        entity.get_inventory(defines.inventory.chest).set_bar()

    elseif entity.type == 'infinity-cargo-wagon' and entity.name == 'super-infinity-cargo-wagon' then
        entity.remove_unfiltered_items = true
        entity.infinity_container_filters = chest_filter[quality.name]
        entity.get_inventory(defines.inventory.cargo_wagon).set_bar()
    end
end

return main

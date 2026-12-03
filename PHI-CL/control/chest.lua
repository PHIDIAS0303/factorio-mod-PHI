local main = {}

function main.build(event)
    if not event.entity then return end
    if not event.entity.valid then return end

    local entity = event.entity
    local prototype = entity.prototype

    if entity.type ~= 'logistic-container' or not prototype or not prototype.logistic_mode or prototype.logistic_mode ~= 'storage' then return end

    local inventory = entity.get_inventory(defines.inventory.chest)

    if not inventory then return end

    local contents = inventory.get_contents()

    if not contents or #contents ~= 1 or not contents[1].name then return end

    entity.storage_filter = {
        name = contents[1].name,
        quality = contents[1].quality
        or 'normal'
    }
end

return main

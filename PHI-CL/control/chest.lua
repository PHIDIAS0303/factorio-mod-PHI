local main = {}

--- @param entity LuaEntity
function main.build(entity)
    local prototype = entity.prototype
    local logistic_mode = prototype and prototype.logistic_mode

    if entity.type ~= 'logistic-container' or logistic_mode ~= 'storage' then return end

    local inventory = entity.get_inventory(defines.inventory.chest)

    if not inventory then return end

    local contents = inventory.get_contents()

    if not contents or #contents ~= 1 then return end

    local item = contents[1]

    if not item or not item.name then return end

    entity.storage_filter = {
        name = item.name,
        quality = item.quality or 'normal'
    }
end

return main

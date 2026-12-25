
local main = {}

local rail_support_pole = {
    'rail-support-pole-electric',
    'rail-support-pole-lightning'
}

--- @param entity LuaEntity
function main.build(entity)
    if entity.type ~= 'rail-support' then return end

    local surface = entity.surface
    local position = entity.position
    local quality = entity.quality

    for _, v in pairs(rail_support_pole) do
        if prototypes.entity[v] then
            local p = surface.create_entity{
                name = v,
                position = {
                    position.x,
                    position.y
                },
                force = 'neutral',
                quality = quality.name
            }

            p.destructible = false
        end
    end
end

--- @param entity LuaEntity
function main.destroy(entity)
    if entity.type ~= 'rail-support' then return end

    local surface = entity.surface
    local position = entity.position
    local quality = entity.quality

    for _, v in pairs(rail_support_pole) do
        if prototypes.entity[v] then
            local p = surface.find_entity(
                {
                    name = v,
                    force = 'neutral',
                    quality = quality.name
                },
                {
                    position.x,
                    position.y
                }
            )

            if p and p.valid then
                p.destroy()
            end
        end
    end
end

return main

local rail_support_pole = {
    'rail-support-pole-electric',
    'rail-support-pole-lightning'
}

local main = {}

function main.build(event)
    if not event.entity then return end
    if not event.entity.valid then return end

    local entity = event.entity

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

function main.destroy(event)
    if not event.entity then return end
    if not event.entity.valid then return end

    local entity = event.entity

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

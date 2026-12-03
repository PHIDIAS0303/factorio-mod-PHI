local main = {}

function main.build(event)
    if not event.entity then return end
    if not event.entity.valid then return end

    local entity = event.entity

    if entity.type == 'infinity-container' and entity.name == 'trash-chest' then
        entity.remove_unfiltered_items = true

    elseif entity.type == 'infinity-pipe' and entity.name == 'trash-pipe' then
        entity.set_infinity_pipe_filter(nil)
    end
end

return main

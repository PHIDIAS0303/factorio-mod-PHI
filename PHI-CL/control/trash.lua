local main = {}

function main.build(event)

    local entity = event.entity

    if not entity or not entity.valid then return end

    if entity.type == 'infinity-container' and entity.name == 'trash-chest' then
        entity.remove_unfiltered_items = true

    elseif entity.type == 'infinity-pipe' and entity.name == 'trash-pipe' then
        entity.set_infinity_pipe_filter(nil)
    end
end

return main

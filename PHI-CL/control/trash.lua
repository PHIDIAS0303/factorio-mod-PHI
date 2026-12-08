local main = {}

--- @param entity LuaEntity
function main.build(entity)
    if entity.type == 'infinity-container' and entity.name == 'trash-chest' then
        entity.remove_unfiltered_items = true

    elseif entity.type == 'infinity-pipe' and entity.name == 'trash-pipe' then
        entity.set_infinity_pipe_filter(nil)
    end
end

return main

local main = {}

--- @param event EventData.on_player_cheat_mode_enabled
function main.recipe_hidden(event)
    local player = game.players[event.player_index]
    local status = player.cheat_mode
    local recipes = player.force.recipes

    for _, v in pairs(prototypes.fluid) do
        local fn = 'super-pump-' .. v.name

        if recipes[fn] then
            recipes[fn].enabled = status
        end
    end
end

return main

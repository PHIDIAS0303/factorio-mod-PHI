local main = {}

--- @param event EventData.on_lua_shortcut
function main.toggle(event)
    if event.prototype_name ~= 'phi-cl-toggle-editor' then return end

    game.players[event.player_index].toggle_map_editor()
end

--- @param event EventData.on_player_toggled_map_editor
function main.toggle_editor(event)
    local player = game.players[event.player_index]
    player.set_shortcut_toggled(
        'phi-cl-toggle-editor',
        player.physical_controller_type == defines.controllers.editor
    )
    game.tick_paused = false
end

--- @param player LuaPlayer
function main.available(player)
    player.set_shortcut_available(
        'phi-cl-toggle-editor',
        player.admin
        and (
            player.permission_group
            and player.permission_group.allows_action(defines.input_action.toggle_map_editor)
        )
        or false
    )
end

return main

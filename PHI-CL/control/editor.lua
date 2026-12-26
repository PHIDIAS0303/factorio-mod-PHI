local main = {}
local toggle_shortcut = 'phi-cl-toggle-editor'

function main.create()
    local preset = prototypes.map_gen_preset['empty-world']

    if not preset then return end

    game.create_surface(
        'phi_cl',
        preset.basic_settings
    )
end

--- @param event EventData.on_lua_shortcut
function main.toggle(event)
    if event.prototype_name ~= toggle_shortcut then return end

    local player = game.players[event.player_index]

    player.toggle_map_editor()
end

--- @param event EventData.on_player_toggled_map_editor
function main.toggle_editor(event)
    local player = game.players[event.player_index]
    player.set_shortcut_toggled(
        toggle_shortcut,
        player.physical_controller_type == defines.controllers.editor
    )
    game.tick_paused = false
end

--- @param player LuaPlayer
function main.available(player)
    player.set_shortcut_available(
        toggle_shortcut,
        player.admin
        and (
            player.permission_group
            and player.permission_group.allows_action(defines.input_action.toggle_map_editor)
        )
        or false
    )
end

return main

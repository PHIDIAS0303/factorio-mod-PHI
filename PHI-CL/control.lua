local cargo_landing = require('control/cargo-landing')
local chest = require('control/chest')
local editor = require('control/editor')
local infinity = require('control/infinity')
local inserter = require('control/inserter')
local pump = require('control/pump')
local rail_support = require('control/rail-support')
local trash = require('control/trash')

local function entity_build(event)
    cargo_landing.build(event)
    chest.build(event)
    infinity.build(event)
    rail_support.build(event)
    trash.build(event)
end

local function entity_destroy(event)
    rail_support.destroy(event)
end

local e = defines.events

if (settings.startup['PHI-MI'].value and settings.startup['PHI-MI-GENERIC'].value) or (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value ~= '') then
    script.on_event(
        {
            e.on_player_cheat_mode_enabled,
            e.on_player_cheat_mode_disabled
        },
        pump.recipe_hidden
    )
end

local function gui_create(player)
    for _, v in pairs({'phi_cl_inserter'}) do
        if player.gui.relative[v] then
            player.gui.relative[v].destroy()
        end
    end

    inserter.create(
        player
    )
end

local function gui_update(player, entity)
    inserter.update(
        player,
        entity
    )
end

script.on_init(function()
    if (settings.startup['PHI-MI'].value and settings.startup['PHI-MI-GENERIC'].value) or (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value ~= '') then
        for _, player in pairs(game.players) do
            gui_create(
                player
            )
        end
    end
end)

script.on_configuration_changed(function()
    if (settings.startup['PHI-MI'].value and settings.startup['PHI-MI-GENERIC'].value) or (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value ~= '') then
        for _, player in pairs(game.players) do
            gui_create(
                player
            )

            local opened = player.opened

            if opened and opened.valid and opened.object_name == 'LuaEntity' then
                gui_update(
                    player,
                    opened.entity
                )
            end
        end
    end
end)

script.on_event(
    e.on_player_created,
    function(event)
        local player = game.players[event.player_index]

        if (settings.startup['PHI-MI'].value and settings.startup['PHI-MI-GENERIC'].value) or (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value ~= '') then
            gui_create(
                player
            )
        end

        if settings.startup['PHI-CT'].value then
            editor.available(
                player
            )
        end
    end
)

if (settings.startup['PHI-MI'].value and settings.startup['PHI-MI-GENERIC'].value) or (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value ~= '') then
    script.on_event(
        {
            e.on_gui_opened,
            e.on_player_rotated_entity,
            e.on_player_flipped_entity
        },
        function(event)
            local player = game.players[event.player_index]

            if not player then return end

            local entity = event.entity
            local opened = player.opened

            if not entity or not opened or opened ~= entity then return end

            gui_update(
                player,
                entity
            )
        end
    )

    script.on_event(
        {
            e.on_built_entity,
            e.on_robot_built_entity,
            e.on_space_platform_built_entity,
            e.script_raised_built,
            e.script_raised_revive
        },
        entity_build
    )

    script.on_event(
        e.on_entity_cloned,
        function(event)
            entity_build(
                {
                    entity = event.destination
                }
            )
        end
    )

    script.on_event(
        {
            e.on_entity_died,
            e.on_player_mined_entity,
            e.on_robot_pre_mined,
            e.script_raised_destroy
        },
        entity_destroy
    )
end

if settings.startup['PHI-CT'].value then
    script.on_event(
        e.on_lua_shortcut,
        editor.toggle
    )

    script.on_event(
        e.on_player_toggled_map_editor,
        editor.toggle_editor
    )

    script.on_event(
        {
            e.on_player_promoted,
            e.on_player_demoted,
        },
        function(event)
            editor.available(
                game.players[event.player_index]
            )
        end
    )

    script.on_event(
        e.on_permission_group_edited,
        function(event)
            local type = event.type

            if type == 'add-player' or type == 'add-player' then
                local other_player_index = event.other_player_index

                if not other_player_index then return end

                editor.available(
                    game.players[other_player_index]
                )
                return
            end

            for _, p in pairs(game.players) do
                editor.available(p)
            end
        end
    )
end

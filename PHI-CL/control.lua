local cargo_landing = require('control/cargo-landing')
local chest = require('control/chest')
local editor = require('control/editor')
local fluid_wagon = require('control/fluid-wagon')
local infinity = require('control/infinity')
local inserter = require('control/inserter')
local pump = require('control/pump')
local rail_support = require('control/rail-support')
local world = require('control/world')
local trash = require('control/trash')
local valve = require('control/valve')

local e = defines.events

--- @param entity LuaEntity
local function entity_build(entity)
    if not entity or not entity.valid then return end

    cargo_landing.build(entity)
    chest.build(entity)
    infinity.build(entity)
    rail_support.build(entity)
    trash.build(entity)
end

--- @param entity LuaEntity
local function entity_destroy(entity)
    if not entity or not entity.valid then return end

    rail_support.destroy(entity)
end

--- @param player LuaPlayer
local function gui_create(player)
    inserter.create(
        player
    )
end

--- @param player LuaPlayer
--- @param entity LuaEntity
local function gui_update(player, entity)
    inserter.update(
        player,
        entity
    )

    fluid_wagon.update(
        player,
        entity
    )

    valve.update(
        player,
        entity
    )
end

--- @param element LuaGuiElement
local function gui_close(element)
    fluid_wagon.close(
        element
    )

    valve.close(
        element
    )
end

--- @param player LuaPlayer
--- @param element LuaGuiElement
local function gui_click(player, element)
    fluid_wagon.click(
        player,
        element
    )

    valve.click(
        player,
        element
    )
end

local generic_enabled = (settings.startup['PHI-MI'].value and settings.startup['PHI-MI-GENERIC'].value)
or (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value ~= '')

script.on_init(function()
    if generic_enabled then
        for _, player in pairs(game.players) do
            gui_create(
                player
            )
        end
    end

    if settings.startup['PHI-CT'].value then
        editor.create()
    end
end)

if generic_enabled then
    script.on_init(function()
        for _, player in pairs(game.players) do
            gui_create(
                player
            )
        end

        world.create()
    end)

    script.on_configuration_changed(function()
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
    end)

    script.on_event(
        {
            e.on_player_cheat_mode_enabled,
            e.on_player_cheat_mode_disabled
        },
        pump.recipe_hidden
    )

    script.on_event(
        {
            e.on_gui_opened,
            e.on_player_rotated_entity,
            e.on_player_flipped_entity
        },
        --- @param event EventData.on_gui_opened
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
        e.on_gui_closed,
        --- @param event EventData.on_gui_closed
        function(event)
            gui_close(event.element)
        end
    )

    script.on_event(
        e.on_gui_click,
        --- @param event EventData.on_gui_click
        function(event)
            local player = game.get_player(event.player_index)

            if not player then return end

            gui_click(player, event.element)
        end
    )

    script.on_event(
        {
            e.on_built_entity,
            e.on_robot_built_entity,
            e.on_space_platform_built_entity,
            e.script_raised_built,
            e.script_raised_revive,
        },
        --- @param event EventData.on_built_entity
        function(event)
            entity_build(event.entity)
        end
    )

    script.on_event(
        e.on_entity_cloned,
        --- @param event EventData.on_entity_cloned
        function(event)
            entity_build(event.destination)
        end
    )

    script.on_event(
        {
            e.on_entity_died,
            e.on_player_mined_entity,
            e.on_robot_pre_mined,
            e.script_raised_destroy,
            e.on_space_platform_mined_entity,
        },
        --- @param event EventData.on_entity_died
        function(event)
            entity_destroy(event.entity)
        end
    )

    script.on_event(
        'open-valve',
        function(event)
            local player = game.get_player(event.player_index)

            if not player then return end

            valve.update(player, player.selected)
        end
    )

    script.on_event(
        'open-fluid-wagon',
        function(event)
            local player = game.get_player(event.player_index)

            if not player then return end

            fluid_wagon.update(player, player.selected)
        end
    )
end

script.on_event(
    e.on_player_created,
    function(event)
        local player = game.players[event.player_index]

        if generic_enabled then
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
        --- @param event EventData.on_player_promoted
        function(event)
            editor.available(
                game.players[event.player_index]
            )
        end
    )

    script.on_event(
        e.on_permission_group_edited,
        function(event)
            local event_type = event.type

            if event_type == 'add-player' or event_type == 'add-player' then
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

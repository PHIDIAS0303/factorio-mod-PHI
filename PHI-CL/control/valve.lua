local main = {}

--- @param player LuaPlayer
--- @param entity LuaEntity
function main.update(player, entity)
    if not entity or not entity.valid then return end
    if entity.type ~= 'valve' then return end
    if entity.name == 'one-way-valve' then return end

    local frame = player.gui.screen.phi_cl_valve

    if frame then frame.destroy() end

    frame = player.gui.screen.add(
        {
            type = 'frame',
            name = 'phi_cl_valve',
            direction = 'vertical',
        }
    )

    frame.style.minimal_width = 448

    local header = frame.add{
        type = 'flow',
        name = 'phi_cl_fluid_valve_header',
    }

    local label = header.add{
        type = 'label',
        name = 'phi_cl_fluid_valve_header_label',
        caption = entity.localised_name,
        style = 'frame_title'
    }

    label.style.top_margin = -3
    label.style.bottom_padding = 3

    local filler = header.add{
        type = 'empty-widget',
        name = 'phi_cl_fluid_valve_header_filler',
        style = 'draggable_space_header',
    }

    filler.drag_target = frame
    filler.style.horizontally_stretchable = true
    filler.style.vertically_stretchable = true
    filler.style.left_margin = 4
    filler.style.natural_height = 24
    filler.style.height = 24

    local button_flow = header.add{
        type = 'flow',
        name = 'phi_cl_fluid_valve_header_flow',
    }

    button_flow.style.padding = 0

    header.add{
        type = 'sprite-button',
        name = 'phi_cl_valve_close',
        sprite = 'utility/close',
        style = 'frame_action_button',
    }

    local inner = frame.add{
        type = 'frame',
        name = 'phi_cl_fluid_valve_inner',
        style = 'inside_shallow_frame_with_padding',
        direction = 'vertical',
    }

    local entity_preview_frame = inner.add{
        type = 'frame',
        name = 'phi_cl_fluid_valve_entity_preview_frame',
        style = 'deep_frame_in_shallow_frame',
    }

    local entity_preview = entity_preview_frame.add{
        type = 'entity-preview',
        name = 'phi_cl_fluid_valve_entity_preview',
        style = 'wide_entity_button',
    }

    entity_preview.entity = entity

    local threshold = inner.add{
        type = 'label',
        name = 'phi_cl_fluid_valve_threshold',
        caption = {'', {'description.threshold'}, ':'}
    }

    threshold.style.font = 'default-semibold'
    threshold.style.top_margin = 5
    threshold.style.bottom_margin = 5

    local gui_table = inner.add{
        type = 'table',
        name = 'phi_cl_fluid_valve_entity_table',
        column_count = 7,
    }

    local entity_label = gui_table.add{
        type = 'label',
        name = 'phi_cl_fluid_valve_entity_label',
        caption = string.format(
            '%.0f',
            (
                entity.valve_threshold_override
                or entity.prototype.valve_threshold
                or 0.5
            ) * 100
        ) .. ' %',
    }

    entity_label.style.font = 'default-semibold'
    entity_label.style.left_margin = 4
    entity_label.style.right_margin = 8
    entity_label.style.minimal_width = 36

    local empty_pusher = gui_table.add{
        type = 'empty-widget',
        name = 'phi_cl_fluid_valve_empty_pusher',
    }

    empty_pusher.style.horizontally_stretchable = true

    gui_table.add{
        type = 'sprite-button',
        name = 'phi_cl_valve_min',
        tooltip = '5%',
        sprite = 'utility/controller_joycon_dpleft',
        style = 'frame_action_button',
    }

    gui_table.add{
        type = 'sprite-button',
        name = 'phi_cl_valve_down',
        tooltip = '-5%',
        sprite = 'utility/controller_joycon_back',
        style = 'frame_action_button',
    }

    gui_table.add{
        type = 'sprite-button',
        name = 'phi_cl_valve_base',
        tooltip = tostring(entity.prototype.valve_threshold or 0.5),
        sprite = 'utility/controller_joycon_dpup',
        style = 'frame_action_button',
    }

    gui_table.add{
        type = 'sprite-button',
        name = 'phi_cl_valve_up',
        tooltip = '+5%',
        sprite = 'utility/controller_joycon_start',
        style = 'frame_action_button',
    }

    gui_table.add{
        type = 'sprite-button',
        name = 'phi_cl_valve_max',
        tooltip = '95%',
        sprite = 'utility/controller_joycon_dpright',
        style = 'frame_action_button',
    }

    player.opened = frame
    frame.force_auto_center()
end

--- @param element LuaGuiElement
function main.close(element)
    if not element or not element.valid then return end
    if element.name ~= 'phi_cl_valve' then return end

    element.destroy()
end

--- @param player LuaPlayer
--- @param element LuaGuiElement
function main.click(player, element)
    if not element or not element.valid then return end

    if element.name == 'phi_cl_valve_close' then
        player.gui.screen.phi_cl_valve.destroy()
        return
    end

    if element.name ~= 'phi_cl_valve_down'
    and element.name ~= 'phi_cl_valve_up'
    and element.name ~= 'phi_cl_valve_min'
    and element.name ~= 'phi_cl_valve_max'
    and element.name ~= 'phi_cl_valve_base' then return end

    local entity = element.parent.parent.phi_cl_fluid_valve_entity_preview_frame.phi_cl_fluid_valve_entity_preview.entity --[[@as LuaEntity]]

    if not entity or not entity.valid then return end

    local valve_threshold = entity.valve_threshold_override
    or entity.prototype.valve_threshold
    or 0.5

    if element.name == 'phi_cl_valve_min'
    or element.name == 'phi_cl_valve_max' then
        valve_threshold = element.name == 'phi_cl_valve_min'
        and 0.05
        or 0.95

    elseif element.name == 'phi_cl_valve_base' then
        valve_threshold = entity.prototype.valve_threshold
        or 0.5

    else
        valve_threshold = element.name == 'phi_cl_valve_down'
        and math.max(0.05, valve_threshold - 0.05)
        or math.min(0.95, valve_threshold + 0.05)
    end

    entity.valve_threshold_override = valve_threshold
    element.parent.phi_cl_fluid_valve_entity_label.caption = tostring(
        string.format(
            '%.0f',
            valve_threshold * 100
        )
    ) .. ' %'
end

return main

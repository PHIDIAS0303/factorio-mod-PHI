local main = {}

--- @param player LuaPlayer
--- @param entity LuaEntity
function main.update(player, entity)
    if not entity or not entity.valid then return end
    if entity.type ~= 'fluid-wagon' then return end

    local frame = player.gui.screen.phi_cl_fluid_wagon

    if frame then frame.destroy() end

    frame = player.gui.screen.add(
        {
            type = 'frame',
            name = 'phi_cl_fluid_wagon',
            direction = 'vertical',
        }
    )

    frame.style.minimal_width = 448

    local header = frame.add{
        type = 'flow',
        name = 'phi_cl_fluid_wagon_header',
    }

    local label = header.add{
        type = 'label',
        name = 'phi_cl_fluid_wagon_header_label',
        caption = entity.localised_name,
        style = 'frame_title'
    }

    label.style.top_margin = -3
    label.style.bottom_padding = 3

    local filler = header.add{
        type = 'empty-widget',
        name = 'phi_cl_fluid_wagon_header_filler',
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
        name = 'phi_cl_fluid_wagon_header_flow',
    }

    button_flow.style.padding = 0

    header.add{
        type = 'sprite-button',
        name = 'phi_cl_fluid_wagon_close',
        sprite = 'utility/close',
        style = 'frame_action_button',
    }

    local inner = frame.add{
        type = 'frame',
        name = 'phi_cl_fluid_wagon_inner',
        style = 'inside_shallow_frame_with_padding',
        direction = 'vertical',
    }

    local entity_preview_frame = inner.add{
        type = 'frame',
        name = 'phi_cl_fluid_wagon_entity_preview_frame',
        style = 'deep_frame_in_shallow_frame',
    }

    local entity_preview = entity_preview_frame.add{
        type = 'entity-preview',
        name = 'phi_cl_fluid_wagon_entity_preview',
        style = 'wide_entity_button',
    }

    entity_preview.entity = entity

    local clear_label = inner.add{
        type = 'label',
        name = 'phi_cl_fluid_wagon_clear_label',
        caption = {'gui.clear'}
    }

    clear_label.style.font = 'default-semibold'
    clear_label.style.top_margin = 5
    clear_label.style.bottom_margin = 5

    local gui_table = inner.add{
        type = 'table',
        name = 'phi_cl_fluid_wagon_entity_table',
        column_count = 4,
    }

    local empty_label = gui_table.add{
        type = 'label',
        name = 'phi_cl_fluid_wagon_empty_label',
        caption = '',
    }

    empty_label.style.font = 'default-semibold'
    empty_label.style.left_margin = 4
    empty_label.style.right_margin = 8
    empty_label.style.minimal_width = 36

    local empty_pusher = gui_table.add{
        type = 'empty-widget',
        name = 'phi_cl_fluid_wagon_empty_pusher',
    }

    empty_pusher.style.horizontally_stretchable = true

    gui_table.add{
        type = 'sprite-button',
        name = 'phi_cl_fluid_wagon_flush',
        tooltip = {'gui-fluidbox.flush-this', {'gui-fluidbox.fluid'}, entity.localised_name},
        sprite = 'utility/trash',
        style = 'tool_button_flush_fluid',
    }

    gui_table.add{
        type = 'sprite-button',
        name = 'phi_cl_fluid_wagon_flush_all',
        tooltip = {'gui-fluidbox.flush-all-system'},
        sprite = 'utility/trash',
        style = 'tool_button_flush_fluid',
    }

    player.opened = frame
    frame.force_auto_center()
end

--- @param element LuaGuiElement
function main.close(element)
    if not element or not element.valid then return end
    if element.name ~= 'phi_cl_fluid_wagon' then return end

    element.destroy()
end

--- @param player LuaPlayer
--- @param element LuaGuiElement
function main.click(player, element)
    if not element or not element.valid then return end

    if element.name == 'phi_cl_fluid_wagon_close' then
        player.gui.screen.phi_cl_fluid_wagon.destroy()
        return
    end

    if element.name ~= 'phi_cl_fluid_wagon_flush'
    and element.name ~= 'phi_cl_fluid_wagon_flush_all' then return end

    local entity = element.parent.parent.phi_cl_fluid_wagon_entity_preview_frame.phi_cl_fluid_wagon_entity_preview.entity --[[@as LuaEntity]]

    if not entity or not entity.valid then return end

    if element.name == 'phi_cl_fluid_wagon_flush' then
        entity.clear_fluids()
        return
    end

    if entity.train and entity.train.fluid_wagons then
        for _, fw in pairs(entity.train.fluid_wagons) do
            fw.clear_fluids()
        end
    end
end

return main

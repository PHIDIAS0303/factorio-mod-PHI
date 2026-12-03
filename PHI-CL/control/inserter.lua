
local main = {}
local max = math.max
local min = math.min
local ceil = math.ceil
local huge = math.huge
local sqrt = math.sqrt

function main.create(player)
    local frame = player.gui.relative.add({type = 'frame', name = 'phi_cl_inserter', anchor = {gui = defines.relative_gui_type.inserter_gui, position = defines.relative_gui_position.right, type = 'inserter', ghost_mode = 'both'}})
    frame.add({type = 'label', name = 'inserter_throughput', caption = 0, style = 'heading_2_label'})
end

function main.update(player, entity)
    if not entity.valid or not entity.type then
        return
    end

    if entity.type ~= 'inserter' or (entity.type == 'entity-ghost' and entity.ghost_type ~= 'inserter') then
        return
    end

    player.gui.relative.phi_cl_inserter['inserter_throughput'].caption = string.format('%.2f', main.calc(entity))
end

function main.calc(entity)
    local prototype = entity.type == 'entity-ghost'
    and entity.ghost_prototype
    or entity.prototype

    local pickup_position = entity.pickup_position
    local drop_position = entity.drop_position
    local position = entity.position
    local quality = entity.quality
    local surface = entity.surface
    local force = entity.force

    local pickup_target = entity.pickup_target
    and entity.pickup_target
    or surface.find_entities_filtered{
        position = pickup_position,
        limit = 1
    }[1]

    local drop_target = entity.drop_target
    and entity.drop_target
    or surface.find_entities_filtered{
        position = drop_position,
        limit = 1
    }[1]

    local pickup_length = sqrt(
        (pickup_position.x - position.x) ^ 2 +
        (pickup_position.y - position.y) ^ 2
    )

    local drop_length = sqrt(
        (drop_position.x - position.x) ^ 2 +
        (drop_position.y - position.y) ^ 2
    )

    local stack_size = entity.inserter_stack_size_override == 0
    and (
        1 +
        prototype.inserter_stack_size_bonus +
        (
            prototype.bulk
            and force.bulk_inserter_capacity_bonus
            or force.inserter_stack_size_bonus
        )
    )
    or entity.inserter_stack_size_override

    local ticks_per_cycle = max(
        (
            2 *
            ceil(
                (
                    (
                        (
                            pickup_length > 0
                            and drop_length > 0
                        )
                        and math.acos(
                            max(
                                -1,
                                min(
                                    1,
                                    (
                                        (
                                            (pickup_position.x - position.x) *
                                            (drop_position.x - position.x) +
                                            (pickup_position.y - position.y) *
                                            (drop_position.y - position.y)
                                        ) /
                                        (
                                            pickup_length *
                                            drop_length
                                        )
                                    )
                                )
                            )
                        )
                        or 0
                    ) /
                    (
                        math.pi * 2
                    ) -
                    0.001
                ) /
                prototype.get_inserter_rotation_speed(
                    quality
                )
            )
        ),
        (
            2 *
            ceil(
                math.abs(
                    pickup_length - drop_length
                ) /
                prototype.get_inserter_extension_speed(
                    quality
                )
            )
        ),
        2
    )

    local pickup_belt_speed = pickup_target
    and (
        pickup_target.type == 'entity-ghost'
        and pickup_target.ghost_prototype.belt_speed
        or pickup_target.prototype.belt_speed
    )
    or nil

    local drop_belt_speed = drop_target
    and (
        drop_target.type == 'entity-ghost'
        and drop_target.ghost_prototype.belt_speed
        or drop_target.prototype.belt_speed
    )
    or nil

    local belt_stack_size_bonus = force.belt_stack_size_bonus
    or 1

    for _, belt_speed in ipairs({pickup_belt_speed, drop_belt_speed}) do
        if belt_speed and stack_size > 1 and stack_size > belt_stack_size_bonus then
            ticks_per_cycle = ticks_per_cycle +
            ceil(
                ceil(
                    (
                        stack_size -
                        belt_stack_size_bonus
                    ) /
                    belt_stack_size_bonus
                ) *
                0.25 /
                belt_speed
            )
        end
    end

    return min(
        stack_size,
        drop_belt_speed
        and drop_belt_speed *
        ticks_per_cycle *
        4
        or huge,
        pickup_belt_speed
        and pickup_belt_speed *
        ticks_per_cycle *
        8
        or huge
    ) *
    60 /
    ticks_per_cycle
end

return main

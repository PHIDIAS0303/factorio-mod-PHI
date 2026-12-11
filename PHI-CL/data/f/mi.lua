local items = require('mi-c')

if not settings.startup['PHI-MI'].value then return end

function status_number_position(entity)
    local box = entity.selection_box or entity.collision_box

    if not box then return end

    if not box.left_top and not box.right_bottom and type(box[1]) == 'table' and type(box[2]) == 'table' then
        box = {
            left_top = {x = box[1][1], y = box[1][2]},
            right_bottom = {x = box[2][1], y = box[2][2]}
        }
    end

    local lt = box.left_top
    local rb = box.right_bottom
    local w = rb.x - lt.x
    local h = rb.y - lt.y
    local cx = (lt.x + rb.x) / 2
    local cy = (lt.y + rb.y) / 2

    local positions = {
        [1] = {
            x = cx - 0.2 * w,
            y = cy + h / 2 - 0.25
        },
        [2] = {
            x = cx - 0.2 * h,
            y = cy + w / 2 - 0.25
        }
    }

    return positions
end

function status_apply(entity_graphic, positions)
    if not positions then return end

    entity_graphic.status_colors = items['status']

    if not entity_graphic.working_visualisations then
        entity_graphic.working_visualisations = {}
    end

    local working_visualisations = entity_graphic.working_visualisations

    working_visualisations[#working_visualisations + 1] = {
        always_draw = true,
        apply_tint = 'status',
        render_layer = 'light-effect',
        animation = {
            filename = '__base__/graphics/icons/signal/signal_white.png',
            flags = {
                'icon'
            },
            size = 64,
            scale = 0.15,
            line_length = 1,
            frame_count = 1,
            animation_speed = 1,
            draw_as_glow = true
        },
        north_position = positions[1],
        east_position = positions[2],
        south_position = positions[1],
        west_position = positions[2],
    }
end

function status(entity)
    if entity.bottleneck_ignore or items['status_ignore'][entity.name] then return end

    local pos = status_number_position(entity)

    for _, a in pairs({'graphics_set', 'wet_mining_graphics_set', 'graphics_set_flipped'}) do
        local graphic = entity[a]

        if graphic then
            status_apply(
                graphic,
                pos
            )
        end
    end
end

-- MI C 10 BASE ENTITY
-- MI C 1 RECYCLER ENTITY
-- MI C 9 SPACE_AGE ENTITY
if settings.startup['PHI-MI-STATUS'].value and items['status'] and items['status_ignore'] then
    for _, c in pairs({'assembling-machine', 'furnace', 'mining-drill', 'thruster', 'agricultural-tower'}) do
        local prototypes = data.raw[c]

        if prototypes then
            for _, v in pairs(prototypes) do
                status(v)
            end
        end
    end
end

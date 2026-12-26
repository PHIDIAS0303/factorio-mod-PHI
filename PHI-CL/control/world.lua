local main = {}

function main.create()
    local preset = prototypes.map_gen_preset['empty-world']

    if not preset then return end

    game.create_surface(
        'phi_cl',
        preset.basic_settings
    )
end

return main


if not settings.startup['PHI-SA'].value and settings.startup['PHI-GM'].value == '' then return end

--- @param i ItemPrototype | CapsulePrototype
local function spoil_handle(i)
    i.spoil_ticks = nil
    i.spoil_result = nil
    i.spoil_to_trigger_result = nil
end

local phi_sa_spoil_freeze = settings.startup['PHI-SA-SPOIL-FREEZE'].value

--- @param i ItemPrototype | CapsulePrototype
local function spoil_freeze_handle(i)
    local item = table.deepcopy(i)
    item.name = 'frozen-' .. i.name
    item.order = item.order .. '-f'
    item.icons = {
        {
            icon = item.icon,
            icon_size = item.icon_size
            or 64,
            icon_mipmaps = item.icon_mipmaps
            or 4
        },
        {
            icon = data.raw['item']['ice'].icon,
            tint = {r = 1, g = 1, b = 1, a = 0.5},
            icon_size = 64,
            icon_mipmaps = 4
        }
    }
    item.icon = nil
    item.icon_size = nil
    item.icon_mipmaps = nil
    item.spoil_ticks = i.spoil_ticks
    and math.floor(i.spoil_ticks * phi_sa_spoil_freeze / 10)
    or nil
    item.spoil_result = i.spoil_ticks
    and i.name
    or nil
    item.spoil_to_trigger_result = nil
    item.localised_name = {'item-name.' .. i.name}

    data:extend({item})
    data:extend({{
            type = 'recipe',
            name = item.name,
            energy_required = 2,
            enabled = false,
            categories = {
                'cryogenics'
            },
            ingredients = {
                {type = 'item', name = i.name, amount = 1},
                {type = 'fluid', name = 'fluoroketone-cold', amount = 2, ignored_by_stats = 2}
            },
            results = {
                {type = 'item', name = item.name, amount = 1},
                {type = 'fluid', name = 'fluoroketone-hot', amount = 2, ignored_by_stats=2, ignored_by_productivity = 2}
            },
            allow_productivity = false,
            main_product = item.name,
            localised_name = {'item-name.' .. i.name}
    }})
    data:extend({{
        type = 'recipe',
        name = 'unfreeze-' .. i.name,
        energy_required = 2,
        enabled = false,
        categories = {
            'cryogenics'
        },
        ingredients = {
            {type = 'item', name = item.name, amount = 1}
        },
        results = {
            {type = 'item', name = i.name, amount = 1}
        },
        allow_productivity = false,
        main_product = i.name,
        localised_name = {'item-name.' .. i.name}
    }})

    table.insert(
        data.raw.technology['cryogenic-plant'].effects,
        {type = 'unlock-recipe', recipe = item.name}
    )
    table.insert(
        data.raw.technology['cryogenic-plant'].effects,
        {type = 'unlock-recipe', recipe = 'unfreeze-' .. i.name}
    )
end

-- SA A 11 SPACE_AGE ITEM
-- SA A 22 SPACE_AGE RECIPE,RESEARCH_EFFECT
-- SA C 6 SPACE_AGE CAPSULE
-- SA C 4 SPACE_AGE ITEM
-- SA C 1 SPACE_AGE TOOL
do
    local spoil_set = (settings.startup['PHI-SA'].value and not settings.startup['PHI-SA-SPOIL'].value)
    or (settings.startup['PHI-GM'].value and settings.startup['PHI-GM'].value == 'VP')
    local spoil_freeze_set = settings.startup['PHI-SA'].value
    and settings.startup['PHI-SA-SPOIL'].value
    and settings.startup['PHI-SA-SPOIL-FREEZE'].value
    and settings.startup['PHI-SA-SPOIL-FREEZE'].value > 0

    for _, v in pairs({'nutrients', 'captive-biter-spawner', 'biter-egg', 'pentapod-egg', 'agricultural-science-pack'}) do
        if data.raw['item'][v] then
            if spoil_set then
                spoil_handle(data.raw['item'][v])
            end

            if spoil_freeze_set then
                spoil_freeze_handle(data.raw['item'][v])
            end
        end
    end

    for _, v in pairs({'raw-fish', 'yumako-mash', 'yumako', 'jelly', 'jellynut', 'bioflux'}) do
        if data.raw['capsule'][v] then
            if spoil_set then
                spoil_handle(data.raw['capsule'][v])
            end

            if spoil_freeze_set then
                spoil_freeze_handle(data.raw['capsule'][v])
            end
        end
    end
end

-- SA A 1 SPACE_AGE RECIPE
-- SA A 1 SPACE_AGE RESEARCH_EFFECT
-- SA H 3 SPACE_AGE TIPS_AND_TRICKS
local phi_sa = settings.startup['PHI-SA'].value
local phi_sa_spoil = settings.startup['PHI-SA-SPOIL'].value
local phi_gm = settings.startup['PHI-GM'].value

if (phi_sa and not phi_sa_spoil) or (phi_gm and phi_gm == 'VP') then
    local agriculture = data.raw.technology['agriculture']

    data:extend({{
        type = 'recipe',
        name = 'spoilage-from-nutrients',
        categories = {'organic'},
        subgroup = 'agriculture-processes',
        order = 'c[nutrients]-z',
        energy_required = 2,
        enabled = agriculture
        and false
        or true,
        allow_productivity = true,
        ingredients = {
            {type = 'item', name = 'nutrients', amount = 1}
        },
        results = {
            {type = 'item', name = 'spoilage', amount = 8}
        },
        main_product = 'spoilage',
        localised_name = {'item-name.spoilage'}
    }})

    if agriculture and agriculture.effects then
        table.insert(
            data.raw.technology['agriculture'].effects,
            {type = 'unlock-recipe', recipe = 'spoilage-from-nutrients'}
        )
    end

    for _, v in pairs({'spoilables', 'spoilables-result', 'spoilables-research'}) do
        if data.raw['tips-and-tricks-item'][v] then
            data.raw['tips-and-tricks-item'][v].hidden = true
            data.raw['tips-and-tricks-item'][v].hidden_in_factoriopedia = true
        end
    end
end

-- SA C 1 SPACE_AGE CONSTANT
data.raw['utility-constants'].default.rocket_lift_weight = settings.startup['PHI-SA-ROCKET-CAPACITY'].value * 1000000

-- SA C 3 QUALITY QUALITY
-- SA C 2 QUALITY TECHNOLOGY
-- SA H 2 QUALITY QUALITY
-- SA H 1 QUALITY TECHNOLOGY
if mods['quality'] and settings.startup['PHI-SA-QUALITY-TIER'].value then
    local quality = data.raw.quality

    if quality['normal']
    and quality['uncommon']
    and quality['rare']
    and quality['epic']
    and quality['legendary'] then
        quality['normal'].next = 'rare'
        quality['rare'].next = 'legendary'

        for _, q in pairs({'uncommon', 'epic'}) do
            quality[q].next = nil
            quality[q].next_probability = nil
            quality[q].hidden = true
            quality[q].hidden_in_factoriopedia = true
        end
    end

    if data.raw.technology['quality-module'] then
        data.raw.technology['quality-module'].effects = {
            {type = 'unlock-recipe', recipe = 'quality-module'},
            {type = 'unlock-quality', quality = 'rare'}
        }
    end

    if data.raw.technology['epic-quality'] then
        data.raw.technology['epic-quality'].hidden = true
        data.raw.technology['epic-quality'].hidden_in_factoriopedia = true
        data.raw.technology['epic-quality'].effects = nil
        data.raw.technology['epic-quality'].unit = {
            count = 1000,
            time = 30,
            ingredients = {
                {'automation-science-pack', 1}
            }
        }
    end

    if data.raw.technology['legendary-quality'] then
        data.raw.technology['legendary-quality'].prerequisites = {
            'agricultural-science-pack',
            'utility-science-pack',
            'quality-module'
        }
    end
end

local Backstage = require("games.linden.character.backstage")
local Clothing = require("games.linden.character.clothing")
local Appearance = {}
local rigs, vests = {}, {}

-- Use the corresponding shirt, coat or short sleeve for skin coverage and hair clearance.
local cuts = {1, 1, 1, 2, 2, 4, 4, 4, 2, 2}

-- Never put the uniform or its accessories in the saved look or the player's wardrobe.
function Appearance.dress(look, duty, kit)
    local uniform = {}
    for key, value in pairs(look) do uniform[key] = value end
    Clothing.defaults(uniform)
    uniform.duty, uniform.outfit = duty, assert(cuts[duty], "Unknown duty uniform")
    uniform.kcpd = kit
    if kit and kit > 0 then uniform.outfit = 1 end
    uniform.trousers, uniform.dye, uniform.pants = 5, 1, 1
    if duty > 5 then uniform.shoes, uniform.socks = 2, 2 end
    return uniform
end

-- Each rank shares the fitted garment mesh with the other ranks using the same cut.
function Appearance.fit(look, add, shape, body)
    rigs[body] = rigs[body] or Backstage.open("assets/characters/duty-" .. body .. ".glb")
    local vest = look.kcpd and look.kcpd > 0
    local suffix = vest and look.duty >= 4 and "-field.jpg" or ".jpg"
    local top = (look.kcpd and "duty-kcpd-" or "duty-") .. look.duty .. suffix
    local trousers = look.duty <= 5 and "duty-patrol.jpg" or "duty-clinic.jpg"
    add("duty" .. look.outfit, top, 4, nil, shape, rigs[body])
    add("dutyTrousers", trousers, 4, nil, shape, rigs[body])
    if vest then
        vests[body] = vests[body] or Backstage.open("assets/characters/kcpd-" .. body .. ".glb")
        local mesh = look.kcpd == 1 and "kcpdSafety" or "kcpdArmor"
        add(mesh, "duty-kcpd-vest-" .. look.kcpd .. ".jpg", 4, nil, shape, vests[body])
    end
    if look.duty >= 9 then add("dutyScope", top, 4, nil, shape, rigs[body]).near = true end
end

return Appearance

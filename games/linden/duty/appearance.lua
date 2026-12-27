local Clothing = require("games.linden.character.clothing")
local Appearance = {}
local rigs = {}

-- Use the corresponding shirt, coat or short sleeve for skin coverage and hair clearance.
local cuts = {1, 1, 1, 2, 2, 4, 4, 4, 2, 2}

-- Never put the uniform or its accessories in the saved look or the player's wardrobe.
function Appearance.dress(look, duty)
    local uniform = {}
    for key, value in pairs(look) do uniform[key] = value end
    Clothing.defaults(uniform)
    uniform.duty, uniform.outfit = duty, assert(cuts[duty], "Unknown duty uniform")
    uniform.trousers, uniform.dye, uniform.pants = 5, 1, 1
    if duty > 5 then uniform.shoes, uniform.socks = 2, 2 end
    return uniform
end

-- Each rank shares the fitted garment mesh with the other ranks using the same cut.
function Appearance.fit(look, add, shape, body)
    rigs[body] = rigs[body] or Rig.new("assets/characters/duty-" .. body .. ".glb")
    local top = "duty-" .. look.duty .. ".jpg"
    local trousers = look.duty <= 5 and "duty-patrol.jpg" or "duty-clinic.jpg"
    add("duty" .. look.outfit, top, 4, nil, shape, rigs[body])
    add("dutyTrousers", trousers, 4, nil, shape, rigs[body])
    if look.duty >= 9 then add("dutyScope", top, 4, nil, shape, rigs[body]).near = true end
end

return Appearance

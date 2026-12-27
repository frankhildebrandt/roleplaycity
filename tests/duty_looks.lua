local Appearance = require("games.linden.duty.appearance")
local Clothing = require("games.linden.character.clothing")
local Look = require("games.linden.character.look")
local Hair = require("games.linden.character.hair_catalog")
local Wardrobe = require("games.linden.character.wardrobe")
local Accessories = require("games.linden.character.accessories")

-- Start with a hat, gloves, jewellery, loose layers and bare feet. None can obscure the uniform.
local function civilian(body, hair)
    local look = Look.neutral()
    for _, group in ipairs(Clothing.groups) do
        for _, name in ipairs(group) do look[name] = Look.limits[name] end
    end
    look.body, look.hair, look.glasses = body, hair, 3
    look.build, look.fitness = hair % 2 == 0 and 1 or 9, hair % 3 == 0 and 1 or 7
    look.outfit, look.dye, look.pants = 8, 8, 8
    return look
end

local cuts = {1, 1, 1, 2, 2, 4, 4, 4, 2, 2}
for body = 1, 2 do
    for hair, style in ipairs(Hair.cuts) do
        local original = civilian(body, hair)
        local code = Look.encode(original)
        for id, cut in ipairs(cuts) do
            local look = Appearance.dress(original, id)
            assert(look ~= original and look.duty == id)
            assert(Wardrobe.upper(look) == cut and look.trousers == 5)
            assert(look.shoes == (id <= 5 and 1 or 2) and look.socks == look.shoes)
            assert(look.dye == 1 and look.pants == 1 and look.gloves == 1 and look.jacket == 1)
            assert(look.mask == 1 and look.hat == 1 and look.neck == 1)
            assert(look.body == body and look.hair == hair and look.glasses == original.glasses)
            assert(look.build == original.build and look.fitness == original.fitness)
            local long = hair == 8 or (hair > 11 and style[2] == 3)
            assert((Wardrobe.collar(look) ~= nil) == long)
            Accessories.draw({}, {}, look)
            assert(Look.valid(Look.encode(look)))
            assert(not original.duty and Look.encode(original) == code)
        end
    end
end
assert(not pcall(Appearance.dress, Look.neutral(), 0))
assert(not pcall(Appearance.dress, Look.neutral(), 11))

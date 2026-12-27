local Cosmetics = require("games.linden.character.cosmetics")
local Look = require("games.linden.character.look")

local bare, look = Look.neutral(), Look.neutral()
for key, labels in pairs(Cosmetics.labels) do
    assert(#labels == Look.limits[key] and bare[key] == 1, key)
end

-- Reuse the same parts through every palette combination, then remove the makeup.
local function check(face)
    local skin, lashes = {variant = face}, {}
    for colors = 0, 63 do
        look.lipstick, look.eyeshadow = colors % 8 + 1, math.floor(colors / 8) + 1
        for accents = 0, 63 do
            look.blush, look.eyeliner = accents % 4 + 1, math.floor(accents / 4) % 4 + 1
            look.lashes = math.floor(accents / 16) + 1
            Cosmetics.apply(look, skin, lashes)
            assert(skin.variant == face + 64 * colors + 4096 * (accents % 16))
            assert(lashes.variant == look.lashes - 1)
        end
    end
    Cosmetics.apply(bare, skin, lashes)
    assert(skin.variant == face and lashes.variant == 0)
end

for beard = 0, Look.limits.beard - 1 do
    for freckles = 0, Look.limits.freckles - 1 do check(beard + 8 * freckles) end
end

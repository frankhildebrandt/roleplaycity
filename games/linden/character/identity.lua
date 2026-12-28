local bit = require("bit")
local Look = require("games.linden.character.look")
local Clothing = require("games.linden.character.clothing")
local Identity = {}

-- Most beards take one of the later forms. Keep this draw at the end, so that every other feature of a seeded
-- face stays as it was before these forms existed.
local function trim(look, pick)
    if look.beard > 1 and pick(4) > 1 then
        look.beard, look.beardCut = 1, 1 + pick(Look.limits.beardCut - 1)
    end
end

-- Favor moderate proportions while leaving the full range available for defining features.
function Identity.generate(pick, existing)
    local look = Look.neutral()
    for i = 1, Look.originalCount do
        local key = Look.fields[i]
        look[key] = pick(key == "outfit" and 7 or Look.limits[key])
    end
    for _, key in ipairs(Look.morphs) do
        if pick(4) ~= 1 then
            look[key] = math.floor((look[key] + pick(Look.limits[key]) + pick(2) - 1) / 2)
        end
    end
    local basis = existing or look
    if basis.body == 2 or pick(10) <= 4 then look.beard = 1 end
    if pick(4) ~= 1 and look.color > 5 then look.color = pick(5) end
    if basis.age == 3 and pick(3) == 1 then look.color = 7 end
    if pick(4) ~= 1 then look.beardColor = 1 end
    if pick(3) ~= 1 then look.glasses = 1 end
    if pick(3) ~= 1 then look.freckles = 1 end
    Clothing.generate(look, pick)
    look.lipstick, look.eyeshadow, look.blush, look.eyeliner, look.lashes = 1, 1, 1, 1, 1
    if pick(4) == 1 then
        look.lipstick, look.eyeshadow, look.blush = pick(8), pick(5), pick(3)
        look.eyeliner, look.lashes = pick(4), pick(4)
    end
    trim(look, pick)
    return look
end

-- A first visit should not depend on the assigned network slot or the global random stream.
function Identity.initial(name)
    local seed = 41
    for i = 1, #name do seed = (seed * 257 + name:byte(i)) % 2147483647 end
    local function pick(count)
        seed = (seed * 48271) % 2147483647
        seed = bit.bxor(seed, bit.rshift(seed, 13))
        return seed % count + 1
    end
    return Look.encode(Identity.generate(pick))
end

return Identity

-- The strangers of the arrival tests. The same numbers always give the same people.
local Look = require("games.linden.character.look")
local Cast = {}
local outfits = {
    {top = 5, bottom = 60, hair = 8}, {coat = 51, hair = 59, bottom = 12, socks = 4, shoes = 4}, {dress = 120, hair = 8, stockings = 3},
    {top = 278, outfit = 8, trousers = 8, bottom = 60, hair = 30}, {skirt = 2, top = 30, hair = 45, jacket = 3},
    {coat = 22, top = 8, bottom = 60, hair = 62}, {costume = 12}, {swim = 6, hair = 70}, {outfit = 3, trousers = 3, beard = 4},
    {bra = 14, briefs = 5, outfit = 8, trousers = 8, stockings = 4, hair = 20}, {top = 226, bottom = 176, hair = 15},
    {outfit = 5, trousers = 2, jacket = 2, glasses = 3},
}
local hairy = {"chestHair", "armsHair", "legsHair", "forearmsHair"}

-- What the second half wears on top.
local extras = {
    {harness = 12, headwear = 4, neck = 3, wristL = 2}, {mask = 3, earL = 3, earR = 3, neck = 5}, {harness = 21, headwear = 9},
    {bra = 14, top = 30, topSheer = 3, neck = 4, headwear = 14}, {eyewear = 5, belt = 4, armwear = 6, wristR = 3},
    {harness = 30, mask = 6, belt = 7},
}

-- Every third person carries a pack and a holster, every fourth has body hair.
function Cast.look(i)
    local look = Look.neutral()
    look.body, look.age, look.skin = i % 2 + 1, 1 + i % 3, 1 + i % 6
    for key, value in pairs(outfits[(i - 1) % #outfits + 1]) do look[key] = math.min(value, Look.limits[key]) end
    for key, value in pairs(i > 13 and extras[i % #extras + 1] or {}) do
        if Look.limits[key] then look[key] = math.min(value, Look.limits[key]) end
    end
    look.chest, look.build, look.fitness, look.nose = 1 + i % 9, 1 + i * 5 % 9, 1 + i % 7, 1 + i * 2 % 9
    look.topColor, look.eyes = 1 + i % 8, 1 + i % 8
    if i % 4 == 0 then
        for _, key in ipairs(hairy) do look[key], look[key .. "Length"] = 5, 4 end
    end
    return Look.encode(look)
end

function Cast.make(game, me, first, count)
    local cast = {}
    for n = 1, count do
        local id = first + n - 1
        local one = game.spawn(id, "Test" .. id)
        one.state.look, one.yaw = Cast.look(id), 0
        if id % 3 == 0 then one.state.gear = {back = "pack", hip = "holster"} end
        one.x, one.z = me.x - 3 + (n - 1) % 6 * 1.2, me.z - 4 - math.floor((n - 1) / 6) * 1.5
        cast[n] = one
    end
    return cast
end

return Cast

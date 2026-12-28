local Plan = require("games.linden.island.streets.plan")
local Refuges = require("games.linden.island.streets.refuges")
local Species = require("games.linden.scenery.nature.species")

-- Gaps frame the doors, gardens, bridge heads and working yards. Zero means a paired row.
local rows = {
    ["Stadtring West"] = {
        {0, "lime", -202, -173, -99, -67, -29, 0, 29, 49, 74, 109, 142, 175, 196},
        {-1, "lime", -153, -132, -89, -53, -11, 40, 84, 116, 160, 186},
    },
    ["Am Fährkai"] = {{0, "alder", 3365, 3385, 3424, 3440, 3454, 3482, 3523, 3538}},
    ["Fischerweg"] = {
        {0, "lime", -3577, -3534, -3513, -3494, -3480, -3456},
        {1, "lime", -3560, -3545},
    },
    ["Seestraße"] = {{0, "birch", 3098, 3109, 3125, 3141, 3162, 3178, 3197, 3208, 3226}},
    ["Kaiweg"] = {{0, "alder", 309, 320, 341, 374, 404, 435, 477, 507, 538}},
    ["Mühlenweg"] = {{0, "oak", -1528, -1491, -1469, -1449}},
    ["Osttor"] = {{1, "lime", 224, 237, 252, 265}},
}
local market = {
    {0, "lime", -38, -23, -6.5, 7.5, 15, 45, 70, 88, 121, 134, 154, 172, 190},
    {-1, "lime", -176, -154, -135, -88, -70},
}
local clinic = {{0, "lime", -175, -164, -128, -93, -76, -60, -23, -5, 11, 20}}
local ring = {
    {0, "lime", -172, -137, -98, -68, -54, -29, -7, 40, 49, 73, 84, 101, 114, 142, 155, 187, 198},
    {1, "lime", -157, -82, -16, 25, 92, 165},
}

local function avenue(r)
    if r.road.name == "Stadtring" and r.axis == 108 then return ring end
    if r.road.name == "Altstadt" and r.axis == -42 then return market end
    if r.road.name == "Altstadt" and r.axis == -110 then return clinic end
    return rows[r.road.name]
end

return function(r, add)
    for _, row in ipairs(avenue(r) or {}) do
        local form = Species[row[2]]
        for j = 3, #row do
            for side = -1, 1, 2 do
                if row[1] == 0 or row[1] == side then
                    local t = row[j]
                    local extra = r.refuge and side == 1 and Refuges.flare(t - r.refuge) or 0
                    local x, z = Plan.point(r, t, side * (r.radius + extra + 0.91))
                    local seed = math.floor(x * 13 + z * 17) % 97
                    local h = form.height + form.range * (0.21 + seed % 9 * 0.072)
                    add({kind = "avenue", x = x, z = z, h = h, w = h * form.width, d = h * form.width,
                         variant = form.first + seed % form.count, yaw = seed * 1.413, vegetation = true})
                end
            end
        end
    end
end

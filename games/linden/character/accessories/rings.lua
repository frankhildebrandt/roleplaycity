local Armwear = require("games.linden.character.armwear")
local Mesh = require("games.linden.character.accessories.mesh")
local settings = require("games.linden.character.accessories.ring_settings")
local lotfaden = require("games.linden.character.accessories.lotfaden.rings")
local salzgold = require("games.linden.character.accessories.salzgold.rings")
local fingers = {"thumb_02", "index_01", "middle_01", "ring_01", "pinky_01"}

-- Centres along each proximal phalanx, clear of the webbing when the fingers curl.
-- Mirror X, yaw and roll. The body morphs taper off before the ring positions.
-- The thumb's first joint is inside the palm. Its wearable phalanx begins at the second.
local mounts = {
    {
        {470.6, 1100.6, -307.1, 2.197, -0.605, 1.159, 11.5},
        {527.7, 1075.0, -329.4, 1.845, -0.536, 0.855, 11},
        {545.8, 1054.7, -313.9, 1.806, -0.430, 0.598, 11.5},
        {556.2, 1046.5, -291.5, 1.732, -0.421, 0.459, 11},
        {559.0, 1039.4, -267.4, 1.710, -0.361, 0.354, 9},
    },
    {
        {419.8, 1015.5, -246.0, 2.244, -0.538, 1.053, 9.5},
        {468.5, 991.8, -263.7, 1.880, -0.527, 0.773, 9},
        {483.5, 976.2, -248.8, 1.839, -0.422, 0.512, 10},
        {492.5, 970.6, -230.0, 1.756, -0.446, 0.375, 9},
        {494.6, 966.6, -209.6, 1.739, -0.342, 0.250, 7.5},
    },
}

local finishes = {
    [2] = {0xd0deeb, 0xf6ffff, 0x7a8998},
    [3] = {0xf3b24c, 0xffe399, 0xa9642e},
    [4] = {0x222531, 0x636772, 0x0d111b},
}

local ring = Mesh.cached(function(mesh, _, radius, style, allowance)
    local r, h = radius + allowance + 1.9, math.min(3, radius * 0.3)
    local model = lotfaden[style] or salzgold[style]
    if model then
        model(mesh, r, h)
        if mesh.geometry.smooth then mesh.geometry:smooth(38) end
        return
    end
    if settings[style] then return settings[style](mesh, r, h) end
    local metal, edge, inside = unpack(finishes[style])
    mesh:loft({
        {-h, r-2.6, r-2.6}, {-h, r-0.2, r-0.2, inside}, {0.7-h, r, r, edge},
        {h-0.7, r, r, metal}, {h, r-0.2, r-0.2, edge}, {h, r-2.6, r-2.6, metal},
        {-h, r-2.6, r-2.6, inside},
    }, 16)
end)

local slots = {}
for i, finger in ipairs(fingers) do
    slots[#slots+1] = {"ringL" .. i, finger .. "_l", i, -1}
    slots[#slots+1] = {"ringR" .. i, finger .. "_r", i, 1}
end

return function(renderer, pose, look)
    local hand = mounts[look.body]
    for _, slot in ipairs(slots) do
        local style = look[slot[1]]
        if style and style > 1 and not (salzgold[style] and Armwear.boxing(look, slot[4])) then
            local x, y, z, yaw, pitch, roll, radius = unpack(hand[slot[3]])
            local sign = slot[4]
            local allowance = Armwear.clearance(look, sign)
            local key = string.char(radius * 2, allowance, style)
            local model = ring(look, key, radius, style, allowance)
            renderer:attach(model, pose, slot[2], sign*x/1000, y/1000, z/1000, sign*yaw, pitch, sign*roll)
        end
    end
end

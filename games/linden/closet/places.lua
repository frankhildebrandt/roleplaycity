local Ornaments = require("games.linden.closet.ornaments")

-- Where appliques sit on the figure. All lengths are metres in the pose the clothes were sewn in.
-- Left and right are those of the wearer, who looks along -Z.
local shoulder = {1.45419, 1.35414}
local Places = {
    chestL = {x = {-0.107, -0.103}, drop = 0.122, scale = 0.19, side = -1},
    chestR = {x = {0.107, 0.103}, drop = 0.122, scale = 0.19, side = 1},
    front = {x = {0, 0}, drop = 0.270, scale = 1, edge = true, side = 1},
    back = {x = {0, 0}, drop = 0.165, scale = 0.94, back = true, side = 1},
}

-- Return the middle of a place on the figure.
function Places.middle(name, body)
    return Places[name].x[body], shoulder[body] - Places[name].drop
end

function Places.scale(name, body)
    return Places[name].scale * (body == 2 and not Places[name].edge and 0.93 or 1)
end

-- Return left, bottom, width and height of the original applique, or nil where the cut has none.
function Places.original(name, slot, cut, body)
    local area = Ornaments.area(name, slot, cut)
    if not area then return end
    local inner, outer = area[1] * Places[name].side, area[3] * Places[name].side
    return {math.min(inner, outer), shoulder[body] - area[2], math.abs(outer - inner), area[2] - area[4]}
end

return Places

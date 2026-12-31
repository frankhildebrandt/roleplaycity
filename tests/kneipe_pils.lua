-- The collider follows the wood. The decorative brass pins raise the table's overall bounds by 2 mm.
local Clubs = require("games.linden.placements.gaengeviertel.clubs")
local slab = require("assets.objects.kneipe_stammtisch.manifest").colliders[1]
local places = {
    kneipe_wasserglas = {front = true, back = true},
    kneipe_pils = {front = true, back = true},
    kneipe_windlicht = {center = true},
}
local counter, board, count = nil, nil, 0

local function resting(id, lift, top)
    local bounds = require("assets.objects." .. id .. ".manifest").bounds
    assert(math.abs(lift + bounds.y - bounds.h / 2 - top) < .00001, id .. " is not flush")
    return bounds
end

Clubs.ropewalk(function(id, x, z, yaw, lift)
    if id == "kneipe_tresen" then
        assert(yaw == 90)
        counter = {x = x, z = z, y = lift or 0}
    elseif id == "kneipe_pils" and yaw == 90 then
        local bounds = resting(id, lift, counter.y + .810)
        local across, front = counter.z - z, x - counter.x
        assert(math.abs(across) + bounds.w / 2 < .9)
        assert(front - bounds.d / 2 > .09 and front + bounds.d / 2 < .45)
        count = count + 1
    elseif id == "kneipe_stammtisch" then
        board = {x = x, z = z, top = (lift or 0) + slab.y + slab.h / 2}
    elseif board and places[id] then
        local bounds = resting(id, lift, board.top)
        local dx, dz = x - board.x, z - board.z
        assert(math.abs(dx) + bounds.w / 2 < slab.w / 2 and math.abs(dz) + bounds.d / 2 < slab.d / 2, id)
        local row = math.abs(dz) < bounds.d / 2 and "center" or dz < 0 and "back" or "front"
        assert(places[id][row], id .. " at " .. row)
        places[id][row] = nil
    end
end)
assert(count == 2)
for id, missing in pairs(places) do assert(not next(missing), id) end

-- The two Ropewalk beers sit on the guest ledge of the rotated counter.
local Clubs = require("games.linden.placements.gaengeviertel.clubs")
local bounds = require("assets.objects.kneipe_pils.manifest").bounds
local counter, count = nil, 0
Clubs.ropewalk(function(id, x, z, yaw, lift)
    if id == "kneipe_tresen" then
        assert(yaw == 90)
        counter = {x = x, z = z, y = lift or 0}
    elseif id == "kneipe_pils" and yaw == 90 then
        local across, front = counter.z - z, x - counter.x
        assert(math.abs(across) + bounds.w / 2 < .9)
        assert(front - bounds.d / 2 > .09 and front + bounds.d / 2 < .45)
        assert(math.abs(lift + bounds.y - bounds.h / 2 - counter.y - .810) < .00001)
        count = count + 1
    end
end)
assert(count == 2)

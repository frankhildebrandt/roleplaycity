-- Two people who hand something over, as their states look on the screen while the server runs the movement.
local Service = require("games.linden.handover.service")
local Stage = {length = Service.length, contact = Service.contact}

-- Replicated fields of both people at a moment after the consent. "left" tells who of them takes the left hand.
function Stage.show(giver, taker, moment, good, left)
    local active = moment >= 0 and moment < Service.length
    for role, one in ipairs({giver, taker}) do
        local s, other = one.state, role == 1 and taker or giver
        s.pass, s.passPeer = active and role or nil, active and other.id or nil
        s.passLeft = active and left and left[role] or nil
        s.passed = active and moment >= Service.contact or nil
        s.passGood = active and good or nil
    end
end

-- Put two people at this distance face to face along the x axis, the first one on the left.
function Stage.face(one, other, distance)
    one.x, one.z, one.yaw = -distance / 2, 0, -math.pi / 2
    other.x, other.z, other.yaw = distance / 2, 0, math.pi / 2
end

return Stage

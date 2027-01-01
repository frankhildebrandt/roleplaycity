local Plan = require("games.linden.klint.plan")
local plots = require("games.linden.klint.infill").plots
local Collision = require("engine.world.collision")
local Grade = require("games.linden.klint.breakers.grade")
local Beach = require("games.linden.klint.beach.grounds")
local Grounds = {sea = -3}
local abs, min, max = math.abs, math.min, math.max

-- Subtract all occupied lots, including the rotated yards and bridge approaches.
function Grounds.clear(x,z,radius)
    local list = plots:at(x,z)
    if list then
        for _, b in ipairs(list) do
            if Collision.overlaps(b,x,z,radius+0.9) then return false end
        end
    end
    return true
end

local function bank(x,z,d)
    local gap = min(d,16)
    for _, b in ipairs(plots:at(x,z) or {}) do
        local u,v = x-b.x,z-b.z
        gap = min(gap,max(abs(u*b.cos-v*b.sin)-b.w/2,abs(u*b.sin+v*b.cos)-b.d/2))
        if gap <= 3 then return 0 end
    end
    local rise = max(0,(gap-3)/13)
    return rise*rise*(3-2*rise)*(2.5+1.9*math.sin(x/35+z/19))
end

local function coastal(x,z,d)
    if d < 0 then return max(-12,-3.4+d*0.32),"sea" end
    if x < 300 and z >= 13056 then return 0,"grass" end
    if x >= 320 and x <= 496 and z >= 11792 and z <= 12160 then return 0,"grass" end
    if z>12500 and x>408 then
        local h = Grade.sample(x,z,d,plots,bank(x,z,d))
        if d<6 then return h,"rock" end
        local cover = math.sin(x/21+z/39)+math.cos(z/26-x/43)
        return h,cover > 0.6 and "forest" or "grass"
    end
    if Plan.block(x,z) or not Grounds.clear(x,z,0.6) then return 0,"town" end
    if d < 6 then return 0,"rock" end
    if d < 11 or Grounds.clear(x,z,4) then return 0,"grass" end
    return 0,"town"
end

-- Height, ground cover and the signed distance to the shore, negative at sea.
function Grounds.sample(x,z)
    local d = Plan.shore(x,z)
    local y,cover = coastal(x,z,d)
    if Beach.near(x,z) then y,cover = Beach.sample(x,z,d,y,cover) end
    return y,cover,d
end

function Grounds.height(x,z)
    return (Grounds.sample(x,z))
end

return Grounds

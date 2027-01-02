local Clearance = require("games.linden.klint.homes.clearance")
local Walls = require("games.linden.klint.homes.walls")
local Pocket = {}
local roomy,width,reach = 2.6,0.86,1.35

local function borders(d,s)
    local on,along = d.upright and d.x or d.z,d.upright and d.z or d.x
    local low,high = d.upright and s.x1 or s.z1,d.upright and s.x2 or s.z2
    local from,to = d.upright and s.z1 or s.x1,d.upright and s.z2 or s.x2
    return (on==low or on==high) and along>from and along<to
end

-- No other open door may stand before the bathroom.
local function hidden(plan,own,x,z)
    for _,d in ipairs(plan.doors) do
        if d~=own and d.swing~=0 and (d.x-x)^2+(d.z-z)^2<reach^2 then return true end
    end
    return false
end

-- The door moves to one end of its wall, the rest of the wall takes the whole leaf, which is narrower if need be.
-- Where the wall is too short for that, the usual door remains.
local function slide(plan,d,s)
    local low,high = Clearance.around(plan,d)
    local from,to = Walls.run(plan,d)
    local key,spot = d.upright and "z" or "x",nil
    for side=-1,1,2 do
        local wall = side<0 and s[key.."1"] or s[key.."2"]
        local corner = wall-side*Walls.depth(plan,s,not d.upright,wall)
        local clear,rest = high-low-2*Clearance.reach,side<0 and to-low or high-from
        local w = math.min(width,clear,(rest-Clearance.reach-0.02)/2)
        local at = corner-side*(Clearance.reach+w/2)
        local x,z = d.upright and d.x or at,d.upright and at or d.z
        if math.abs(corner-(side<0 and low or high))<0.001 and w>=Clearance.least and (not spot or spot.hidden) then
            spot = {at=at,side=side,width=w,hidden=hidden(plan,d,x,z)}
        end
    end
    if not spot then return end
    d[key],d.hinge,d.swing,d.width = spot.at,spot.side,0,spot.width
end

-- Small bathrooms get a door that slides into the wall. No leaf needs floor in there or in the hall.
function Pocket.fit(plan)
    for _,s in ipairs(plan.spaces) do
        if s.kind=="bath" and math.min(s.x2-s.x1,s.z2-s.z1)<roomy then
            for _,d in ipairs(plan.doors) do
                if d.style=="room" and borders(d,s) then slide(plan,d,s) end
            end
        end
    end
end

return Pocket

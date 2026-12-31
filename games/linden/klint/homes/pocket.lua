local Walls = require("games.linden.klint.homes.walls")
local Pocket = {}
local roomy,width,reach = 2.6,0.86,1.35

local function wall(d,s)
    local on,along = d.upright and d.x or d.z,d.upright and d.z or d.x
    local low,high = d.upright and s.x1 or s.z1,d.upright and s.x2 or s.z2
    local from,to = d.upright and s.z1 or s.x1,d.upright and s.z2 or s.x2
    if (on==low or on==high) and along>from and along<to then return from,to end
end

-- No other open door may stand before the bathroom.
local function hidden(plan,own,x,z)
    for _,d in ipairs(plan.doors) do
        if d~=own and d.swing~=0 and (d.x-x)^2+(d.z-z)^2<reach^2 then return true end
    end
    return false
end

-- The door moves to one end of the wall, the rest of the wall takes the whole leaf.
-- Where the wall is too short for that, the usual door remains.
local function slide(plan,d,s,from,to)
    local a,b = from,to
    local first = from+Walls.depth(plan,s,not d.upright,from)+0.01+width/2
    local last = to-Walls.depth(plan,s,not d.upright,to)-0.01-width/2
    for _,other in ipairs(plan.spaces) do
        local low,high = wall(d,other)
        if low and other~=s then a,b = math.max(a,low),math.min(b,high) end
    end
    local key,spot = d.upright and "z" or "x",nil
    for side=-1,1,2 do
        local at = side<0 and first or last
        local x,z = d.upright and d.x or at,d.upright and at or d.z
        if at-width/2>=a and at+width/2<=b and (not spot or spot.hidden) then
            spot = {at=at,side=side,hidden=hidden(plan,d,x,z)}
        end
    end
    if not spot then return end
    d[key],d.hinge,d.swing,d.width = spot.at,spot.side,0,width
end

-- Small bathrooms get a door that slides into the wall. No leaf needs floor in there or in the hall.
function Pocket.fit(plan)
    for _,s in ipairs(plan.spaces) do
        if s.kind=="bath" and math.min(s.x2-s.x1,s.z2-s.z1)<roomy then
            for _,d in ipairs(plan.doors) do
                local from,to = wall(d,s)
                if d.style=="room" and from then slide(plan,d,s,from,to) end
            end
        end
    end
end

return Pocket

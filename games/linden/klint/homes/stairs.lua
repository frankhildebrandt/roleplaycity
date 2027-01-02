local Ascent = require("games.linden.klint.homes.studio.ascent")
local Stairs = {run=3,edge=0.3}

-- Local U crosses both lanes and local V leads into the flight. Climb on the positive side.
local function locate(f,x,z)
    return (x-f.x)*f.side,(f.z-z)*f.side
end

-- Flights of neighbouring storeys that stand above each other share one well.
function Stairs.paired(list,f)
    for _,other in ipairs(list) do
        if math.abs(other.x-f.x)<0.01 and math.abs(other.z-f.z)<0.01 then return true end
    end
    return false
end

function Stairs.count(b,f)
    return math.max(5,math.floor((b.heights[f.upper]-b.heights[f.lower])/0.356+0.5))
end

-- Both lanes and the half landing belong to the lower storey until the return meets the upper lobby.
-- On the first storey the last tread reaches past the closed lane, so the step across still finds the upper floor.
function Stairs.height(b,level,x,z)
    local climb = b.ascent and Ascent.height(b,level,x,z)
    if climb then return climb end
    for _,f in ipairs(b.plans[level].flights) do
        local u,v = locate(f,x,z)
        local edge = u<0 and not Stairs.paired(b.arrivals[level],f) and -Stairs.edge or 0
        if math.abs(u)<=f.half+0.2 and v>edge and v<=f.length then
            local low,count = b.heights[level],Stairs.count(b,f)
            local rise = (b.heights[f.upper]-low)/(2*count)
            local step = math.max(0,math.min(count,v*count/Stairs.run))
            return low+(u>0 and math.ceil(step) or 2*count-math.floor(step))*rise
        end
    end
    return b.heights[level]
end

local function crossed(f,x,z,previousX,previousZ)
    local u,after = locate(f,x,z)
    local _,before = locate(f,previousX,previousZ)
    if u>0 or u<-f.half-0.2 then return end
    if before>0 and after<=0 then return 1 end
    if before<=0 and after>0 then return -1 end
end

function Stairs.advance(b,level,x,z,previousX,previousZ)
    local turn = b.ascent and Ascent.advance(b,level,x,z,previousX,previousZ)
    if turn then return turn end
    for _,f in ipairs(b.plans[level].flights) do
        if crossed(f,x,z,previousX,previousZ)==1 then return f.upper end
    end
    for _,f in ipairs(b.arrivals[level]) do
        if crossed(f,x,z,previousX,previousZ)==-1 then return f.lower end
    end
    return level
end

return Stairs

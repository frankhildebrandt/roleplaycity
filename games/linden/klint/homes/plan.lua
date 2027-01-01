local Kinds = require("games.linden.klint.homes.kinds")
local Plan = {}
Plan.__index = Plan

local function round(value) return math.floor(value*1000+0.5)/1000 end

-- One storey as rectangles in the frame of the house: X runs along the street, +Z faces it.
function Plan.new(level)
    return setmetatable({level=level,spaces={},doors={},flights={}},Plan)
end

-- Spaces that share the same open key flow into each other without a wall.
function Plan:space(kind,x1,x2,z1,z2,unit,open)
    assert(Kinds[kind],kind)
    local s = {kind=kind,unit=unit,open=open,
        x1=round(math.min(x1,x2)),x2=round(math.max(x1,x2)),z1=round(math.min(z1,z2)),z2=round(math.max(z1,z2))}
    assert(s.x2>s.x1 and s.z2>s.z1,kind)
    self.spaces[#self.spaces+1] = s
    return s
end

-- An upright door stands in a wall along Z. Its leaf turns towards the positive or negative side.
function Plan:door(x,z,upright,swing,style,width)
    local d = {x=round(x),z=round(z),upright=upright or false,swing=swing,style=style,width=width or 0.86}
    self.doors[#self.doors+1] = d
    return d
end

-- A return stair starts at its open edge and comes back to it one storey higher. Side +1 has the landing at +Z.
function Plan:flight(x,z,side,half,length,upper,unit)
    local f = {x=round(x),z=round(z),side=side,half=round(half),length=length,lower=self.level,upper=upper,unit=unit}
    self.flights[#self.flights+1] = f
    return f
end

function Plan.terrace(s)
    return (s.x1+s.x2)/2,s.z2-0.8,s.x2-s.x1-0.3,1.5
end

function Plan.at(plan,x,z)
    for _,s in ipairs(plan.spaces) do
        if x>=s.x1 and x<=s.x2 and z>=s.z1 and z<=s.z2 then return s end
    end
end

return Plan

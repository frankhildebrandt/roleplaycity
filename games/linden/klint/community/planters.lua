local Fixtures = require("games.linden.klint.furniture.fixtures")
local Plan = require("games.linden.klint.plan")
local Walk = require("games.linden.klint.sidewalk")
local Sides = require("games.linden.klint.community.sides")
local Planters = {}
local trough = Fixtures.trough
local gap = 0.24

local function free(cell,x,z,w,d)
    for _,stop in ipairs(Plan.stops) do
        if math.abs(x-stop.x)<2.4+w/2 and math.abs(z-stop.z)<2.4+d/2 then return false end
    end
    for _,box in ipairs(cell.solids) do
        if not box.cos and (box.y or 0)<1 and math.abs(x-box.x)<(w+box.w)/2+0.06 and math.abs(z-box.z)<(d+box.d)/2+0.06 then return false end
    end
    return true
end

-- Flower troughs stand under every other window of the houses by the park. Doors and arrival points stay clear.
function Planters.populate(cell,b)
    if b.style~="luxury" then return end
    local s = cell.sx
    local w,d,h = unpack(trough)
    local x = b.x+s*(b.w/2+gap+d/2)
    cell.furniture = cell.furniture or {}
    for _,u in ipairs(Sides.windows(b)) do
        local z = b.z-s*u
        if Walk.lift(x,z)>0 and free(cell,x,z,d,w) then
            local item = {x=x,y=Walk.lift(x,z),z=z,w=w,d=d,h=h,cos=0,sin=s,yaw=s*math.pi/2,
                kind="trough",model=trough,style=b.style,seed=b.seed+math.floor(z),brittle=trough.brittle}
            cell.furniture[#cell.furniture+1] = item
            cell.solids[#cell.solids+1] = item
        end
    end
end

return Planters

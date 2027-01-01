-- Every plain house in Klint lights its own front door, and no pier leaves a notch at the corner of a house.
local HouseLamps = require("games.linden.klint.houses.lamps")
local Masonry = require("games.linden.klint.oldtown.masonry")
local OldLamps = require("games.linden.klint.oldtown.lamps")
local Plan = require("games.linden.klint.plan")
local world = require("engine.world").new(require("games.linden").layout)

local function collect(lamps,cell,power)
    local lights = {}
    lamps.lights({light=function(_,x,y,z,reach,_,level)
        assert(reach>0 and level>0)
        lights[#lights+1] = {x=x,y=y,z=z}
    end},cell,power)
    return lights
end

-- The light hangs at head height or above, just outside the wall of a house in the same cell.
local function beside(p,houses)
    for _,b in ipairs(houses) do
        local yaw = b.facing and (b.facing<0 and math.pi or 0) or b.yaw
        local dx,dz = p.x-b.x,p.z-b.z
        local u,v = dx*math.cos(yaw)-dz*math.sin(yaw),dx*math.sin(yaw)+dz*math.cos(yaw)
        local out,height = v-b.d/2,p.y-(b.y or 0)
        if math.abs(u)<b.w/2 and out>0.5 and out<1.8 and height>2.2 and height<3.6 then return true end
    end
end

local total = {houses=0,oldtown=0}
local bounds,seen = Plan.bounds,{}
for x=48*math.floor(bounds.left/48),bounds.right,48 do
    for z=48*math.floor(bounds.top/48),bounds.bottom,48 do
        local cell = world.grid:at(x,z)
        if not seen[cell] then
            seen[cell] = true
            for field,lamps in pairs({houses=HouseLamps,oldtown=OldLamps}) do
                assert(#collect(lamps,cell,0)==0,"An entrance is lit by day")
                for _,p in ipairs(collect(lamps,cell,1)) do
                    total[field] = total[field]+1
                    assert(beside(p,cell[field]),("Light away from a door of the %s at %.1f, %.1f, %.1f"):format(field,p.x,p.y,p.z))
                end
            end
        end
    end
end
assert(total.houses>50 and total.oldtown>150,"Dark entrances")
print(("Klint entrances · %d city and %d old town doors lit"):format(total.houses,total.oldtown))

local x,width = Masonry.corner(12,0.42,0.19)
assert(math.abs(x+width/2-6.19)<1e-9 and math.abs(x-width/2-5.58)<1e-9,"The corner piers do not meet")

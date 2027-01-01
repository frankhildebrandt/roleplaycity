-- The closed lane below the first returning flight holds cupboards or a closet. Nobody sees past them or walks into them.
local Collision = require("engine.world.collision")
local Game = require("games.linden")
local Level = require("games.linden.klint.homes.level")
local Levels = require("games.linden.levels")
local Stairs = require("games.linden.klint.homes.stairs")
local Stock = require("games.linden.klint.homes.stock")
local world = require("engine.world").new(Game.layout)
local spine,tread = 0.045,0.2

-- Extents of a part in the frame of the lane: across from the spine, up from the floor and into the flight.
local function extents(f,floor,p)
    local across,into = (f.x-p[1])*f.side-spine,(f.z-p[3])*f.side
    return {across-p[4]/2,across+p[4]/2,p[2]-floor-p[5]/2,p[2]-floor+p[5]/2,into-p[6]/2,into+p[6]/2}
end

-- Parts that belong to the front or meet it.
local function front(b,level,f)
    local list = {}
    for _,p in ipairs(Level.shape(b,level)) do
        local e = extents(f,b.heights[level],p)
        if e[2]>-0.01 and e[1]<f.half+0.1 and e[6]>-0.1 and e[5]<0.42 and e[4]>0.02 then list[#list+1] = e end
    end
    return list
end

-- No line of sight from the room may reach the space below the treads.
local function closed(name,list,f,high)
    for a=0.0071,f.half+0.08,0.02 do
        for y=0.01,high-0.01,0.02 do
            local hit = false
            for _,e in ipairs(list) do
                if a>e[1] and a<e[2] and y>e[3] and y<e[4] then hit = true break end
            end
            assert(hit,("%s is open at %.2f / %.2f"):format(name,a,y))
        end
    end
end

-- Two faces that look into the room from the same plane would flicker where they overlap.
local function steady(name,list,f)
    local wide = f.half+0.08
    for i,p in ipairs(list) do
        for j=i+1,#list do
            local q = list[j]
            local shared = math.min(p[2],q[2],wide)-math.max(p[1],q[1],0)>0.002 and math.min(p[4],q[4])-math.max(p[3],q[3])>0.002
            assert(not shared or math.abs(p[5]-q[5])>0.0005,("%s flickers at %.2f / %.2f"):format(name,(p[1]+p[2])/2,(p[3]+p[4])/2))
        end
    end
end

-- The base of a cupboard meets the floor of the room, some stairwells have no floor behind it.
local function based(name,list,f)
    for a=0.0071,f.half+0.04,0.05 do
        local met = false
        for _,e in ipairs(list) do met = met or a>e[1] and a<e[2] and e[3]<0.01 and e[4]>0.05 and e[5]<0.001 end
        assert(met,("%s shows the storey below at %.2f"):format(name,a))
    end
end

-- Climb the open lane, turn on the half landing, return above the storage and come back the same way.
local function walk(name,b,f)
    local p = Game.spawn(1,"Alex")
    local function at(u,v) return b:point(f.x+u*f.side,f.z-v*f.side) end
    local lane = f.half/2+spine/2
    p.x,p.z = at(lane,-0.3)
    p.state.floor = f.lower
    local function go(u,v)
        local x,z = at(u,v)
        local sx,sz = p.x,p.z
        local count = math.ceil(math.sqrt((x-sx)^2+(z-sz)^2)/0.08)
        for i=1,count do
            local ox,oz = p.x,p.z
            Levels.view(world,p.state.floor):move(p,sx+(x-sx)*i/count-ox,sz+(z-sz)*i/count-oz,Game.radius)
            Levels.advance(world,p,oz,ox)
        end
        assert((p.x-x)^2+(p.z-z)^2<0.01,("%s stops at %.2f / %.2f"):format(name,u,v))
    end
    local landing = (Stairs.run+f.length)/2
    for _,way in ipairs({{{lane,landing},{-lane,landing},{-lane,-0.3}},{{-lane,landing},{lane,landing},{lane,-0.3}}}) do
        for _,point in ipairs(way) do go(point[1],point[2]) end
        assert(p.state.floor==(way[1][1]>0 and f.upper or f.lower),name.." leads to the wrong storey")
    end
    for a=0,0.8,0.2 do
        local x,z = at(-spine-a*f.half,0.04)
        assert(Levels.view(world,f.lower):solids(x-0.01,z-0.01,x+0.01,z+0.01,function(box)
            return box.volume and box.y<=b.y+b.heights[f.lower]+0.01 and box.h>=2.1
                and Collision.overlaps(box,x,z,0.01)
        end),name.." lets somebody in")
    end
end

local homes,halls,designs = 0,0,{}
for _,b in ipairs(Stock.all()) do
    for level=0,b.top do
        for _,f in ipairs(b.plans[level].flights) do
            if not b.exterior[f] and not Stairs.paired(b.arrivals[level],f) then
                local name = b.id.." storey "..level
                local list = front(b,level,f)
                closed(name,list,f,b.heights[f.upper]-b.heights[level]-tread)
                steady(name,list,f)
                if f.unit then based(name,list,f) end
                walk(name,b,f)
                if f.unit then homes,designs[f.unit.seed%3] = homes+1,true else halls = halls+1 end
            end
        end
    end
end
assert(homes>=50 and halls>=20 and designs[0] and designs[1] and designs[2])
print(("Klint housing · storage below %d private and %d shared stairs"):format(homes,halls))

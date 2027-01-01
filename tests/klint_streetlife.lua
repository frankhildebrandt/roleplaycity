local Game = require("games.linden")
local Furniture = require("games.linden.klint.furniture")
local Construction = require("games.linden.klint.construction")
local Collision = require("engine.world.collision")
local Plan = require("games.linden.klint.plan")
local bounds = Plan.bounds
local abs = math.abs
local fresh = {sacks=true,pallets=true,clearance=true,yardlight=true,hydrant=true}

-- Pieces stand level, clear of map arrivals and of every other solid.
local function stands(world,item)
    local label = ("%s at %.2f, %.2f"):format(item.kind,item.x,item.z)
    for s = -1,1,2 do
        for t = -1,1,2 do
            local y = world:height(item.x+s*item.w*0.45,item.z+t*item.d*0.45)
            assert(abs(y-item.y)<0.03,"Uneven ground below "..label)
        end
    end
    for _,p in ipairs(Plan.stops) do
        assert(abs(p.x-item.x)>item.w/2+1 or abs(p.z-item.z)>item.d/2+1,"Blocked arrival "..label)
    end
    world:solids(item.x-item.w/2,item.z-item.d/2,item.x+item.w/2,item.z+item.d/2,function(s)
        local overlaps = s~=item and (s.y or 0)<item.y+item.h and (s.y or 0)+s.h>item.y+0.1
            and Collision.overlaps(s,item.x,item.z,math.min(item.w,item.d)/2-0.01)
        assert(not overlaps,"Overlapping "..label)
    end)
end

-- People walk upright through the whole shed, and only its posts stop them.
local function passable(world,p)
    for u = -p.w/2-1,p.w/2+1,0.25 do
        assert(not world:blocked(p.x+u,p.z,Game.radius),("Shed blocked at %.2f, %.2f"):format(p.x+u,p.z))
    end
end

-- The lamps of sheds and yards burn in the evening only.
local function lit(cell,power)
    local n = 0
    local renderer = {light=function() n = n+1 end}
    Furniture.lights(renderer,cell,power)
    Construction.lights(renderer,cell,power)
    return n
end

return function(world)
    local pieces,sheds,lamps,yards = 0,0,0,0
    world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
        for _,item in ipairs(cell.furniture or {}) do
            if fresh[item.kind] then
                stands(world,item)
                pieces = pieces+1
            end
        end
        if cell.shed then
            passable(world,cell.shed)
            sheds = sheds+1
        end
        assert(lit(cell,0)==0 and (lit(cell,1)>0)==(cell.shed~=nil or cell.yardLight~=nil),"Wrong lamp hours")
        if cell.sideLamp then lamps = lamps+1 end
        if cell.yardLight then yards = yards+1 end
    end)
    assert(pieces>450 and sheds==6 and lamps>90 and yards>60)
    print(("Klint · %d pieces on kerbs and in yards, %d sheds, %d side lamps, %d yard lamps"):format(pieces,sheds,lamps,yards))
end

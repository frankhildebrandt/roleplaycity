local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Motion = require("games.linden.doors.motion")
local Collision = require("engine.world.collision")
local Plan = require("games.linden.klint.plan")
local design = require("games.linden.klint.oldtown.design")
local world = require("engine.world").new(Game.layout)
local radius = Game.radius

local function check(x,z,blocked,name)
    if world:blocked(x,z,radius)~=blocked then
        error(("%s at %.2f / %.2f should be %s"):format(name,x,z,blocked and "solid" or "clear"))
    end
end

-- Short steps like those of a player, who corrects the course after brushing against an oblique leaf.
local function walk(view,x,z,u,v,name)
    local p = {x=x,z=z}
    assert(not view:blocked(x,z,radius),name)
    for left=10,1,-1 do view:move(p,(u-p.x)/left,(v-p.z)/left,radius) end
    assert(math.abs(p.x-u)+math.abs(p.z-v)<0.001,("%s stopped at %.2f / %.2f"):format(name,p.x,p.z))
end

-- Exercise the physical leaves on their own floor, independently of access permissions.
local function doorway(d)
    local view = Levels.view(world,d.floor)
    local name = "Door "..d.id
    local function pose(open)
        world.open[d.id] = open
        assert(Motion.advance(world,d,1,{},radius),name)
        assert(view:blocked(d.x,d.z,radius)==(not open),name)
    end
    pose(nil)
    pose(true)
    -- The passage of a mobile home is narrow. Its rooms have their own walk in klint_homes.walk.
    local reach = d.home and 0.55 or 0.8
    local dx,dz = reach*d.sin,reach*d.cos
    walk(view,d.x-dx,d.z-dz,d.x+dx,d.z+dz,name)
    pose(nil)
end

-- Sample all four faces more closely than a player's diameter, including rotated corners.
local function shell(b,w,d,name)
    local c,s = b.cos or 1,b.sin or 0
    local function wall(u,v)
        check(b.x+c*u+s*v,b.z-s*u+c*v,true,name)
    end
    local nx,nz = math.ceil(w*2),math.ceil(d*2)
    for side=-1,1,2 do
        for i=0,nx do wall(w*(i/nx-0.5),side*d/2) end
        for i=1,nz-1 do wall(side*w/2,d*(i/nz-0.5)) end
    end
end

-- A closed block must not swallow a parked car or street furniture.
local function exterior(b)
    local rx,rz = b.rx or b.w/2,b.rz or b.d/2
    world:solids(b.x-rx,b.z-rz,b.x+rx,b.z+rz,function(box)
        local y = box.y or 0
        if box==b or y>=b.y+world.clearance or y+box.h<=b.y+0.4 then return end
        local inner = math.min(box.w,box.d)/2
        if inner>1e-6 and Collision.overlaps(b,box.x,box.z,inner-1e-6) then
            error(("Obstacle inside %s at %.2f / %.2f"):format(b.address or b.style,box.x,box.z))
        end
    end)
end

local function house(b)
    if b.rebuilt or b.residents then return end
    local name = b.address or b.style
    if not b.interior then
        shell(b,b.w,b.d,name)
        if not b.store then exterior(b) end
    end
    local c,s = b.facing or b.cos,b.sin or 0
    local function approach(u)
        local v = b.d/2+0.85
        check(b.x+c*u+s*v,b.z-s*u+c*v,false,name)
    end
    if not (b.facing or b.home or b.shop or b.shed) then
        local _,p = design(b)
        if p.entrance=="side" then return approach((b.seed%2==0 and 1 or -1)*(b.w/2-2.04)) end
        if p.entrance=="workshop" then
            for side=-1,1,2 do approach(side*(0.145*b.w+0.4)) end
            return
        end
    end
    approach(0)
end

local bounds = Plan.bounds
local houses,doors = 0,0
world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    for _,door in ipairs(cell.doors) do
        doorway(door)
        doors = doors+1
    end
end)
world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    for _,list in ipairs({cell.houses,cell.oldtown or {}}) do
        for _,b in ipairs(list) do
            house(b)
            houses = houses+1
        end
    end
end)
assert(houses>1400 and doors>=133)

for _,p in ipairs(require("games.linden.klint.shipyard").lots) do
    if p.kind=="works" then shell(p,p.w-5,p.d-5,"Ironhook works") end
end
for _,p in ipairs(require("games.linden.klint.arcade")) do
    shell(p,p.w,p.d,p.name)
    shell(p.unit,p.unit.w,p.unit.d,p.name)
end
walk(world,-216,11808,-216,11872,"Ruby Alley")

-- Cross both ends of the workshop, then enter only the bays with raised shutters.
shell({x=1015,z=12088.9},18.22,12.2,"Eastbank dispatch")
for _,z in ipairs({12095.5,12144.6}) do walk(world,1000,z,1020,z,"Eastbank workshop") end
for i=1,4 do
    local z = 12090+12*i
    for side=-1,1,2 do check(1018.38,z+side*3.83,true,"Workshop bollard") end
    if i==1 then check(1018.29,z,true,"Closed workshop")
    else walk(world,1021,z,1000,z,"Workshop "..i) end
end
shell({x=629,z=12012.875},36,48.25,"KCPD")
for side=-1,1,2 do
    for _,x in ipairs({7.01,12.47,18.4}) do
        check(629+side*x,11986.6,true,"KCPD pier")
        check(629+side*x,11986,false,"KCPD pavement")
    end
end

walk(world,156,13026,156,13014.3,"Airport courtyard gate")
walk(world,122,13014.3,174,13014.3,"Terminal Avenue courtyard")
shell({x=84,z=13080},72,48,"Terminal")
shell({x=-47,z=13085},58,38,"Hangar")
shell({x=3,z=13089},22,30,"Airfield office")
shell({x=-269,z=13082},64,32,"West cargo shed")
shell({x=-199,z=13084},56,32,"East cargo shed")
shell({x=-137,z=13079},40,24,"Cargo depot")
shell({x=187,z=13075},40,20,"Fire station")
for i=0,39 do
    local a = i*math.pi/20
    local c,s = math.cos(a),math.sin(a)
    check(24+c*4.3,13085+s*4.3,true,"Tower base")
    check(24+c*5.1,13085+s*5.1,false,"Tower perimeter")
end
print(("Klint collision · %d buildings, %d doors"):format(houses,doors))

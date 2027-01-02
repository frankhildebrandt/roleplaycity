local Game = require("games.linden")
local Scenery = require("games.linden.scenery")
local KCPD = require("games.linden.klint.kcpd")
local Hospital = require("games.linden.klint.hospital")
local Ramp = require("games.linden.klint.kcpd.ramp")
local quiet = {__index=function() return function() return 0 end end}

local function reported(building)
    local slabs = {}
    local renderer = {slab=function(_,...) slabs[#slabs+1] = {...} end}
    for _,x in ipairs({624,672}) do
        for _,z in ipairs({11808,11856,12000,12048}) do building.slabs(renderer,{x=x,z=z}) end
    end
    return slabs
end

-- Level boxes in world coordinates that are large enough to be part of a floor.
local function drawn(building)
    local boxes,cell = {},{}
    local g = setmetatable({},quiet)
    function g:box(x,y,z,w,h,d)
        if w<0.5 or d<0.5 then return end
        x,z = x+cell.x,z+cell.z
        boxes[#boxes+1] = {x-w/2,z-d/2,x+w/2,z+d/2,y-h/2,y+h/2}
    end
    for _,x in ipairs({624,672}) do
        for _,z in ipairs({11808,11856,12000,12048}) do
            cell = {x=x,z=z}
            building.draw(g,cell,1)
        end
    end
    return boxes
end

local function inside(x,z,left,back,right,front)
    return x>left and x<right and z>back and z<front
end

local function open(slab,x,z)
    for i=1,#slab[7],4 do
        if inside(x,z,unpack(slab[7],i,i+3)) then return true end
    end
end

-- A lamp only loses its place behind concrete that is drawn with the same underside, top and stairwell.
local function closed(building,slab,left,back,right,front,ground)
    local faces = {}
    for _,b in ipairs(building) do
        if math.abs(b[5]-slab[1])<0.002 and (ground or math.abs(b[6]-slab[2])<0.002) then faces[#faces+1] = b end
    end
    for x=left+0.25,right,0.5 do
        for z=back+0.25,front,0.5 do
            local covered = open(slab,x,z)
            for _,b in ipairs(faces) do covered = covered or inside(x,z,unpack(b,1,4)) end
            assert(covered,("Slab %.2f is open at %.2f / %.2f"):format(slab[1],x,z))
        end
    end
end

for _,case in ipairs({{KCPD,6},{Hospital,6}}) do
    local slabs,boxes = reported(case[1]),drawn(case[1])
    assert(#slabs==case[2])
    for _,slab in ipairs(slabs) do
        if slab[1]<0 then closed(boxes,slab,Ramp.x-18,Ramp.z,Ramp.x+Ramp.right,Ramp.z+65,true)
        else closed(boxes,slab,slab[3],slab[4],slab[5],slab[6]) end
    end
end

-- The shadow cube of a lamp skips everything within half a metre. A closer ceiling would let its light through.
local slabs = reported(KCPD)
local renderer = {ball=function() end}
function renderer:light(x,y,z)
    for _,slab in ipairs(slabs) do
        local below = y<slab[1] and inside(x,z,unpack(slab,3,6)) and not open(slab,x,z)
        assert(not below or slab[1]-y>=0.5,("Lamp %.2f / %.2f / %.2f shines through its ceiling"):format(x,y,z))
    end
end
for _,x in ipairs({624,672}) do
    for _,z in ipairs({12000,12048}) do KCPD.lights(renderer,{x=x,z=z},1) end
end

-- The real light pass has to report every floor once, by day as well as by night.
local world = require("engine.world").new(Game.layout)
local tiles = {}
for x=528,768,48 do
    for z=11712,12144,48 do tiles[#tiles+1] = {cell=world.grid:at(x,z)} end
end
for _,power in ipairs({0,1}) do
    local seen,count = {},0
    local renderer = {light=function() end}
    function renderer:slab(bottom,_,left,back)
        local key = ("%.3f %.3f %.3f"):format(bottom,left,back)
        assert(not seen[key],"Duplicate slab at "..key)
        seen[key],count = true,count+1
    end
    Scenery.lights(renderer,tiles,{lamps=power})
    assert(count==12,count)
end

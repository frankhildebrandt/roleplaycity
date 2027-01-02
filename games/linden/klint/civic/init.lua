local Frame = require("games.linden.scenery.city.frame")
local Sites = require("games.linden.klint.civic.sites")
local Floor = require("games.linden.klint.civic.floor")
local finish = require("games.linden.klint.civic.finish")
local Shell = require("games.linden.klint.civic.shell")
local Skyline = require("games.linden.klint.civic.skyline")
local Stairs = require("games.linden.klint.civic.stairs")
local Townhall = require("games.linden.klint.townhall")
local report = require("games.linden.klint.lamp")
local Civic = {height=Stairs.height,advance=Stairs.advance}
local horizon = {x=0,z=0}
local tiles = {}

local function key(x,z)
    return math.floor(x/48+0.5)+4096*math.floor(z/48+0.5)
end

for _,s in ipairs(Sites) do
    local furnish = s.rooms and require("games.linden.klint.civic."..s.rooms)
    s.floors = {}
    for n=0,s.top do
        local b = Floor.new(s,n)
        if s.townhall then Townhall.build(b)
        else
            Shell.build(b)
            finish(b)
            furnish(b)
        end
        s.floors[n+1] = b
    end
    tiles[key(s.x,s.z)] = s
end

function Civic.replace(b)
    local s = tiles[key(b.x,b.z)]
    return s and b.x==s.x and b.z==s.z and b.address==s.address
end

function Civic.ground(x,z)
    return Townhall.ground(x,z) or Stairs.height(0,x,z)
end

function Civic.install(objects)
    for _,s in ipairs(Sites) do
        for _,b in ipairs(s.floors) do b:install(objects) end
    end
end

function Civic.draw(g,cell,detail)
    local s = tiles[key(cell.x,cell.z)]
    if not s then return end
    local origin,first = detail==3 and horizon or cell,g:vertexCount()
    local k = Frame.new(g,origin,s,detail)
    if s.townhall then Townhall.draw(k,s)
    else
        Shell.draw(k,s)
        Skyline[s.rooms](k,s)
    end
    for _,b in ipairs(detail<2 and s.floors or {}) do
        local floor = k:at(0,b.y-s.y,0)
        for _,part in ipairs(b.parts) do
            if part.draw then part.draw(floor:at(unpack(part,1,4)),part[5]) else floor:box(unpack(part)) end
        end
        Stairs.draw(floor,b)
    end
    if detail<3 then g:wallUV(first,s.x-origin.x,s.y,s.z-origin.z,s.w,s.d) end
end

function Civic.label(fonts,cell)
    local s = tiles[key(cell.x,cell.z)]
    if not s then return end
    for _,b in ipairs(s.floors) do
        for _,label in ipairs(b.labels) do fonts.bold:sign(unpack(label)) end
    end
end

-- The lamps before the doors burn with the street lamps, those in the rooms all day.
function Civic.lights(renderer,cell,power)
    local s = tiles[key(cell.x,cell.z)]
    if not s then return end
    for _,b in ipairs(s.floors) do
        for _,light in ipairs(b.lights) do
            local x,y,z,range,tint,bright,open,reach = unpack(light)
            if open then bright = bright*power end
            if bright>0 then report(renderer,x,y,z,range,tint,bright,open,reach) end
        end
    end
end

return Civic

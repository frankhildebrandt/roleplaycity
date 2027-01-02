local Frame = require("games.linden.scenery.city.frame")
local Buckets = require("engine.world.buckets")
local Leaf = require("games.linden.doors.leaf")
local Entrances = require("games.linden.placements.haustueren")
local report = require("games.linden.klint.lamp")
local extent = require("games.linden.island.atlas").extent
local first = 15 * (2 * extent + 1)^2
local Terminal = {pads={}}
local base, horizon = 13056, {x=0,z=0}
local bins, solids, doors = {}, Buckets.new(48), {}
local site = {interview1=24.9,pads=Terminal.pads}

-- Draw each part once. A wall or a moving leaf may block several adjacent grid cells.
local function bucket(x,z)
    local key = math.floor((x+24)/48)+65536*math.floor((z+24)/48)
    if not bins[key] then bins[key] = {parts={},lights={},labels={},doors={},seats={}} end
    return bins[key]
end

local function add(list,item)
    list[#list+1] = item
end

function site.part(draw,x,z,degrees,...)
    add(bucket(x,z).parts,{x=x,y=0,z=z+base,yaw=math.rad(degrees),draw=draw,args={...}})
end

function site.solid(x,z,w,d,h,y)
    local b = {x=x,z=z+base,y=y or 0,w=w,d=d,h=h,volume=true}
    solids:add(b,x+24-w/2,z+24-d/2,x+24+w/2,z+24+d/2)
end

-- Only the lamps of both forecourts count as street lamps.
function site.light(x,y,z,r,color,power)
    add(bucket(x,z).lights,{x,y,z+base,r,color,power,z<0 or z>48,1.6})
end

function site.sign(text,x,y,z,degrees,size,ink,font)
    add(bucket(x,z).labels,{font=font,text,x,y,z+base,size,math.rad(degrees),ink or 0xf2deb3,0.042})
end

function site.seat(x,z,degrees)
    add(bucket(x,z).seats,{x=x,z=z+base,yaw=math.rad(degrees)})
end

site.alarm = first+64

-- Reserve permanent numbers after the motel range. A slider has two leaves, a hinged door one.
function site.door(number,x,z,degrees,w,style,swing)
    local yaw = math.rad(degrees)
    local door = {
        x=x,y=0.034,z=z+base,w=w,d=0.14,h=swing==0 and 2.82 or 2.46,
        id=first+number,style=style,yaw=yaw,cos=math.cos(yaw),sin=math.sin(yaw),
        automatic=false,teamOnly=true,single=swing~=0,swing=swing,depth=swing==0 and 0 or w,
        leaves={},reachable=Entrances.reachable,
    }
    assert(not doors[door.id])
    doors[door.id] = door
    add(bucket(x,z).doors,door)
    for side = -1,door.single and -1 or 1,2 do
        local box = Leaf.add(door,side)
        Leaf.pose(door.leaves[#door.leaves],0,box)
        solids:add(box,x+23-w,z+23-w,x+25+w,z+25+w)
    end
    return door
end

function site.washroomDoor(number,x,z,degrees,width)
    local door=site.door(number,x,z,degrees,width or 1.22,"privacy",0)
    door.automatic,door.teamOnly=true,false
    door.cubicle=not width
    return door
end

require("games.linden.klint.airport.terminal.shell")(site)
require("games.linden.klint.airport.terminal.forecourt")(site)
require("games.linden.klint.airport.terminal.entrance")(site)
require("games.linden.klint.airport.terminal.welcome")(site)
require("games.linden.klint.airport.terminal.hall")(site)
require("games.linden.klint.airport.terminal.rooms")(site)
require("games.linden.klint.airport.terminal.processing")(site)
require("games.linden.klint.airport.terminal.inspection").install(site)
require("games.linden.klint.airport.terminal.baggage").install(site)
require("games.linden.klint.airport.terminal.washrooms")(site)

require("games.linden.klint.airport.atm").install(site)
require("games.linden.klint.airport.terminal.shops")(site)
require("games.linden.klint.airport.terminal.posters")(site)
require("games.linden.klint.airport.terminal.reception")(site)
require("games.linden.klint.airport.terminal.fittings")(site)
require("games.linden.klint.airport.terminal.police")(site)

function Terminal.register(objects)
    objects.airportGates = {}
    for id,door in pairs(doors) do
        local other = objects.entrances[id]
        assert(not other or other == door,"Airport entrance ID collision")
        objects.entrances[id] = door
        if door.access then add(objects.airportGates,door) end
        if door.checkpoint then objects.airportSecurity = door end
    end
end

function Terminal.populate(cell)
    local x,z = cell.x,cell.z-base
    if x < 48 or x > 144 or z < 0 or z > 48 then return end
    local batch = bucket(x,z)
    cell.airportHall = batch
    for _, box in ipairs(solids:at(x,z) or {}) do add(cell.solids,box) end
    if cell.doors then for _, door in ipairs(batch.doors) do add(cell.doors,door) end end
    for _, seat in ipairs(batch.seats) do add(cell.seats,seat) end
end

function Terminal.draw(g,cell,detail)
    if not cell.airportHall then return end
    local first = g:vertexCount()
    for _, part in ipairs(cell.airportHall.parts) do
        part.draw(Frame.new(g,detail==3 and horizon or cell,part,detail),unpack(part.args))
    end
    if detail<3 then g:wallUV(first,84-cell.x,0,base+24-cell.z,72,48) end
end

function Terminal.label(fonts,cell)
    if not cell.airportHall then return end
    for _, label in ipairs(cell.airportHall.labels) do fonts[label.font or "bold"]:sign(unpack(label)) end
end

function Terminal.lights(renderer,cell)
    if not cell.airportHall then return end
    for _, light in ipairs(cell.airportHall.lights) do report(renderer,unpack(light)) end
end

return Terminal

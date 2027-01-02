local Sites = require("games.linden.klint.hotels.sites")
local Frame = require("games.linden.scenery.city.frame")
local shell = require("games.linden.klint.hotels.shell")
local lobby = require("games.linden.klint.hotels.lobby")
local rooms = require("games.linden.klint.hotels.rooms")
local install = require("games.linden.klint.hotels.install")
local Hotels = {}
local horizon = {x=0,z=0}

for _,s in ipairs(Sites) do
    s.lobby,s.guest = lobby(s),rooms(s)
end

function Hotels.replace(b)
    local s = Sites.at(b.x,b.z)
    return s and b.x==s.x and b.z==s.z and b.address==s.address
end

function Hotels.populate(cell)
    for _,b in ipairs(cell.houses or {}) do
        if Hotels.replace(b) then cell.hotel=Sites.at(b.x,b.z) end
    end
end

function Hotels.install(objects)
    objects.hotels,objects.hotelBeds = {},{}
    for _,s in ipairs(Sites) do install(objects,s) end
end

function Hotels.draw(g,cell,detail)
    local s = cell.hotel
    if not s then return end
    shell(g,detail==3 and horizon or cell,s,detail,cell.fine)
    if detail<3 then s.lobby[detail==2 and "facade" or "draw"](s.lobby,Frame.new(g,cell,s,detail)) end
end

function Hotels.lights(renderer,cell)
    if cell.hotel then cell.hotel.lobby:illuminate(renderer,0) end
end

function Hotels.label(fonts,cell)
    local s = cell.hotel
    if not s then return end
    local font = s.serif and fonts.serif or fonts.bold
    local front = s.z-s.d/2
    font:sign(s.name,s.x,s.serif and 4.78 or 3.4,front-(s.serif and s.fascia+0.03 or 2.013),
        s.serif and 0.81 or 0.54,math.pi,s.trim,0.048)
    fonts.bold:sign("WC",s.x-9,2.72,s.z+4.82,0.24,math.pi,s.trim,0.03)
    fonts.bold:sign("Office",s.x+9,2.72,s.z+4.82,0.22,math.pi,s.trim,0.03)
    fonts.bold:sign("G",s.x+s.lift+1.79,2.68,s.z,0.28,math.pi/2,s.trim,0.03)
end

function Hotels.height(level,x,z)
    if level<=0 then return end
    local s = Sites.at(x,z)
    if s and math.abs(x-s.x)<=s.width/2 and math.abs(z-s.z)<=s.depth/2 then return s.heights[level] end
end

function Hotels.advance(player)
    if Sites.at(player.x,player.z) then return true end
end

return Hotels

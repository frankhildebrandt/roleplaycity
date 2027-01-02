local Sites = require("games.linden.klint.motors.sites")
local Build = require("games.linden.klint.motors.build")
local Frame = require("games.linden.scenery.city.frame")
local shell = require("games.linden.klint.motors.shell")
local yard = require("games.linden.klint.motors.yard")
local trade = require("games.linden.klint.motors.trade")
local report = require("games.linden.klint.lamp")
local Motors = {}
local lots,tiles,buildings = {},{},{}
local horizon = {x=0,z=0}

local function tile(x,z,site)
    local key = math.floor((x+24)/48)+65536*math.floor((z+24)/48)
    if site and not tiles[key] then tiles[key]={site=site,parts={},lights={},labels={}} end
    return tiles[key]
end

for _,p in ipairs(Sites) do
    for _,address in ipairs(p.lots) do lots[address]=true end
    local b = Build.new(p)
    buildings[#buildings+1]=b
    yard(b,p)
    shell(b,p)
    trade[p.kind](b,p)
    for _,a in ipairs(b.parts) do table.insert(tile(a.x,a.z,p).parts,a) end
    for _,a in ipairs(b.lights) do table.insert(tile(a.x,a.z,p).lights,a) end
    for _,a in ipairs(b.labels) do table.insert(tile(a[2],a[4],p).labels,a) end
end

function Motors.replace(b)
    return lots[b.address]
end

function Motors.install(objects)
    for _,b in ipairs(buildings) do b:install(objects) end
end

function Motors.draw(g,cell,detail)
    local t = tile(cell.x,cell.z)
    if not t then return end
    local k = Frame.new(g,detail==3 and horizon or cell,t.site,detail)
    for _,a in ipairs(t.parts) do a.draw(k,unpack(a.args)) end
end

function Motors.lights(renderer,cell,power)
    local t = tile(cell.x,cell.z)
    if not t then return end
    for _,l in ipairs(t.lights) do
        report(renderer,l.x,l.y,l.z,l.r,l.color,l.power*(0.6+0.4*power),l.open,1.5)
    end
end

function Motors.label(fonts,cell)
    local t = tile(cell.x,cell.z)
    if t then for _,s in ipairs(t.labels) do fonts.bold:sign(unpack(s)) end end
end

return Motors

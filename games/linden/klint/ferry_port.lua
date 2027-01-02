local Ferry = require("games.linden.klint.ferry")
local Dolphins = require("games.linden.klint.ferry_dolphins")
local Frame = require("games.linden.scenery.coast.frame")
local City = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local ship = require("games.linden.klint.ferry_ship")
local Moorings = require("games.linden.scenery.coast.moorings")
local Terrain = require("games.linden.island.terrain")
local Port = {}
local iron, paint, tread = M.iron + 0x36454a, M.iron + 0xc28539, M.concrete + 0x736f66
local sites, deck = {}, 2

-- Face the boarding doors inland, with the deck above the waterline.
for _, port in ipairs(Ferry) do
    local yaw = port.sea == 1 and math.pi or 0
    local z = port.z + 24.36 * port.sea
    local site = {
        x = port.x, y = Terrain.height(port.x, port.z), z = port.z, yaw = yaw, name = port.name,
        dolphins = port.dolphins,
        ship = {x = port.x, y = Terrain.sea, z = z, yaw = yaw},
        solids = {
            {x = port.x, y = Terrain.sea, z = port.z + 10 * port.sea, w = 3.86, h = 4.3, d = 20},
            {x = port.x, y = Terrain.sea - 1, z = z, w = 26, h = 8.6, d = 8.7},
        },
    }
    if site.dolphins then
        for _, box in ipairs(Dolphins.solids(site)) do table.insert(site.solids,box) end
    end
    sites[#sites + 1] = site
end

function Port.populate(cell)
    for _, site in ipairs(sites) do
        for _, box in ipairs(site.solids) do
            if math.abs(cell.x-box.x) < 24+box.w/2 and math.abs(cell.z-box.z) < 24+box.d/2 then
                cell.solids[#cell.solids + 1] = box
            end
        end
        if site.x >= cell.x-24 and site.x < cell.x+24 and site.z >= cell.z-24 and site.z < cell.z+24 then
            cell.ferry = site
        end
    end
end

-- The gate stands still where passengers board.
local function gate(k)
    for side = -1, 1, 2 do
        local x = side*1.8
        k:box(x,1.23,-0.12, 0.19,2.68,0.24,iron)
        k:box(x,2.57,-0.12, 0.17,0.13,0.2,0x01ffd599)
    end
    k:box(0,0.87,-0.12, 3.61,0.16,0.16,paint)
    k:box(0,2.23,-0.12, 3.58,0.62,0.19,iron)
    k:box(0,1.91,-0.12, 3.56,0.05,0.2,paint)
    if k.detail > 1 then return end
    for i = -3, 3 do k:box(i*0.52,0.87,-0.12, 0.21,0.165,0.17,0xeee7d2) end
end

-- The gangway is hinged at the gate and rests on the deck of the ship.
local function gangway(k, berth)
    local rise = berth.rise
    k:tri(-1.85,0,0, 1.85,0,0, 1.85,rise,-20, tread)
    k:tri(-1.85,0,0, 1.85,rise,-20, -1.85,rise,-20, tread)
    for side = -1, 1, 2 do
        local x = side*1.8
        k:tube(x,-0.13,0, x,rise-0.13,-20, 0.21,0.21,5,iron)
        k:tube(x,1.08,0, x,rise+1.08,-20, 0.06,0.06,6,paint)
        k:tube(x,0.55,0, x,rise+0.55,-20, 0.035,0.035,5,iron)
        for i = 0, 8 do
            local z, y = -2.5*i, rise*i/8
            k:box(x,y+0.49,z, 0.1,1.19,0.1,iron)
            if i%2 == 1 then k:tube(x,-5,z, x,y+0.16,z, 0.22,0.22,7,iron) end
        end
    end
    if k.detail > 1 then return end
    for i = 1, 39 do k:box(0,rise*i/40,-i*0.5, 3.54,0.033,0.075,iron) end
end

-- Turn the gangway around its hinge until its far end meets the edge of the deck.
local function settle(berth, ride)
    local port = berth.port
    local _, edge = Moorings.point(ride, 0, deck, 4.35)
    return port.x, port.y, port.z, port.yaw, math.asin((edge - port.y - berth.rise) / 20)
end

for _, site in ipairs(sites) do
    local berth = site.ship
    berth.port, berth.rise = site, Terrain.sea + deck - site.y
    berth.hull, berth.reachX, berth.reachZ = ship, 26, 8
    berth.links = {{draw = gangway, place = settle}}
    Moorings[#Moorings + 1] = berth
end

function Port.draw(g, cell, detail)
    local site = cell.ferry
    if not site then return end
    gate(Frame.new(g, cell, site, detail))
    if site.dolphins then Dolphins.draw(City.new(g, cell, site, detail)) end
end

function Port.label(fonts, cell)
    local site = cell.ferry
    if site then
        fonts.bold:sign(site.name, site.x, site.y+2.23, site.z, 0.38, site.yaw, 0xffefd0, 0.024)
    end
end

return Port

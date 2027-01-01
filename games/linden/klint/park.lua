local M = require("games.linden.scenery.materials")
local Nature = require("games.linden.scenery.nature")
local Species = require("games.linden.scenery.nature.species")
local Frame = require("games.linden.scenery.city.frame")
local Fixtures = require("games.linden.scenery.city.fixtures")
local Seats = require("games.linden.seats")
local Paths = require("games.linden.klint.park.paths")
local Basins = require("games.linden.klint.park.basins")
local Fountain = require("games.linden.klint.park.fountain")
local Court = require("games.linden.klint.park.court")
local Planting = require("games.linden.klint.planting")
local Park = {}
local abs = math.abs
local origin = {x = 408, y = 0, z = 11976, yaw = 0}
-- Index the actual path triangles once, including the clipped curves and gravel shortcuts.
local paths = require("games.linden.klint.lanes.height").new()
paths.detail = 0
for cx = -72, 72, 48 do
    for cz = -168, 168, 48 do Paths.draw(paths,cx,cz) end
end

function Park.surface(x,z)
    local u,v = x-origin.x,z-origin.z
    if abs(u)>88 or abs(v)>184 then return end
    if abs(u-28)<=10 and abs(v-120)<=17 then return "asphalt" end
    if u*u+(v+96)^2<=43.5^2 then return "gravel" end
    if u*u+v*v<=17.5^2 then return "paving" end
    local _,material = paths:surface(u,v)
    if not material then return "grass" end
    return material==M.gravel and "gravel" or "paving"
end

local horizon = {x = 0, z = 0}
-- Gaps between the avenue trees, outside the basin walks and crossing paths.
local beds = {[-168]=-156,[-24]=-36,[24]=36,[72]=60,[120]=108,[168]=156}

-- A less dense lawn west of the mall opens up a long view towards the skyline.
local terrain = {height = function() return 0 end}
function terrain.sample(x, z)
    local lawn = ((x-376)/21)^2 + ((z-12040)/32)^2 < 1
    return 0, lawn and "grass" or "forest"
end

-- The slip roads of the Crosscut Expressway run above the south eastern edge.
local function overhung(x, z, radius)
    return x>=372-radius and z>=12145-radius
end

local function clear(x, z, radius)
    return not overhung(x,z,radius) and Paths.clear(x-origin.x,z-origin.z,radius)
end

local function avenue(cell, x, z)
    if overhung(x+origin.x,z+origin.z,0) then return end
    local form = Species.lime
    local seed = x*7+z*13
    local tree = {
        x = x+origin.x, y = 0, z = z+origin.z, h = 13+seed%5, w = 0.72, d = 0.72,
        kind = form.kind, species = form.name, variant = form.first+seed%form.count,
        yaw = seed%37, vegetation = true,
    }
    cell.nature[#cell.nature+1] = tree
    cell.solids[#cell.solids+1] = tree
end

local function fixture(cell, kind, x, z, turn)
    local model = Fixtures[kind]
    local w, d, h = unpack(model)
    local yaw = math.rad(turn or 0)
    if abs(math.sin(yaw)) > 0.5 then w, d = d, w end
    local item = {
        x = origin.x+x, y = 0, z = origin.z+z, w = w, d = d, h = h, yaw = yaw,
        seed = x*17+z*3, kind = kind, model = model,
    }
    cell.garden[#cell.garden+1] = item
    cell.solids[#cell.solids+1] = item
    if not model.seat then return end
    for side = -1, 1, 2 do
        local dx, dz = side*model.seat*math.cos(yaw), -side*model.seat*math.sin(yaw)
        Seats.add(cell,item.x-cell.x+dx,item.z-cell.z+dz,yaw+(model.table and side*math.pi/2 or 0),model.form)
    end
end

function Park.populate(cell)
    local cx, cz = cell.x-origin.x, cell.z-origin.z
    local side = cx < 0 and -1 or 1
    cell.i, cell.j = cell.x/48, cell.z/48
    cell.garden = {}
    Nature.populate(cell,terrain,clear)
    if abs(cx) > 48 then
        local x,z = Paths.lamp(side,cz)
        fixture(cell,"lantern",x,z,-90*side)
        return
    end
    if abs(cz+96) < 48 then
        Basins.populate(cell,origin.x,origin.z-96,38)
        fixture(cell,"bench",side*33,-96+(cz+96)/24*29.5,cz < -96 and 180 or 0)
        fixture(cell,"lantern",side*40,-96+(cz+96)/24*12,-90*side)
        return
    end
    if abs(cz) < 48 then
        Basins.populate(cell,origin.x,origin.z,Fountain.radius)
        cell.solids[#cell.solids+1] = {x=origin.x,z=origin.z,w=1.94,d=1.94,h=8}
        fixture(cell,"chess",side*10,cz/2)
        fixture(cell,"lantern",side*12,cz/3,-90*side)
    end
    if cx == 24 and cz == 24 then cell.fountains = {{x=origin.x,z=origin.z,water=Fountain.water}} end
    if cx == 24 and cz == 120 then
        Court.populate(cell,origin.x+28,origin.z+120)
        for z = 115, 125, 5 do fixture(cell,"bench",39,z,90) end
        fixture(cell,"bin",39,130)
        fixture(cell,"cycles",16,117,90)
    end
    for z = cz-18, cz+18, 12 do
        if abs(z) > 16 and abs(z) < 180 then avenue(cell,side*7,z) end
    end
    fixture(cell,"bench",side*5,cz,side*90)
    if cz~=168 then fixture(cell,"lantern",side*5,cz+12,-90*side) end
    if abs(cz) == 168 then
        fixture(cell,"cycles",side*10,cz)
        fixture(cell,"bin",side*5,cz-10)
    end
end

local function canopy(g, cell)
    for _, tree in ipairs(cell.nature) do
        local form = Species[tree.species]
        local x, z, h = tree.x, tree.z, tree.h
        if form then
            local w, color = form.radius*h, form.kind == "fir" and 0x375143 or 0x4d693c
            g:tube(x,0,z, x,0.6*h,z, 0.27,0.13,3,0x443d34)
            g:tube(x,form.base*h,z, x,0.64*h,z, 0.62*w,w,5,color-0x0d0e08)
            g:tube(x,0.64*h,z, x,h,z, w,0.25*w,5,color)
        end
    end
end

function Park.draw(g, cell, detail)
    local cx, cz = cell.x-origin.x, cell.z-origin.z
    local base = detail == 3 and horizon or cell
    local k = Frame.new(g,base,origin,detail)
    Paths.draw(k,cx,cz)
    if abs(cx) < 48 and abs(cz+96) < 48 then Basins.reservoir(k:at(0,0,-96),cx,cz) end
    if cx == 24 and cz == 24 then Fountain.draw(k) end
    if cx == 24 and cz == 120 then Court.draw(k:at(28,0,120)) end
    if detail == 3 then return canopy(g,cell) end
    Nature.draw(g,cell,detail)
    if detail<2 and abs(cx)==24 and beds[cz] then
        local side = cx<0 and -1 or 1
        local z = beds[cz]
        Planting.border(k:at(side*6.92,0,z,-side*90),6.8,z/12)
    end
    for _, item in ipairs(cell.garden) do item.model.draw(Frame.new(g,cell,item,detail),item) end
end

function Park.lights(renderer, cell, power)
    if power <= 0 then return end
    if cell.fountains then Fountain.lights(renderer,origin.x,origin.z,power) end
    for _, item in ipairs(cell.garden) do
        local bulb = item.model.light
        if bulb then
            local y, z, radius = unpack(bulb)
            renderer:light(item.x+z*math.sin(item.yaw),y,item.z+z*math.cos(item.yaw),
                           radius,0xffbc73,power,true)
        end
    end
end

return Park

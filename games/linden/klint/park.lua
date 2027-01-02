local Nature = require("games.linden.scenery.nature")
local Species = require("games.linden.scenery.nature.species")
local grow = require("games.linden.scenery.nature.growth")
local Frame = require("games.linden.scenery.city.frame")
local Fixtures = require("games.linden.scenery.city.fixtures")
local Seats = require("games.linden.seats")
local Floodlight = require("games.linden.klint.park.floodlight")
local Paths = require("games.linden.klint.park.paths")
local Basins = require("games.linden.klint.park.basins")
local Fountain = require("games.linden.klint.park.fountain")
local Court = require("games.linden.klint.park.court")
local Lawn = require("games.linden.klint.park.lawn")
local Planting = require("games.linden.klint.planting")
local Park = {}
local abs = math.abs
local origin = Paths.origin

function Park.surface(x,z)
    if abs(x-origin.x)<=88 and abs(z-origin.z)<=184 then return "grass" end
end

local horizon = {x = 0, z = 0}
-- The lanterns stand far apart below dark crowns, so each one shines brighter than those beside the streets of the island.
local glow = {3.8, 0.72, 10, 0xffbc73, 1.8}
-- Gaps between the avenue trees, outside the basin walks and crossing paths.
local beds = {[-168]=-156,[-24]=-36,[24]=36,[72]=60,[120]=108,[168]=156}

local terrain = {height = function() return 0 end}
function terrain.sample(x, z)
    return 0, Lawn.biome(x-origin.x,z-origin.z)
end

-- The slip roads of the Crosscut Expressway run above the south eastern edge.
local function overhung(x, z, radius)
    return x>=372-radius and z>=12145-radius
end

local function clear(x, z, radius)
    local u,v = x-origin.x,z-origin.z
    return not overhung(x,z,radius) and Paths.clear(u,v,radius) and Lawn.clear(u,v,radius)
end

local function elm(cell, x, z)
    if overhung(x+origin.x,z+origin.z,0) then return end
    local form = Species.zelkova
    local seed = x*7+z*13
    local tree = {
        x = x+origin.x, y = 0, z = z+origin.z, h = 13+seed%5, w = 0.72, d = 0.72,
        kind = form.kind, species = form.name, variant = form.first+seed%form.count,
        yaw = seed%37, vegetation = true,
    }
    grow(tree,0.74)
    cell.nature[#cell.nature+1] = tree
    cell.solids[#cell.solids+1] = tree
end

local function fixture(cell, kind, x, z, turn)
    local model = kind == "floodlight" and Floodlight or Fixtures[kind]
    local w, d, h = unpack(model)
    local yaw = math.rad(turn or 0)
    if abs(math.sin(yaw)) > 0.5 then w, d = d, w end
    local item = {
        x = origin.x+x, y = 0, z = origin.z+z, w = w, d = d, h = h, yaw = yaw,
        seed = x*17+z*3, kind = kind, model = model,
        light = kind == "lantern" and glow or model.light,
    }
    cell.garden[#cell.garden+1] = item
    cell.solids[#cell.solids+1] = item
    if not model.seat then return end
    for side = -1, 1, 2 do
        local dx, dz = side*model.seat*math.cos(yaw), -side*model.seat*math.sin(yaw)
        Seats.add(cell,item.x-cell.x+dx,item.z-cell.z+dz,yaw+(model.table and side*math.pi/2 or 0),model.form)
    end
end

-- Lamps and benches stand on alternating sides along the crossing paths, outside the basin walks.
local function crossing(cell, cx, cz, side)
    for z = -96, 96, 96 do
        local out = (cz-z)/24
        if abs(out) == 1 and (z > -96 or abs(cx) > 48) then
            local edge, lamp, seat = z+out*(z == 0 and 3.2 or 2.2), out > 0 and 180 or 0, out > 0 and 0 or 180
            local first = out*side > 0
            if abs(cx) < 48 then
                fixture(cell,"lantern",side*(first and 27 or 46),edge,lamp)
                fixture(cell,"bench",side*(first and 38 or 31),edge,seat)
            elseif first then fixture(cell,"lantern",side*80,edge,lamp)
            else
                fixture(cell,"lantern",side*72.6,edge,lamp)
                fixture(cell,"bench",side*77,edge,seat)
                fixture(cell,"bin",side*79.2,edge)
            end
        end
    end
    if abs(cz) == 168 and abs(cx) < 48 then
        local out = cz/168
        fixture(cell,"lantern",side*(out*side > 0 and 24 or 40),out*162.2,out > 0 and 0 or 180)
    end
end

function Park.populate(cell)
    local cx, cz = cell.x-origin.x, cell.z-origin.z
    local side = cx < 0 and -1 or 1
    cell.i, cell.j = cell.x/48, cell.z/48
    cell.garden = {}
    crossing(cell,cx,cz,side)
    Nature.populate(cell,terrain,clear)
    for _,plant in ipairs(cell.nature) do if plant.species then grow(plant,0.70) end end
    if abs(cx) > 48 then
        local x,z = Paths.lamp(side,cz)
        fixture(cell,"lantern",x,z,-90*side)
        x,z = Paths.between(side,cz+23)
        if x then fixture(cell,"lantern",x,z,-90*side) end
        return
    end
    if abs(cz+96) < 48 then
        Basins.populate(cell,origin.x,origin.z-96,38)
        fixture(cell,"bench",side*33,-96+(cz+96)/24*29.5,cz < -96 and 180 or 0)
        fixture(cell,"lantern",side*40,-96+(cz+96)/24*12,-90*side)
        fixture(cell,"bench",side*13,-96+(cz+96)/24*41.9,cz < -96 and 180 or 0)
        fixture(cell,"lantern",side*6.2,-96+(cz+96)/24*44.5,-90*side)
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
        fixture(cell,"floodlight",17.2,129,90)
        fixture(cell,"floodlight",38.8,110.5,-90)
    end
    if cx == -24 and cz == 72 then
        elm(cell,-33,53)
        fixture(cell,"bench",-33,56,180)
        fixture(cell,"lantern",-17,62.9,0)
    end
    for z = cz-18, cz+18, 12 do
        if abs(z) > 16 and abs(z) < 180 then elm(cell,side*7,z) end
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
        local x, z, h = tree.x, tree.z, tree.tall or tree.h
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
    Lawn.draw(k,cx,cz)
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
        if item.light then
            local y, z, radius, color, strength = unpack(item.light)
            renderer:light(item.x+z*math.sin(item.yaw),y,item.z+z*math.cos(item.yaw),
                           radius,color,power*strength,true)
        end
    end
end

return Park

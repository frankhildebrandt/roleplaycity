-- Isolated strip of coast using Lindenholm's own terrain shader, cutter, pines and lighthouse.
local World = require("engine.world")
local Objects = require("engine.world.objects")
local Buildings = require("games.linden.scenery.buildings")
local Frame = require("games.linden.scenery.coast.frame")
local boat = require("games.linden.scenery.coast.boat")
local Ground = require("games.linden.scenery.nature.ground")
local Nature = require("games.linden.scenery.nature")
local motel = require("games.linden.placements.motel")

local function sky(g)
    local w, color = 1400, 0x08ffffff
    local points = {{-w,-w}, {w,-w}, {w,w}, {-w,w}}
    for i, a in ipairs(points) do
        local b = points[i % 4 + 1]
        g:triangle(a[1],-w,a[2], b[1],-w,b[2], a[1],w,a[2], color)
        g:triangle(a[1],w,a[2], b[1],-w,b[2], b[1],w,b[2], color)
    end
    g:triangle(-w,w,-w, w,w,-w, -w,w,w, color)
    g:triangle(w,w,-w, w,w,w, -w,w,w, color)
    g:triangle(-w,-0.6,-w, -w,-0.6,w, w,-0.6,-w, 0x06388794)
    g:triangle(w,-0.6,-w, -w,-0.6,w, w,-0.6,w, 0x06388794)
end

local function road(g)
    local values = {}
    for z = -60, 60 do
        for x = -60, 60 do
            local edge = math.max(-z - 18, z - 25.8) + 0.8 * math.sin(x * 0.18)
            local grass = edge < -1.2 and 0x1098a758 or 0x10e2cd9b
            local lot = math.abs(x) <= 23 and z >= -13 and z <= 17
            local offset = z - 20.25
            local i = #values
            values[i+1], values[i+2] = -math.max(0, edge) * 0.36, lot and 0x10d4c9b3 or grass
            values[i+3], values[i+4], values[i+5], values[i+6] = math.abs(offset) - 3.4, offset, x, 0
        end
    end
    g:grid(-60, -60, 1, 121, values)
    for _, x in ipairs({-21.4, -18.4, -15.4, -4.5, -1.5, 1.5, 14.6, 17.6}) do
        g:box(x, .003, 14.55, .082, .006, 4.586, 0xfff6d5)
        g:box(x+1.5, .003, 12.298, 3, .006, .083, 0xfff6d5)
    end
    for _, x in ipairs({-12.4, 4.5, 20.6}) do
        g:box(x, .003, 14.55, .082, .006, 4.586, 0xfff6d5)
    end
end

local function waterline(g, cell)
    local site = {x = 19, y = -0.6, z = -36, color = 0xc9523e, yaw = -1.23}
    boat(Frame.new(g, cell, site, 0), site)
    site.x, site.z, site.color, site.yaw = -6, 40, 0x1f7479, 1.35
    boat(Frame.new(g, cell, site, 0), site)
    Buildings.draw(g, {kind = "lighthouse", x = 35, y = 0.7, z = -22, h = 18, w = 5, d = 5, facing = 1}, 0)
    for i = 1, 17 do
        Ground.boulder(g, 35 + 4*math.cos(i*2.4), -0.72, -22 + 4*math.sin(i*2.4),
                       {w = 6, d = 5, h = 1.11 + 0.094*(i%9), variant = i}, 0)
    end
    g:oval(35, -0.65, -22, 6, 1.6, 6, 12, 0x818b80)
    for i = 1, 31 do
        local x = 36 * math.sin(i * 42.6)
        local z = (i%2 == 0 and -19.31 or 27.1) - 0.8*math.sin(x*0.18)
        for j = 1, 1 + i%4 do
            local a = i + j * 2.4
            local size = 0.6 + 0.44 * ((i+j)%5)
            Ground.boulder(g, x + 1.38*math.cos(a), -0.51, z + math.sin(a),
                           {w = size, d = 0.81 * size, h = 0.384 + 0.28 * size, variant = i+j}, 0)
        end
    end
end

local function tile(cell)
    local g = Geometry.new()
    sky(g)
    road(g)
    waterline(g, cell)
    Nature.stand(g, cell.planted, cell, 0)
    g:upload()
    return g
end

return function()
    local terrain = {
        height = function() return 0 end,
        blocked = function(x, z, radius)
            return math.abs(x) + radius > 34 or z - radius < -16.5 or z + radius > 24.5
        end,
    }
    local objects = Objects.new(96, terrain.height)
    objects:define("kiefer", require("games.linden.placements.pine"))
    local lights = motel(objects, {x = -10.5, z = 0, yaw = 0})
    for i, x in ipairs({-27, -22.7, -16.9, -11.9, -7, 0, 4, 10.1, 16.7, 20.25, 24.9}) do
        objects:place("kiefer", {x = x, z = -15.25 + 0.41*math.sin(i*5), scale = 0.6 + i%5*0.1, yaw = i*73})
    end
    for _, x in ipairs({-25.15, -27.73, 24.2, 28.7}) do
        objects:place("kiefer", {x = x, z = x%5 - 2, scale = 0.85, yaw = x*20})
    end
    local world = World.new({
        objects = objects, terrain = terrain, size = objects.size, extent = 0, clearance = 2.08,
        generate = function(cell)
            cell.seats, cell.shops = {}, {}
            objects:populate(cell)
        end,
    })
    return world, {tile = tile, lights = lights, update = require("games.linden.doors.motion").display}
end

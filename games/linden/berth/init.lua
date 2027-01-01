-- What Berth builds on both islands: a machine in every car park and the lines of its own rows.
local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local Lots = require("games.linden.berth.lots")
local Terrain = require("games.linden.island.terrain")
local Markings = require("games.linden.klint.parking.markings")
local machine = require("games.linden.berth.machine")
local M = require("games.linden.scenery.materials")
local Berth = {}
local owners, obstacles = Buckets.new(48), Buckets.new(48)
local width, depth, tall = 0.74, 0.54, 1.8

local function own(x, z, entry)
    owners:add(entry, x + 24, z + 24, x + 24, z + 24)
end

for _, lot in ipairs(Lots) do
    local m = lot.machine
    m.y = m.y or Terrain.height(m.x, m.z)
    m.c, m.s = math.cos(m.yaw), math.sin(m.yaw)
    own(m.x, m.z, {machine = m})
    obstacles:add({volume = true, x = m.x, z = m.z, y = m.y, w = width, h = tall, d = depth, cos = m.c, sin = m.s},
        m.x + 23.5, m.z + 23.5, m.x + 24.5, m.z + 24.5)
    if lot.paint then
        local site = lot.paint.site
        site.y = Terrain.height(site.x, site.z) + 0.03
        own(site.x, site.z, lot.paint)
    end
end

function Berth.populate(cell)
    cell.berth = owners:at(cell.x, cell.z)
    for _, box in ipairs(obstacles:at(cell.x, cell.z) or {}) do cell.solids[#cell.solids+1] = box end
end

-- Dark asphalt under the bays keeps the lines readable next to the pale slabs of the coast.
local function row(k, r)
    k:box(0, -0.05, r.z + 0.05, r.count*r.width + 0.5, 0.1, 5.6, M.asphalt + 0x53575a)
    Markings.row(k, r)
end

function Berth.draw(g, cell, detail)
    if detail == 3 then return end
    for _, entry in ipairs(cell.berth or {}) do
        if entry.machine then
            machine(Frame.new(g, cell, entry.machine, detail))
        elseif detail < 2 then
            row(Frame.new(g, cell, entry.site, detail), entry.row)
        end
    end
end

function Berth.lights(renderer, cell, power)
    for _, entry in ipairs(cell.berth or {}) do
        local m = entry.machine
        if m then renderer:light(m.x + 0.7*m.s, m.y + 2.1, m.z + 0.7*m.c, 4.2, 0xffe2a8, 0.7*power, true) end
    end
end

return Berth

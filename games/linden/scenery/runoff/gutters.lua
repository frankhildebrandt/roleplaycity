local Channels = require("games.linden.scenery.runoff.channels")
local Island = require("games.linden.island.streets.gutters")
local Klint = require("games.linden.klint.gutters")
local Terrain = require("games.linden.island.terrain")
-- Water in the gutters of one tile. It runs downhill, on level streets to the nearest drain, and gathers on the way.
-- Below a deck it gains nothing, so it only flows there if it comes from outside.
local steep, full = 0.12, 8
local min, max, abs, floor, sqrt = math.min, math.max, math.abs, math.floor, math.sqrt

local function level() return 0 end

-- Strips of a stream have parallel ends. Around the outside of a corner this piece fills the wedge between two of them.
local function wedge(g, p, u, v, s, t)
    g:stream(p.x, p.y, p.z, p.x + s - u, p.y, p.z + t - v, u, v, p.way, p.way, p.share, p.share)
end

-- Water that gathers from the source and leaves the gutter at the target. The tile around its middle draws a strip.
local function flow(g, cell, look, ground, reach, source, target)
    local a, u, v, gained = nil, nil, nil, 0
    local sign = target > source and 1 or -1
    Channels.trace(reach, source, target, look.step, function(b, t)
        b.y, b.way, b.share = ground(b.x, b.z) + b.y + look.lift, abs(target - t), 0
        if a then
            local dx, dz = b.x - a.x, b.z - a.z
            local scale = sign * a.width / sqrt(dx * dx + dz * dz)
            local s, r = scale * dz, -scale * dx
            local x, z = (a.x + b.x) / 2, (a.z + b.z) / 2
            if not (look.cover and look.cover(x + s, z + r)) then gained = gained + a.way - b.way end
            b.share = min(1, gained / full)
            if b.share > 0 and floor(x / 48 + 0.5) * 48 == cell.x and floor(z / 48 + 0.5) * 48 == cell.z then
                if u and a.share > 0 and sign * (u * r - v * s) > 0.001 then wedge(g, a, u, v, s, r) end
                g:stream(a.x, a.y, a.z, b.x, b.y, b.z, s, r, a.way, b.way, a.share, b.share)
            end
            u, v = s, r
        end
        a = b
    end)
end

return function(g, cell)
    local klint = cell.z > 10000
    local channels, ground = klint and Klint.channels() or Island.channels, klint and level or Terrain.sampler(true)
    local look = channels.look
    for _, reach in ipairs(channels.tiles:at(cell.x + 24, cell.z + 24) or {}) do
        local first, last = unpack(reach.drains)
        local p, q = reach.points[1], reach.points[#reach.points]
        local a, b = first and look.grate or 0, reach.length - (last and look.grate or 0)
        local rise = ground(q.x, q.z) - ground(p.x, p.z)
        if first and last and abs(rise) <= steep then
            local crest = max(a, min(b, Channels.crest(reach)))
            if crest > a then flow(g, cell, look, ground, reach, crest, a) end
            if crest < b then flow(g, cell, look, ground, reach, crest, b) end
        elseif first and rise > -steep then
            flow(g, cell, look, ground, reach, b, a)
        elseif last and rise < steep then
            flow(g, cell, look, ground, reach, a, b)
        end
    end
end

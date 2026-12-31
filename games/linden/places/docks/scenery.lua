local Frame = require("games.linden.scenery.city.frame")
local Props = require("games.linden.scenery.corners.props")
local Yards = require("games.linden.places.docks.yards")
local targets = require("games.linden.places.docks")
local Scenery = {}
local bench = {w = 2.44, h = 0.49, d = 0.64}
local finish = {wood = 0xb47c48, base = 0x354445}

local function draw(g, cell, site, detail)
    for _, b in ipairs(site.boxes) do
        if b.color and detail <= b.detail then
            g:box(b.x-cell.x,b.y+b.h/2,b.z-cell.z, b.w,b.h,b.d,b.color)
        end
    end
    local k = Frame.new(g, cell, site, detail)
    if detail < 2 then
        for _, seat in ipairs(site.benches) do Props.bench(k:at(unpack(seat)), bench, finish) end
    end
    site.draw(k)
end

function Scenery.tile(g, cell, detail)
    if cell.dock then draw(g, cell, cell.dock, detail) end
end

-- Distant ground patches take over the very same footprint when its street tile streams out. Always draw
-- in the order of the list, so the same patch gives the same mesh.
local origin = {x = 0, z = 0}
function Scenery.horizon(g, patch)
    for _, target in ipairs(targets) do
        local site = Yards.sites[target.id]
        if site.x >= patch.x and site.x < patch.x+patch.size and site.z >= patch.z and site.z < patch.z+patch.size then
            draw(g, origin, site, 3)
            Scenery.lights(patch.lamps, {dock = site}, 1)
        end
    end
end

function Scenery.label(fonts, cell)
    if not cell.dock then return end
    for _, sign in ipairs(cell.dock.signs) do fonts.bold:sign(unpack(sign)) end
end

function Scenery.lights(renderer, cell, power)
    if not cell.dock then return end
    for _, l in ipairs(cell.dock.lamps) do
        local level = l.open and power or 0.48 + 0.52*power
        if level > 0 then renderer:light(l.x, l.y, l.z, l.radius, l.color, l.power*level, l.open) end
    end
end

return Scenery

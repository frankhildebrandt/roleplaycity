-- From the project root: luajit scripts/island/export.lua out/Inselkarte.html
package.path = "./?.lua;./?/init.lua;" .. package.path
local atlas = require("games.linden.island.atlas")
local map = require("scripts.island.map")
local places = require("scripts.island.places")
local relief = require("scripts.island.relief")
local destination = assert(arg[1], "Usage: luajit scripts/island/export.lua <output.html>")

local function escape(value)
    return (value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function read(name)
    local file = assert(io.open("scripts/island/" .. name, "rb"))
    local source = assert(file:read("*a"))
    file:close()
    return source
end

local b = atlas.bounds
local seconds = math.floor(atlas.journey.minutes * 60 + 0.5)
local parts = {
    name = escape(atlas.name),
    distance = ("%.2f"):format(atlas.journey.meters / 1000):gsub("%.", ","),
    duration = ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60),
    stopCount = tostring(#atlas.stops), plotCount = tostring(#atlas.plots),
    bounds = ("%g %g %g %g"):format(b.left - 825, b.top - 140, b.right - b.left + 1650, b.bottom - b.top + 770),
    shore = map.shore(), relief = relief(), buildings = map.footprints(), ports = map.ports(escape),
    css = read("style.css"), script = read("controls.js"),
}
for _, kind in ipairs({"main", "local", "street", "trail"}) do parts[kind] = map.roads(kind, escape) end
parts.profile, parts.peak = map.profile()
parts.stops, parts.stopRows, parts.stopOptions = places(atlas.stops, escape)
parts.plots, parts.plotRows, parts.plotOptions, parts.parcels = places(atlas.plots, escape)

local document = read("template.html"):gsub("{{(%w+)}}", function(key)
    return assert(parts[key], "Unknown template field " .. key)
end)
local output = assert(io.open(destination, "wb"))
assert(output:write(document))
assert(output:close())
print(("%s · %d bytes"):format(destination, #document))

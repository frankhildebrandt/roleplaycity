-- Offline only. Keep proposals out of the game atlas, routing and shipped assets.
package.path = "./?.lua;./?/init.lua;" .. package.path
local atlas = require("games.linden.island.atlas")
local map = require("scripts.island.map")
local sites = require("scripts.island.plan.sites")
local target = assert(arg[1], "luajit scripts/island/plan/export.lua out/Ortsplan.html")
require("scripts.island.plan.check")(sites)

local function read(name)
    local f = assert(io.open("scripts/island/plan/" .. name, "rb"))
    local contents = assert(f:read("*a"))
    f:close()
    return contents
end

local function escape(value)
    return (tostring(value):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function plots()
    local items = {}
    for i, p in ipairs(atlas.plots) do
        items[i] = ('<rect x="%g" y="%g" width="%g" height="%g"><title>%s · %s</title></rect>'):format(
            p.x-p.w/2, p.z-p.d/2, p.w, p.d, p.id, escape(p.name))
    end
    return table.concat(items)
end

local function locations()
    local items = {}
    for i, s in ipairs(sites) do
        local tags = {}
        for _, name in ipairs({"id", "slug", "issue", "phase", "kind", "area", "x", "z", "yaw",
                               "w", "d", "rooms", "scene", "hits"}) do
            tags[#tags+1] = ('data-%s="%s"'):format(name, escape(s[name]))
        end
        items[i] = ('<option value="%s" %s data-rise="%.1f">%s</option>'):format(
            s.id, table.concat(tags, " "), s.rise, escape(s.name))
    end
    return table.concat(items, "\n")
end

local parts = {
    shore = map.shore(), blocks = map.footprints(), plots = plots(), options = locations(),
    css = read("plan.css"), script = read("plan.js"),
}
for _, kind in ipairs({"main", "local", "street", "trail"}) do parts[kind] = map.roads(kind, escape) end
local document = read("plan.html"):gsub("{{(%w+)}}", function(key) return assert(parts[key], key) end)
local output = assert(io.open(target, "wb"))
assert(output:write(document))
assert(output:close())
print(("%s · %d bytes"):format(target, #document))

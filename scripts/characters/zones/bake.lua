local Finish = require("games.linden.closet.finish")
local Library = require("scripts.characters.zones.library")
local Look = require("games.linden.character.look")
local Zoning = require("games.linden.character.zoning")

-- Derive from the finished meshes which cuts offer a trim, an accent and fittings.
-- "build/roleplaycity test zones write" stores the result as games/linden/closet/zone_table.lua.
local flags = {main = 1, trim = 2, accent = 4, metal = 8}
local zones = {[1] = "trim", [2] = "accent", [3] = "accent", [4] = "metal", [5] = "accent", [10] = "accent",
               [11] = "accent", [12] = "accent", [13] = "accent"}
-- Fewer corners than this on one body are a leftover nobody would find in the mirror.
local least = 24

local function tally(meshes, open)
    local corners = {}
    for _, mesh in ipairs(meshes) do
        local body = mesh.path:find("female", 1, true) and 2 or 1
        local owned, base = Zoning.owner(mesh.name)
        for role, count in pairs(owned and open(mesh.path):roles(mesh.name) or {}) do
            local zone = role == 0 and base ~= "main" and base or zones[role]
            if zone then
                corners[zone] = corners[zone] or {0, 0}
                corners[zone][body] = corners[zone][body] + count
            end
        end
    end
    return corners
end

local function digit(meshes, open)
    if not meshes or #meshes == 0 then return "0" end
    local value = flags.main
    for zone, count in pairs(tally(meshes, open)) do
        if math.min(count[1], count[2]) >= least then value = value + flags[zone] end
    end
    return ("%x"):format(value)
end

return function(cuts)
    local libraries, lines = {}, {}
    local function open(path)
        libraries[path] = libraries[path] or Library.open(path)
        return libraries[path]
    end
    for _, slot in ipairs(Finish.slots) do
        local digits = {}
        for cut = 1, Look.limits[slot[1]] do digits[cut] = digit(cuts[slot[1]][cut], open) end
        lines[#lines + 1] = ('    %s = "%s",\n'):format(slot[1], table.concat(digits))
    end
    return "-- Written by scripts/characters/zones/bake.lua. One digit per cut: 1 main cloth, 2 trim, 4 accent, 8 fittings.\n"
        .. "return {\n" .. table.concat(lines) .. "}\n"
end

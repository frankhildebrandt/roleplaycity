local Codec = require("games.linden.economy.codec")
local limit = require("engine.profiles").limit
-- The bags of a square of the island in one record next to the profiles: a line with place and content for each.
local Cells = {size = 50}
local header, floor = "ground1\n", math.floor

function Cells.index(x, z)
    return floor(x / Cells.size), floor(z / Cells.size)
end

function Cells.name(i, j)
    return ("@%d:%d"):format(i, j)
end

function Cells.line(spot, bag)
    return ("%.2f %.2f %.2f %d %s\n"):format(spot.x, spot.z, spot.yaw, spot.floor, Codec.encode(bag))
end

-- The record with one entry replaced, added or, without a line, removed. Nothing if the square is full.
function Cells.encode(entries, key, line)
    local lines = {header}
    for other, entry in pairs(entries) do
        if other ~= key then lines[#lines+1] = entry.line end
    end
    lines[#lines+1] = line
    table.sort(lines, function(a, b) return a == header or b ~= header and a < b end)
    local data = table.concat(lines)
    return #data <= limit and data or nil
end

local function read(line)
    local x, z, yaw, level, code = line:match("^(%-?%d+%.%d%d) (%-?%d+%.%d%d) (%-?%d%.%d%d) ([0-6]) (%S+)\n$")
    local bag = code and Codec.decode(code)
    if not bag or not bag.slots then return end
    local spot = {x = tonumber(x), z = tonumber(z), yaw = tonumber(yaw), floor = tonumber(level)}
    return bag.key, {spot = spot, bag = bag, line = line, revision = 1}
end

-- A single broken line makes the whole square unreadable, so nothing in it is ever overwritten.
function Cells.decode(data)
    if data:sub(1, #header) ~= header then return end
    local entries = {}
    for line in data:sub(#header + 1):gmatch("[^\n]*\n?") do
        if line ~= "" then
            local key, entry = read(line)
            if not key or entries[key] then return end
            entries[key] = entry
        end
    end
    return entries
end

return Cells

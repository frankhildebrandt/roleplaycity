local Goods = require("games.linden.economy.goods")
-- The client's list of the bags that lie nearby, by name.
local Nearby = {actions = {}}

local function read(line)
    local key, id, x, z, yaw, floor =
        line:match("^%+([%w_%-]+) (%a+) (%-?%d+%.%d%d) (%-?%d+%.%d%d) (%-?%d%.%d%d) ([0-6])$")
    if not key or not Goods[id] or not Goods[id].rank then return end
    return key, {id = id, x = tonumber(x), z = tonumber(z), yaw = tonumber(yaw), floor = tonumber(floor)}
end

function Nearby.actions.ground(inbox, data)
    for line in data:gmatch("[^\n]+") do
        local key, spot = read(line)
        if key then inbox.ground[key] = spot
        elseif line:sub(1, 1) == "-" then inbox.ground[line:sub(2)] = nil end
    end
end

return Nearby

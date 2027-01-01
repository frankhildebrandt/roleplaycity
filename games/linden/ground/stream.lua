-- Tell each player about the bags nearby: only kind, place and name, never the content.
local Stream = {radius = 70, margin = 15, page = 120}

local function line(key, entry)
    local spot = entry.spot
    return ("+%s %s %.2f %.2f %.2f %d"):format(key, entry.bag.id, spot.x, spot.z, spot.yaw, spot.floor)
end

-- Collect what has appeared, moved or vanished since the last message.
local function changes(ground, player)
    local lines, near = {}, {}
    player.spotted = player.spotted or {}
    local known = player.spotted
    ground:around(player.x, player.z, Stream.radius + Stream.margin, function(key, entry)
        near[key] = entry.spot
        local distance = (entry.spot.x - player.x)^2 + (entry.spot.z - player.z)^2
        if known[key] ~= entry.spot and distance <= Stream.radius^2 and #lines < Stream.page then
            known[key], lines[#lines+1] = entry.spot, line(key, entry)
        end
    end)
    for key, spot in pairs(known) do
        if not near[key] and #lines < 2*Stream.page then known[key], lines[#lines+1] = nil, "-" .. key end
    end
    return lines
end

function Stream.update(exchange, player)
    if player.managed and not player.created then return end
    local lines = changes(exchange.ground, player)
    if #lines > 0 then exchange.send(player.id, "ground " .. table.concat(lines, "\n")) end
end

return Stream

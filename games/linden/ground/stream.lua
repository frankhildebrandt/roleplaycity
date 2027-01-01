local Backlog = require("games.linden.ground.backlog")
local Cells = require("games.linden.ground.cells")
-- Tell each player about the bags nearby: only kind, place and name, never the content. Everybody keeps the squares
-- around them with the version they have seen in full, so a square without news costs nothing.
local Stream = {radius = 70, margin = 15, page = 120}

local function line(key, entry)
    local spot = entry.spot
    return ("+%s %s %.2f %.2f %.2f %d"):format(key, entry.bag.id, spot.x, spot.z, spot.yaw, spot.floor)
end

local function learn(view, seen, key, spot)
    view.known[key], seen.spots[key] = spot, spot
end

-- Returns whether the player has to hear of it. A bag that lies in another square by now is only dropped from this one.
local function forget(view, seen, key)
    local current = view.known[key] == seen.spots[key]
    seen.spots[key] = nil
    if current then view.known[key] = nil end
    return current
end

-- The squares in range that have news, the closest first, and all others the player still knows from before.
local function survey(ground, player, view)
    local news, left = {}, {}
    for name, seen in pairs(view.squares) do left[name] = seen end
    ground:squares(player.x, player.z, Stream.radius + Stream.margin, function(cell, name, distance)
        local seen = view.squares[name]
        if not seen and distance > Stream.radius then return end
        if not seen then
            seen = {cell = cell, spots = {}}
            view.squares[name] = seen
        end
        if seen.left then seen.left, seen.version = nil, nil end
        left[name] = nil
        if seen.version ~= ground:version(name) then news[#news+1] = {name = name, seen = seen, distance = distance} end
    end)
    table.sort(news, function(a, b) return a.distance < b.distance end)
    return news, left
end

-- Name the bags of a square that are gone from this cell, as far as the message has room. Returns whether that was all.
local function clear(view, seen, cell, lines)
    for key in pairs(seen.spots) do
        if not cell[key] then
            if #lines >= 2*Stream.page then return false end
            if forget(view, seen, key) then lines[#lines+1] = "-" .. key end
        end
    end
    return true
end

-- Put everything new in a square on the backlog. From then on the square counts as seen.
local function search(ground, backlog, square)
    local seen = square.seen
    for key, entry in pairs(seen.cell) do
        if seen.spots[key] ~= entry.spot then backlog:add(entry.spot, {seen = seen, key = key}) end
    end
    backlog.squares[#backlog.squares+1], seen.version = seen, ground:version(square.name)
end

-- Somebody who moves on gets the closest bags of the new place first.
local function renew(player, view)
    local backlog = view.backlog
    if backlog and backlog.count > 0 and backlog:outdated(player.x, player.z) then
        for _, seen in ipairs(backlog.squares) do seen.version = nil end
    elseif backlog and backlog.count > 0 then
        return
    end
    view.backlog = Backlog.new(player.x, player.z)
end

-- Add a page of bags, the closest first. A square is only searched once nothing closer is left on the backlog.
local function page(ground, view, news, lines)
    local backlog, sent, index = view.backlog, 0, 1
    while sent < Stream.page do
        local ring, square = backlog:ring(), news[index]
        if square and (not ring or square.distance < ring + 1) then
            search(ground, backlog, square)
            index = index + 1
        elseif ring then
            local item = backlog:take()
            local seen, entry = item.seen, item.seen.cell[item.key]
            if not seen.left and entry and seen.spots[item.key] ~= entry.spot then
                learn(view, seen, item.key, entry.spot)
                lines[#lines+1], sent = line(item.key, entry), sent + 1
            end
        else
            return
        end
    end
end

-- Collect what has appeared, moved or vanished since the last message.
local function changes(ground, player, view)
    local lines = {}
    renew(player, view)
    local news, left = survey(ground, player, view)
    local ready = {}
    for _, square in ipairs(news) do
        if clear(view, square.seen, square.seen.cell, lines) then ready[#ready+1] = square end
    end
    for name, seen in pairs(left) do
        seen.left = true
        if clear(view, seen, {}, lines) then view.squares[name] = nil end
    end
    page(ground, view, ready, lines)
    return lines
end

function Stream.update(exchange, player)
    if player.managed and not player.created then return end
    player.spotted = player.spotted or {known = {}, squares = {}}
    local lines = changes(exchange.ground, player, player.spotted)
    if #lines > 0 then exchange.send(player.id, "ground " .. table.concat(lines, "\n")) end
end

-- Pass on the one bag that has just been laid down or picked up here, without a look at the others.
function Stream.tell(exchange, player, key, spot)
    local ground, view = exchange.ground, player.spotted
    local name = Cells.name(Cells.index(spot.x, spot.z))
    local seen = view and view.squares[name]
    if not seen then
        if (spot.x - player.x)^2 + (spot.z - player.z)^2 <= Stream.radius^2 then Stream.update(exchange, player) end
        return
    end
    local entry, complete = seen.cell[key], seen.version == ground:version(name) - 1
    if entry then
        learn(view, seen, key, entry.spot)
        exchange.send(player.id, "ground " .. line(key, entry))
    elseif seen.spots[key] and forget(view, seen, key) then
        exchange.send(player.id, "ground -" .. key)
    end
    if complete then seen.version = ground:version(name) end
end

return Stream

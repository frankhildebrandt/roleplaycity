local Layer = require("games.linden.tattoos.layer")
local Ink = require("games.linden.tattoos.codec")
local Painting = require("games.linden.tattoos.painting")
local Stream = {}
local pageBytes = Layer.bytes * Layer.batch

local function visible(viewer, owner)
    if viewer == owner then return true end
    return owner.ink and not owner.hidden and owner.state.floor == viewer.state.floor
        and (owner.x - viewer.x)^2 + (owner.z - viewer.z)^2 <= 24^2
end

-- Carry the prefix checksum with the missing entries. Only the first packet needs the legacy base.
function Stream.send(exchange, viewer, owner, budget)
    local book, id = owner.book, owner.id
    local cursor = viewer.readers[id]
    if not visible(viewer, owner) then
        if not cursor then return 0 end
        viewer.readers[id] = nil
        exchange.send(viewer.id, "inkx " .. id .. " " .. cursor.token)
        return 1
    end
    local base = ""
    if not cursor or cursor.token ~= book.token then
        cursor = {token = book.token, offset = 0}
        viewer.readers[id], base = cursor, book.base
    elseif cursor.offset == book.count then
        return 0
    end
    local first = math.floor(cursor.offset / Layer.batch) + 1
    local pages = math.min(budget or 3, base ~= "" and 2 or 3)
    local last = math.min(#book.pages, first + pages - 1)
    local data = table.concat(book.pages, "", first, last):sub(cursor.offset % Layer.batch * Layer.bytes + 1)
    local checksum = book.checks[last] or Layer.initial
    exchange.send(viewer.id, ("inkp %d %d %.0f %.0f %08x %s %s"):format(
        id, book.token, cursor.offset, book.count, checksum, base, data))
    cursor.offset = cursor.offset + #data / Layer.bytes
    return math.max(1, last - first + 1)
end

-- Each viewer has one shared allowance. A lone journal may borrow the unused second round.
function Stream.update(exchange, viewer)
    if not viewer.readers then return end
    local owners, budget, packets = exchange.painted, 6, 4
    local id = next(owners, owners[viewer.cursor] and viewer.cursor or nil) or next(owners)
    if not id then return end
    local first, pending = id, nil
    repeat
        local used = Stream.send(exchange, viewer, owners[id], budget)
        if used > 0 then
            budget, packets = budget - used, packets - 1
            local cursor = viewer.readers[id]
            if cursor and cursor.offset < owners[id].book.count then pending = owners[id] end
        end
        viewer.cursor = id
        id = next(owners, id) or next(owners)
    until id == first or budget == 0 or packets == 0
    if pending and budget > 0 and packets > 0 then Stream.send(exchange, viewer, pending, budget) end
end

-- Keep incomplete journals private. Validate every page before painting any of the packet.
local function receive(inbox, id, token, body)
    local offset, total, hash, base, data = body:match("^ (%d+) (%d+) (%x%x%x%x%x%x%x%x) ([%w_%-]*) ([%w_%-]*)$")
    if not offset or #offset > 13 or #total > 13 or total:match("^0%d") then return end
    offset, total = tonumber(offset), tonumber(total)
    local stream = inbox.streams[id]
    local first = not stream or token ~= stream.token
    if first then
        if offset ~= 0 or stream and token < stream.token or not Ink.valid(base) then return end
        stream = {token = token, loaded = 0, check = Layer.initial, base = base}
    elseif base ~= "" or offset ~= stream.loaded or total < stream.count or data == "" then
        return
    end
    local upto = offset + #data / Layer.bytes
    if upto > total or #data > 3 * pageBytes or (data == "" and total ~= 0) then return end
    local check = Layer.check(stream.check, data)
    if check ~= tonumber(hash, 16) then return end
    for start = 1, #data, pageBytes do
        if not Layer.page(data:sub(start, start + pageBytes - 1)) then return end
    end
    if first then
        Painting.forget(inbox, id)
        inbox.streams[id] = stream
    end
    stream.count, stream.loaded, stream.check = total, upto, check
    Painting.append(inbox, id, stream, data)
end

function Stream.receive(inbox, data)
    if #data > 1148 then return end
    local kind, id, token, body = data:match("^ink([px]) (%d+) (%d+)(.*)$")
    if not kind or #id > 3 or #token > 13 then return end
    id, token = tonumber(id), tonumber(token)
    if id < 1 or id > 128 or token < 1 then return end
    local stream = inbox.streams[id]
    if kind == "p" then
        receive(inbox, id, token, body)
    elseif stream and stream.token == token and body == "" then
        Painting.forget(inbox, id)
    end
    return true
end

return Stream

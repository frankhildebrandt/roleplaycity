local Layer = require("games.linden.tattoos.layer")
local Ink = require("games.linden.tattoos.codec")
local Stream = {}

local function visible(viewer, owner)
    if viewer == owner then return true end
    return owner.ink and owner.state.floor == viewer.state.floor
        and (owner.x-viewer.x)^2 + (owner.z-viewer.z)^2 <= 24^2
end

-- Reliable events are ordered. Readers keep the committed prefix when only a suffix changes.
function Stream.send(exchange, viewer, owner)
    local book, id = owner.book, owner.id
    local cursor = viewer.readers[id]
    if not visible(viewer, owner) then
        if cursor then
            viewer.readers[id] = nil
            exchange.send(viewer.id, "inkx " .. id .. " " .. cursor.token)
            return true
        end
        return false
    end
    if not cursor or cursor.token ~= book.token then
        cursor = {token=book.token, offset=0}
        viewer.readers[id] = cursor
    end
    local changed = cursor.total ~= book.count
    if changed then
        exchange.send(viewer.id, ("inks %d %d %.0f %08x %s"):format(id, book.token, book.count, book.sum, book.base))
        cursor.total = book.count
    end
    if cursor.offset == cursor.total then return changed end
    local index = math.floor(cursor.offset/Layer.batch)+1
    local data = book.pages[index]:sub(cursor.offset%Layer.batch*Layer.bytes+1)
    exchange.send(viewer.id, ("inkp %d %d %.0f %08x %s"):format(id, book.token, cursor.offset, book.checks[index], data))
    cursor.offset = cursor.offset + #data/Layer.bytes
    return true
end

-- Bound work per viewer and rotate through busy owners. Never scan empty crowds.
function Stream.update(exchange, viewer)
    if not viewer.readers then return end
    local owners, budget = exchange.painted, 4
    local id = next(owners, owners[viewer.cursor] and viewer.cursor or nil) or next(owners)
    local first = id
    if not first then return end
    repeat
        if Stream.send(exchange, viewer, owners[id]) then budget = budget-1 end
        viewer.cursor = id
        id = next(owners, id) or next(owners)
    until id == first or budget == 0
end

local function publish(inbox, id, stream)
    if stream.loaded ~= stream.count or stream.check ~= stream.sum then return end
    inbox.ink[id] = {base=stream.base, count=stream.count, token=stream.token, canvas=stream.canvas}
end

local function header(inbox, id, token, body)
    local n, hash, base = body:match("^(%d+) (%x%x%x%x%x%x%x%x) ([%w_%-]*)$")
    if not n or #n > 13 or n:match("^0%d") or not Ink.valid(base) then return end
    if n == "0" and tonumber(hash, 16) ~= Layer.initial then return end
    local stream = inbox.streams[id]
    if stream and stream.token > token then return end
    if not stream or stream.token ~= token then
        stream = {token=token, loaded=0, check=Layer.initial, base=base}
        inbox.streams[id], inbox.ink[id] = stream, nil
    end
    if stream.base ~= base or tonumber(n) <= (stream.count or -1) then return end
    stream.count, stream.sum = tonumber(n), tonumber(hash, 16)
    publish(inbox, id, stream)
end

local function page(inbox, id, stream, body)
    local offset, hash, data = body:match("^(%d+) (%x%x%x%x%x%x%x%x) (.+)$")
    if tonumber(offset) ~= stream.loaded or not Layer.page(data) then return end
    local total = stream.loaded + #data/Layer.bytes
    if total > stream.count then return end
    local check = Layer.check(stream.check, data)
    if check ~= tonumber(hash, 16) or total == stream.count and check ~= stream.sum then return end
    if InkCanvas then
        stream.canvas = stream.canvas or InkCanvas.new()
        if not stream.canvas:append(data) then return end
    end
    stream.loaded, stream.check = total, check
    publish(inbox, id, stream)
end

function Stream.receive(inbox, data)
    if #data > 416 then return end
    local kind, id, token, body = data:match("^ink([spx]) (%d+) (%d+)(.*)$")
    if not kind or #id > 3 or #token > 13 then return end
    id, token = tonumber(id), tonumber(token)
    if id < 1 or id > 128 or token < 1 then return end
    local stream = inbox.streams[id]
    if kind == "s" and body:sub(1,1) == " " then
        header(inbox, id, token, body:sub(2))
    elseif stream and stream.token == token then
        if kind == "x" and body == "" then inbox.streams[id], inbox.ink[id] = nil, nil end
        if kind == "p" and body:sub(1,1) == " " then page(inbox, id, stream, body:sub(2)) end
    end
    return true
end

return Stream

local Ink = require("games.linden.tattoos.codec")
local Layer = require("games.linden.tattoos.layer")
local Journal = {}

-- The old profile field remains the immutable base plus a committed byte prefix.
local function parse(code)
    if Ink.valid(code) then return code, 0, Layer.initial end
    if type(code) ~= "string" or #code > 360 then return end
    local base, count, sum = code:match("^([%w_%-]*)@(%d+)%.(%x%x%x%x%x%x%x%x)$")
    if count and #count == 13 and tonumber(count) > 0 and Ink.valid(base) then
        return base, tonumber(count), tonumber(sum, 16)
    end
end

function Journal.valid(code)
    return parse(code) ~= nil
end

local function path(store, player)
    if store and store.path then
        local file = store:path(player.name)
        if file then return file .. ".ink" end
    end
end

local function read(file, book, count, expected)
    while book.count < count do
        local n = math.min(count-book.count, Layer.batch)
        local data = file:read(n*Layer.bytes)
        if not data or #data ~= n*Layer.bytes or not Layer.page(data) then return false end
        book.pages[#book.pages+1] = data
        book.count, book.sum = book.count+n, Layer.check(book.sum, data)
        book.checks[#book.pages] = book.sum
    end
    return book.sum == expected
end

function Journal.load(player, store)
    local base, count, sum = parse(player.ink or "")
    if not base then return false end
    local book = {base=base, count=0, sum=Layer.initial, pages={}, checks={}}
    if count > 0 and store and not store.path then
        local saved = store.ink and store.ink[player.name]
        if not saved or saved.sum ~= sum or saved.count ~= count then return false end
        book.pages, book.checks, book.count, book.sum = saved.pages, saved.checks, count, sum
    elseif count > 0 then
        local name = path(store, player)
        local file = name and io.open(name, "rb")
        if not file then return false end
        local ok = read(file, book, count, sum)
        if not file:close() or not ok then return false end
    end
    player.book = book
    return true
end

-- A failed profile replacement leaves an uncommitted tail. Overwrite it at the next attempt.
local function write(store, player, offset, data)
    local name = path(store, player)
    if not name then return false end
    if offset == 0 then os.remove(name) end
    local file = io.open(name, offset == 0 and "wbx" or "r+b")
    if not file then return false end
    local size = file:seek("end")
    local written = size and size >= offset and file:seek("set", offset) and file:write(data)
    return file:close() and written
end

function Journal.discard(store, player)
    local name = path(store, player)
    if name then os.remove(name) end
    if store and store.ink then store.ink[player.name] = nil end
end

-- Put the tattoos of a dead figure aside under a label.
function Journal.archive(store, player, label)
    local name = path(store, player)
    if name then os.rename(name, name .. "." .. label) end
    if store and store.ink then store.ink[player.name] = nil end
end

-- Several stencils may cross a page border. Every page keeps the checksum at its own end.
local function append(book, data)
    local first = 1
    while first <= #data do
        local i = math.floor(book.count/Layer.batch)+1
        local part = data:sub(first, first+(Layer.batch-book.count%Layer.batch)*Layer.bytes-1)
        book.pages[i] = (book.pages[i] or "") .. part
        book.count, book.sum = book.count+#part/Layer.bytes, Layer.check(book.sum, part)
        book.checks[i], first = book.sum, first+#part
    end
end

function Journal.commit(profiles, player, data)
    local book, before = player.book, player.ink
    local sum
    if data then
        if profiles and profiles.store.path and not write(profiles.store, player, book.count*Layer.bytes, data) then
            return false
        end
        sum = Layer.check(book.sum, data)
        player.ink = ("%s@%013d.%08x"):format(book.base, book.count+#data/Layer.bytes, sum)
    else
        player.ink = nil
    end
    if profiles and not profiles:save(player) then
        player.ink = before
        return false
    end
    if data then
        append(book, data)
        if profiles and not profiles.store.path then
            local store = profiles.store
            store.ink = store.ink or {}
            store.ink[player.name] = {pages=book.pages, checks=book.checks, count=book.count, sum=sum}
        end
    else
        if profiles then Journal.discard(profiles.store, player) end
        Journal.load(player)
    end
    return true
end

return Journal

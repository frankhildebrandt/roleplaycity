-- What the client of a game master knows: `inbox.direction` exists only while the server allows the tools. It lists the
-- changes in effect, the prepared scenes and the log. "answer" counts the replies, so the menu sees a new one.
local Orders = require("games.linden.gamemaster.orders")
local Wire = require("games.linden.records.wire")
local Inbox = {actions = {}}
local parts = {}

-- Whether the own figure is hidden. Hiding others have no key.
function Inbox.hidden(inbox)
    for _, entry in ipairs(inbox.direction and inbox.direction.running or {}) do
        if entry.key == "hide" then return true end
    end
    return false
end

function parts.on(inbox)
    inbox.direction = {running = {}, scenes = {}, log = {}, answer = 0}
end

function parts.off(inbox) inbox.direction = nil end

-- The part behind the first line, as rows.
local function rows(detail)
    return detail ~= "" and Wire.split(detail, "\n") or {}
end

-- `key` ends the change with "stop <key>". It is missing for a guest role or a hidden figure of
-- somebody else.
function parts.running(inbox, detail)
    local list = {}
    for i, line in ipairs(rows(detail)) do
        local key, seconds, by, order = line:match("^([^\t]+)\t(%d+)\t([^\t]+)\t(.+)$")
        order = order and Orders.read(order)
        if not order then return end
        list[i] = {key = key ~= "-" and key or nil, stop = clock.now() + tonumber(seconds), by = by, order = order}
    end
    inbox.direction.running = list
end

function parts.scenes(inbox) inbox.direction.scenes = {} end

local function find(inbox, id)
    for i, scene in ipairs(inbox.direction.scenes) do
        if scene.id == id then return i end
    end
end

-- A step keeps its line for "play" and "cut". An order of a later version has no meaning here.
function parts.scene(inbox, detail)
    local id, name, steps = detail:match("^(%d+)\n([^\n]+)\n?(.*)$")
    if not id then return end
    local scene = {id = tonumber(id), name = name, steps = {}}
    for i, line in ipairs(rows(steps)) do scene.steps[i] = {line = line, order = Orders.read(line)} end
    local list = inbox.direction.scenes
    list[find(inbox, scene.id) or #list + 1] = scene
end

function parts.gone(inbox, id)
    local index = find(inbox, tonumber(id))
    if index then table.remove(inbox.direction.scenes, index) end
end

-- `at` is the real time in seconds since 1970.
function parts.log(inbox, detail)
    local list = {}
    for i, line in ipairs(rows(detail)) do
        local at, name, deed = unpack(Wire.split(line, "\t"))
        list[i] = {at = tonumber(at), name = name, deed = deed}
    end
    inbox.direction.log = list
end

function parts.note(inbox, status)
    inbox.direction.note, inbox.direction.answer = status, inbox.direction.answer + 1
end

function Inbox.actions.direct(inbox, data)
    local part, detail = data:match("^(%l+)[ \n]?(.*)$")
    if parts[part] and (inbox.direction or part == "on") then parts[part](inbox, detail) end
end

return Inbox

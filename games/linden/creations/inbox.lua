-- What the client knows about the articles of the project leadership: every article, and for the leadership the answers
-- to its questions.
local Fields = require("games.linden.creations.fields")
local Log = require("games.linden.creations.log")
local Wire = require("games.linden.records.wire")
local Inbox = {actions = {}}

local function lines(data)
    local list = Wire.split(data, "\n")
    return table.remove(list, 1), list
end

-- New or changed articles. They arrive before any bag that could hold one. "created" is for the menu, the latest first.
function Inbox.actions.goods(inbox, data)
    local _, rows = lines(data)
    local known = {}
    for _, item in ipairs(inbox.created or {}) do known[item.index] = item end
    for _, line in ipairs(rows) do
        local item = Fields.parse(line)
        if item then
            known[item.index] = {index = item.index, retired = item.retired, good = Fields.apply(item)}
        end
    end
    inbox.created = {}
    for _, item in pairs(known) do inbox.created[#inbox.created + 1] = item end
    table.sort(inbox.created, function(a, b) return a.index > b.index end)
end

local function article(line)
    local index, revision, issued, retired, at, author, account, rest = line:match(
        "^(%d+)\t(%d+)\t(%d+)\t([01])\t(%d+)\t([^\t]*)\t([^\t]*)\t(.*)$")
    local item = index and Fields.read(rest)
    if not item then return end
    item.index, item.revision, item.issued = tonumber(index), tonumber(revision), tonumber(issued)
    item.retired, item.at, item.author, item.account = retired == "1", tonumber(at), author, account
    return item
end

local readers = {list = article, show = article, log = function(line) return Log:read(line) end}

-- An answer carries the number of its question, so that a late one cannot replace a newer one.
function Inbox.actions.creations(inbox, data)
    local head, rows = lines(data)
    local kind, request, more = head:match("^(%l+) (%d+) ([01])$")
    if not readers[kind] then return end
    local result = {request = tonumber(request), more = more == "1", rows = {}}
    for _, line in ipairs(rows) do
        if line ~= "" then result.rows[#result.rows + 1] = readers[kind](line) end
    end
    inbox.creations = inbox.creations or {}
    inbox.creations[kind] = result
end

return Inbox

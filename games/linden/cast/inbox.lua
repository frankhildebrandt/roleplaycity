-- What the client knows about the figures of its own account. `inbox.cast` exists only while the server offers the choice.
-- "answer" counts the replies, so the menu sees a new one.
local Wire = require("games.linden.records.wire")
local Inbox = {actions = {}}
local parts = {}

function parts.list(inbox)
    local previous = inbox.cast
    inbox.cast = {figures = {}, answer = previous and previous.answer or 0, note = previous and previous.note}
end

function parts.off(inbox) inbox.cast = nil end

function parts.more(inbox, detail)
    local figures = inbox.cast.figures
    for _, line in ipairs(Wire.split(detail, "\n")) do
        local number, name, main, here = line:match("^(%d+)\t([^\t]+)\t([01])\t([01])$")
        if number then figures[#figures + 1] = {number = number, name = name, main = main == "1", here = here == "1"} end
    end
end

function parts.note(inbox, status)
    inbox.cast.note, inbox.cast.answer = status, inbox.cast.answer + 1
end

function Inbox.actions.figure(inbox, data)
    local part, detail = data:match("^(%l+)[ \n]?(.*)$")
    if parts[part] and (inbox.cast or part == "list") then parts[part](inbox, detail) end
end

return Inbox

-- The conversations as the phone shows them. The server sends the last message of each one when the figure arrives and
-- the whole conversation once somebody opens it.
local Phonebook = require("games.linden.social.phonebook")
local Text = require("games.linden.social.text")
local Messages = {most = 64, patience = 10}

local kinds = {}

function kinds.text(value)
    return Text.valid(value) and {text = value}
end

function kinds.pin(value)
    local x, z = value:match("^(%-?%d+) (%-?%d+)$")
    x, z = tonumber(x), tonumber(z)
    return x and math.abs(x) <= 25000 and math.abs(z) <= 25000 and {x = x, z = z}
end

function kinds.card(value)
    local number, name = value:match("^(%d%d%d%d%d%d) (.+)$")
    return number and #name <= 64 and Text.valid(name) and {card = number, name = name}
end

local function decode(author, age, body)
    local kind, value = (body or ""):match("^(%a+) (.+)$")
    local entry = kinds[kind] and (author == "me" or author == "them") and kinds[kind](value)
    if not entry then return end
    entry.me, entry.at = author == "me", clock.now() - tonumber(age)
    return entry, value
end

local actions = {}

function actions.post(inbox, detail)
    local number, author, body = detail:match("^(%d+) (%a+) (.+)$")
    local contact = inbox.contacts[number]
    local entry, value = decode(author, 0, body)
    if not contact or not entry then return end
    if entry.me and entry.text and contact.pending == value then contact.pending, contact.draft = nil, "" end
    inbox:post(contact, entry)
end

function actions.last(inbox, detail)
    local number, unread, author, age, body = detail:match("^(%d+) (%d+) (%a+) (%d+) (.+)$")
    local contact, entry = inbox.contacts[number], decode(author, age, body)
    if not contact or not entry then return end
    contact.history, contact.unread, contact.partial = {entry}, math.min(Messages.most, tonumber(unread)), true
    Phonebook.touch(inbox, contact)
    if contact.unread == 0 then return end
    inbox:notify(contact.name, contact.unread == 1 and "Neue Nachricht" or contact.unread .. " neue Nachrichten", "thread", number)
end

-- Calls of this session only leave a note on this phone. It keeps its place between the messages.
local function insert(history, note)
    local place = #history + 1
    while place > 1 and history[place - 1].at > note.at do place = place - 1 end
    table.insert(history, place, note)
end

function actions.talk(inbox, detail)
    local number, first, lines = detail:match("^(%d+) (%d+)\n(.+)$")
    local contact = inbox.contacts[number]
    if not contact then return end
    local history, notes = {}, {}
    for _, entry in ipairs(contact.history) do
        if entry.status then notes[#notes + 1] = entry
        elseif first ~= "1" then history[#history + 1] = entry end
    end
    for line in lines:gmatch("[^\n]+") do
        history[#history + 1] = decode(line:match("^(%a+) (%d+) (.+)$"))
    end
    for _, note in ipairs(notes) do insert(history, note) end
    while #history > Messages.most do table.remove(history, 1) end
    contact.history, contact.partial = history, nil
end

function actions.wiped(inbox, number)
    local contact = inbox.contacts[number]
    if contact then contact.history, contact.unread, contact.partial = {}, 0, nil end
end

-- The server answers within five seconds. After ten there will be no answer, and the draft is free again.
function Messages.expire(inbox, contact)
    if contact.pending and clock.now() - contact.sentAt >= Messages.patience then
        inbox:receive("failed " .. contact.number .. " silent")
    end
end

-- While a conversation is open, ask for the part that is missing and tell the server what has been read.
function Messages.sync(hud, contact)
    if contact.unread > 0 then
        contact.unread = 0
        hud:send("read " .. contact.number)
    end
    local now = clock.now()
    if contact.partial and now - (contact.asked or -9) >= 3 then
        contact.asked = now
        hud:send("talk " .. contact.number)
    end
end

Messages.actions = actions
return Messages

-- Numbers this phone knows: the saved contact book and strangers who called, wrote or were dialled this session.
local Text = require("games.linden.social.text")
local Phones = require("games.linden.payphone.terms")
local Phonebook = {recent = 96}

local function forgettable(entry)
    return entry.stranger and not entry.slot and #entry.history == 0
end

-- Recent conversations come first. Only strangers who left without a word can fall off the end.
function Phonebook.touch(inbox, entry)
    local list = inbox.order
    for i, item in ipairs(list) do
        if item == entry then table.remove(list, i) break end
    end
    table.insert(list, 1, entry)
    if #list <= Phonebook.recent then return end
    for i = #list, 2, -1 do
        if forgettable(list[i]) then
            inbox.contacts[table.remove(list, i).number] = nil
            return
        end
    end
end

local function entry(inbox, number)
    local known = inbox.contacts[number]
    if known then return known end
    known = {number = number, name = number, history = {}, unread = 0, stranger = true}
    inbox.contacts[number] = known
    Phonebook.touch(inbox, known)
    return known
end

local function online(id)
    id = tonumber(id)
    return id and id > 0 and id or nil
end

-- A number that was typed in gets an entry as soon as somebody wants to use it.
function Phonebook.open(inbox, number)
    if number and number:match("^%d%d%d%d%d%d$") and number ~= inbox.number then return entry(inbox, number) end
end

-- Numbers of people have six digits, those of hotlines fewer.
function Phonebook.hotline(number)
    return #number < 6
end

-- What stands in for the number of somebody in a booth.
function Phonebook.booth(number)
    return number == Phones.number
end

-- Whom a call belongs to. A hotline has a name, but no page and no conversation.
function Phonebook.find(inbox, number)
    if Phonebook.booth(number) then return {number = number, name = Phones.name} end
    if not Phonebook.hotline(number) then return inbox.contacts[number] end
    for _, line in ipairs(inbox.lines or {}) do
        if line.number == tonumber(number) then return {number = number, name = line.name} end
    end
    return {number = number, name = "Hotline"}
end

-- Who a number is to this phone: the saved contact, or only the number. The server never tells the real name.
function Phonebook.person(inbox, number)
    return inbox.contacts[number] or {number = number, name = number}
end

-- Nobody knows whether a stranger is online before trying.
function Phonebook.reachable(known)
    return not known.blocked and (known.slot ~= nil or known.stranger == true)
end

-- Messages also reach people who are away.
function Phonebook.writable(known)
    return not known.blocked
end

function Phonebook.sorted(inbox)
    local list = {}
    for _, known in pairs(inbox.contacts) do
        if not known.stranger then list[#list + 1] = known end
    end
    table.sort(list, function(a, b)
        local left, right = a.name:lower(), b.name:lower()
        if left == right then return a.number < b.number end
        return left < right
    end)
    return list
end

local actions = {}

-- Whoever turned off calls from booths has them blocked like a number, but they are no contact.
function actions.contact(inbox, detail)
    local number, id, blocked, name = detail:match("^(%d+) (%d+) ([01]) (.+)$")
    if number and Phonebook.booth(number) then inbox.boothless = blocked == "1" return end
    if not name or #name > 64 or not Text.valid(name) then return end
    local known = entry(inbox, number)
    known.name, known.slot, known.blocked, known.stranger = name, online(id), blocked == "1" or nil, nil
end

function actions.stranger(inbox, detail)
    local number, id = detail:match("^(%d+) (%d+)$")
    if number then entry(inbox, number).slot = online(id) end
end

function actions.here(inbox, detail)
    local number, id = detail:match("^(%d+) (%d+)$")
    local known = inbox.contacts[number]
    if known then known.slot = online(id) end
end

function actions.gone(inbox, number)
    local known = inbox.contacts[number]
    if known then known.slot = nil end
end

function actions.forgot(inbox, number)
    local known = inbox.contacts[number]
    if known then known.stranger, known.blocked, known.name = true, nil, number end
end

Phonebook.actions = actions
return Phonebook

local Rules = require("games.linden.social.phone.rules")
local Groups = require("games.linden.social.phone.groups")
local History = require("games.linden.social.phone.history")
local Contacts = {}

-- Check both books again at confirmation. A failed write must never grant live access.
function Contacts.exchange(batch, a, b, consent)
    local left, right = batch:book(a, consent), batch:book(b, consent)
    if not left or not right then return "storage" end
    if left.blocked[b] or right.blocked[a] then return "offline" end
    if left.contacts[b] or right.contacts[a] then return "pending" end
    if Rules.count(left.contacts) >= Rules.contacts or Rules.count(right.contacts) >= Rules.contacts then return "full" end
    if not consent then return end
    local chat = History.new(a, left.name)
    History.add(chat, b, right.name)
    if not batch:start(a, b, chat) then return "storage" end
    left.contacts[b], right.contacts[a] = true, true
    if batch:commit() then return "storage" end
    local shared = {}
    for id, state in pairs(left.groups) do
        if state == true and right.groups[id] == true then shared[#shared+1] = id end
    end
    return nil, shared
end

function Contacts.restore(phone, player, number, chat)
    local peer = phone:active(number)
    if peer then
        peer.contacts[player.number], player.contacts[number] = player, peer
        phone.send(peer.id, ("buddy %s %d %s"):format(player.number, player.id, player.characterName))
    end
    phone.send(player.id, ("buddy %s %d %s"):format(number, peer and peer.id or 0, chat.members[number].name))
    History.restore(phone, player, number, chat)
end

local function forget(phone, a, b)
    local player = phone:active(a)
    if not player then return end
    local peer = player.contacts[b]
    if peer and player.call and player.call == peer.call then phone.calls:finish(player, "offline") end
    player.contacts[b], player.backlog[b] = nil, nil
    phone.send(player.id, "drop " .. b)
end

local function disconnect(batch, own, a, b, block)
    local other = batch:book(b, true)
    if not other or not other.contacts[a] or not batch:chat(a, b) then return "storage" end
    for id, sender in pairs(own.groups) do
        if sender == b and Groups.remove(batch, own, a, id) then return "storage" end
        if other.groups[id] == a and Groups.remove(batch, other, b, id) then return "storage" end
    end
    if block then own.blocked[b] = other.name end
    own.contacts[b], other.contacts[a] = nil, nil
    batch:close(a, b)
    batch:after(function()
        forget(batch.phone, a, b)
        forget(batch.phone, b, a)
    end)
end

function Contacts.block(batch, player, number)
    local book = batch:book(player.number, true)
    if not book then return "storage" end
    if not book.contacts[number] then return "offline" end
    if Rules.count(book.blocked) >= Rules.contacts then return "full" end
    if disconnect(batch, book, player.number, number, true) or batch:commit() then return "storage" end
    batch.phone.send(player.id, "blocked " .. number .. " " .. book.blocked[number])
end

function Contacts.unblock(batch, player, number)
    local book = batch:book(player.number, true)
    if not book then return "storage" end
    if not book.blocked[number] then return "offline" end
    book.blocked[number] = nil
    if batch:commit() then return "storage" end
    batch.phone.send(player.id, "unblocked " .. number)
end

-- Retire the previous generation as part of allocating the new number, even after a restart.
function Contacts.retire(batch, owner)
    local number, err = batch:lookup(owner)
    if not number then return err end
    local book = batch:book(number, true)
    if not book or book.owner ~= owner then return "storage" end
    for id in pairs(book.groups) do
        if Groups.remove(batch, book, number, id) then return "storage" end
    end
    for peer in pairs(book.contacts) do
        if disconnect(batch, book, number, peer) then return "storage" end
    end
    batch.changes["phone-" .. number] = {closed = true}
end

return Contacts

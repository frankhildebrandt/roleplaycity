local Archive = require("engine.archive")
local identity = require("games.linden.life.identity")
local Text = require("games.linden.social.text")
local Batch = require("games.linden.social.phone.batch")
local Rules = require("games.linden.social.phone.rules")
local Contacts = require("games.linden.social.phone.contacts")
local Groups = require("games.linden.social.phone.groups")
local History = require("games.linden.social.phone.history")
local Phone = {}
Phone.__index = Phone

function Phone.new(exchange)
    return setmetatable({
        archive = Archive.new(exchange.sim, "phone"), online = {},
        sim = exchange.sim, send = exchange.send, calls = exchange.calls,
    }, Phone)
end

function Phone:active(number)
    local line = self.online[number]
    local player = line and line.player
    if player and player.number == number and self.sim.players[player.id] == player then return player, line.book end
end

local function subscribe(batch, player)
    local owner = identity(player)
    local number, err, key = batch:lookup(owner)
    if err then return end
    if not number then
        if player.resetUsed and Contacts.retire(batch, identity({name = player.name})) then return end
        number = batch:register(owner, player.characterName, key)
        if not number or batch:commit() then return end
    end
    local book = batch:book(number)
    if book and book.owner == owner and book.name == player.characterName then return number, book end
end

-- Validate both sides of each relationship before exposing a single slot or restoring a log.
local function load(batch, number, book)
    local chats = {}
    for id in pairs(book.contacts) do
        local peer, chat = batch:book(id), batch:chat(number, id)
        if not peer or not peer.contacts[number] or not chat or id == number
            or book.blocked[id] or peer.blocked[number] or chat.members[id].name ~= peer.name
            or chat.members[number].name ~= book.name then return end
        chats[id] = chat
    end
    for id, state in pairs(book.groups) do
        local chat = batch:chat(number, id)
        if not chat or (state == true and (not chat.members[number] or chat.members[number].name ~= book.name))
            or state ~= true and (chat.invited[number] ~= state or not book.contacts[state]) then return end
        chats[id] = chat
    end
    return chats
end

-- Device lists prepend new rows. Deliver oldest first, keeping pending invitations at the top.
local function ordered(index, chats)
    local ids = {}
    for id in pairs(index) do ids[#ids+1] = id end
    table.sort(ids, function(a, b)
        if (index[a] == true) ~= (index[b] == true) then return index[a] == true end
        if chats[a].updated == chats[b].updated then return a < b end
        return chats[a].updated < chats[b].updated
    end)
    return ids
end

function Phone:join(player)
    if not player.created then return end
    if not Rules.name(player.characterName) then return self.send(player.id, "unavailable") end
    local batch = Batch.new(self)
    local number, book = subscribe(batch, player)
    local chats = number and load(batch, number, book)
    if not chats or self:active(number) then return self.send(player.id, "unavailable") end
    player.number, player.backlog = number, {}
    self.online[number] = {player = player, book = book}
    self.send(player.id, "number " .. number)
    self.send(player.id, "owner " .. book.name)
    for id, name in pairs(book.blocked) do self.send(player.id, "blocked " .. id .. " " .. name) end
    for _, id in ipairs(ordered(book.contacts, chats)) do Contacts.restore(self, player, id, chats[id]) end
    for _, id in ipairs(ordered(book.groups, chats)) do Groups.restore(self, player, id, chats[id], book) end
    History.step(self, player, Rules.history)
end

function Phone:leave(player)
    if self:active(player.number) == player then self.online[player.number] = nil end
    player.backlog = nil
end

function Phone:update(player)
    if player.backlog and next(player.backlog) then History.step(self, player, 16) end
end

function Phone:exchange(a, b, consent)
    return Contacts.exchange(Batch.new(self), a.number, b.number, consent)
end

function Phone:text(player, id, text)
    return History.send(Batch.new(self), player, id, text)
end

function Phone:command(player, data)
    local batch = Batch.new(self)
    local title = data:match("^group (.+)$")
    if title then return Groups.create(batch, player, Text.trim(title)) end
    local seen, count = data:match("^seen (g?%d+) (%d+)$")
    if seen and #count <= 9 then return History.read(batch, player, seen, tonumber(count)) end
    local verb, id, target = data:match("^(%a+) (g%d+) (%d+)$")
    if Rules.group(id) and Rules.number(target) then
        if verb == "invite" then return Groups.invite(batch, player, id, target) end
        if verb == "revoke" then return Groups.leave(batch, player, id, true, target) end
    end
    verb, id = data:match("^(%a+) (g?%d+)$")
    if Rules.group(id) then
        if verb == "accept" then return Groups.accept(batch, player, id) end
        if verb == "decline" then return Groups.leave(batch, player, id, true) end
        if verb == "leave" then return Groups.leave(batch, player, id, false) end
    elseif Rules.number(id) then
        if verb == "block" then return Contacts.block(batch, player, id) end
        if verb == "unblock" then return Contacts.unblock(batch, player, id) end
    end
end

return Phone

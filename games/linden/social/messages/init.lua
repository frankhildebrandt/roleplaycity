-- What two figures write to each other. Each side keeps its own copy of the conversation, so deleting one leaves the
-- other. Only the two owners ever receive the text, neither the files nor the team can ask for it.
local Outbox = require("games.linden.social.outbox")
local Messages = {most = 64, page = 24}
Messages.__index = Messages

-- Append a message to one copy. The oldest makes room and is returned.
local function add(self, owner, peer, entry)
    local book = self.books[owner] or {}
    local list = book[peer] or {}
    self.books[owner], book[peer], list[#list + 1] = book, list, entry
    return #list > Messages.most and table.remove(list, 1) or nil
end

-- Rows beyond the limit can only remain from a server that ended between two statements.
local function load(self, database)
    database:read(([[DELETE FROM messages USING (SELECT owner AS whose, id AS which,
        row_number() OVER (PARTITION BY owner, peer ORDER BY id DESC) AS place FROM messages) AS copies
        WHERE owner = whose AND id = which AND place > %d]]):format(Messages.most))
    for _, row in ipairs(database:read([[SELECT owner, peer, id, outgoing, unread, body, extract(epoch FROM sent_at)
        FROM messages ORDER BY id]])) do
        add(self, row[1], row[2], {id = tonumber(row[3]), out = row[4] == "t", unread = row[5] == "t", body = row[6],
                                   at = tonumber(row[7])})
        self.serial = tonumber(row[3])
    end
end

function Messages.new(exchange, database)
    local self = setmetatable({exchange = exchange, database = database, books = {}, serial = 0,
                               outbox = Outbox.new(exchange.sim, database, "DELETE FROM messages WHERE id = $1")}, Messages)
    if database then load(self, database) end
    return self
end

function Messages:write(sql, ...)
    if self.database then self.database:write(sql, ...) end
end

-- Without the database there is no promise to keep a message, so its author still has the draft.
local function refuse(self, post)
    local author = self.exchange.online[post.from]
    if not author then return end
    local text = post.body:sub(1, 5) == "text "
    self.exchange.send(author.id, (text and "failed " .. post.to .. " " or "error ") .. "storage")
end

-- Add one copy and show it to its owner. A phone may have been given up while the database was still writing.
local function deliver(self, owner, peer, entry)
    if not self.exchange.directory.numbers[owner] then return end
    local old = add(self, owner, peer, entry)
    if old then self:write("DELETE FROM messages WHERE owner = $1 AND id = $2", owner, old.id) end
    local player = self.exchange.online[owner]
    if not player then return end
    self.exchange:hint(player, peer)
    self.exchange.send(player.id, ("post %s %s %s"):format(peer, entry.out and "me" or "them", entry.body))
end

local function publish(self, post)
    deliver(self, post.from, post.to, {id = post.id, out = true, body = post.body, at = post.at})
    if post.muted then return end
    deliver(self, post.to, post.from, {id = post.id, unread = true, body = post.body, at = post.at})
end

-- Whoever is away still gets the message.
local function closed(self, player, number)
    local entry = player.phone.contacts[number]
    if entry and entry.blocked then return "blocked" end
    if number == player.number or not self.exchange.directory.numbers[number] then return "offline" end
end

local mine = "INSERT INTO messages (id, owner, peer, outgoing, unread, body, sent_at) VALUES ($1, $2, $3, true, false, $4, to_timestamp($5))"
local both = mine .. ", ($1, $3, $2, false, true, $4, to_timestamp($5))"

-- Nobody sees a message before the database has it. A blocked author keeps a copy as usual, and nothing tells them that
-- the other side never gets one. Returns the reason if it is refused at once.
function Messages:send(player, number, body)
    local reason = closed(self, player, number)
    if reason then return reason end
    self.serial = self.serial + 1
    local entry = self.exchange.directory.numbers[number].contacts[player.number]
    local post = {id = self.serial, from = player.number, to = number, body = body, at = clock.unix(),
                  muted = entry and entry.blocked}
    return self.outbox:send(post.id, function(stored)
        if stored then publish(self, post) else refuse(self, post) end
    end, (post.muted and mine or both) .. " ON CONFLICT DO NOTHING", post.id, post.from, post.to, body, ("%.0f"):format(post.at))
end

function Messages:update()
    self.outbox:update()
end

local function describe(entry)
    return ("%s %d %s"):format(entry.out and "me" or "them", math.max(0, math.floor(clock.unix() - entry.at)), entry.body)
end

local function unread(list)
    local count = 0
    for _, entry in ipairs(list) do count = count + (entry.unread and 1 or 0) end
    return count
end

-- A phone begins with the last message of every conversation, the latest at the end. The rest follows on request.
function Messages:join(player)
    local talks = {}
    for peer, list in pairs(self.books[player.number] or {}) do talks[#talks + 1] = {peer = peer, list = list} end
    table.sort(talks, function(a, b) return a.list[#a.list].id < b.list[#b.list].id end)
    for _, talk in ipairs(talks) do
        self.exchange:hint(player, talk.peer)
        self.exchange.send(player.id, ("last %s %d %s"):format(talk.peer, unread(talk.list), describe(talk.list[#talk.list])))
    end
end

local function conversation(self, player, number)
    local book = self.books[player.number]
    return book and book[number]
end

-- The whole conversation in pages, the oldest message first. Each page names the place of its first message.
function Messages:open(player, number)
    local list = conversation(self, player, number) or {}
    for first = 1, #list, Messages.page do
        local lines = {("talk %s %d"):format(number, first)}
        for i = first, math.min(#list, first + Messages.page - 1) do lines[#lines + 1] = describe(list[i]) end
        self.exchange.send(player.id, table.concat(lines, "\n"))
    end
end

function Messages:read(player, number)
    local list = conversation(self, player, number)
    if not list or unread(list) == 0 then return end
    for _, entry in ipairs(list) do entry.unread = nil end
    self:write("UPDATE messages SET unread = false WHERE owner = $1 AND peer = $2 AND id <= $3 AND unread",
        player.number, number, list[#list].id)
end

-- Delete the own copy for good. A message that is still on its way comes afterwards and stays. The phone also drops its
-- notes of calls, even if nobody ever wrote.
function Messages:wipe(player, number)
    local list = conversation(self, player, number)
    if list then
        self.books[player.number][number] = nil
        self:write("DELETE FROM messages WHERE owner = $1 AND peer = $2 AND id <= $3", player.number, number, list[#list].id)
    end
    self.exchange.send(player.id, "wiped " .. number)
end

-- The database already removed the copies together with the number. Those of the others stay with them.
function Messages:purge(number)
    self.books[number] = nil
end

return Messages

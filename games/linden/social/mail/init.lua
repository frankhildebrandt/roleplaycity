-- Packet Row, the mail between figures. Author and reader each own a copy, so deleting one leaves the other. Nobody
-- learns the phone number behind an address or the name of the figure.
local Address = require("games.linden.social.mail.address")
local Letter = require("games.linden.social.mail.letter")
local Outbox = require("games.linden.social.outbox")
local Wire = require("games.linden.records.wire")
local Mail = {most = 50, pause = 20 * 60}
Mail.__index = Mail

local function box(self, owner)
    local mine = self.boxes[owner] or {["in"] = {}, out = {}}
    self.boxes[owner] = mine
    return mine
end

-- Put a mail into one box. The oldest makes room and is returned.
local function add(self, owner, mail)
    local list = box(self, owner)[mail.out and "out" or "in"]
    list[#list + 1] = mail
    return #list > Mail.most and table.remove(list, 1) or nil
end

-- Rows beyond the limit can only remain from a server that ended between two statements.
local function load(self, database)
    database:read(([[DELETE FROM mails USING (SELECT owner AS whose, id AS which,
        row_number() OVER (PARTITION BY owner, outgoing ORDER BY id DESC) AS place FROM mails) AS copies
        WHERE owner = whose AND id = which AND place > %d]]):format(Mail.most))
    for _, row in ipairs(database:read("SELECT address, coalesce(number::text, '') FROM mail_accounts")) do
        self.owners[row[1]] = row[2]
        if row[2] ~= "" then self.addresses[row[2]] = row[1] end
    end
    for _, row in ipairs(database:read("SELECT owner, address FROM mail_blocks")) do self:blocked(row[1])[row[2]] = true end
    for _, row in ipairs(database:read([[SELECT owner, id, address, outgoing, unread, subject, body,
        extract(epoch FROM sent_at) FROM mails ORDER BY id]])) do
        add(self, row[1], {id = tonumber(row[2]), address = row[3], out = row[4] == "t", unread = row[5] == "t",
                           subject = row[6], body = row[7], at = tonumber(row[8])})
        self.serial = tonumber(row[2])
    end
end

-- `owners` keeps every address ever taken, with an empty number once its figure is gone. In `addresses` a number has
-- `false` while the database is writing down its choice.
function Mail.new(exchange, database)
    local self = setmetatable({exchange = exchange, database = database, owners = {}, addresses = {}, boxes = {},
                               blocks = {}, sent = {}, serial = 0,
                               outbox = Outbox.new(exchange.sim, database, "DELETE FROM mails WHERE id = $1"),
                               claims = Outbox.new(exchange.sim, database, "DELETE FROM mail_accounts WHERE address = $1")}, Mail)
    if database then load(self, database) end
    return self
end

function Mail:write(sql, ...)
    if self.database then self.database:write(sql, ...) end
end

function Mail:blocked(owner)
    self.blocks[owner] = self.blocks[owner] or {}
    return self.blocks[owner]
end

local function unread(list)
    local count = 0
    for _, mail in ipairs(list) do count = count + (mail.unread and 1 or 0) end
    return count
end

-- The own address and the number of new mails. It follows after every change, and the phone asks for its page again.
function Mail:tell(player)
    self.exchange.send(player.id, ("mail account %s %d"):format(self.addresses[player.number] or "-",
        unread(box(self, player.number)["in"])))
end

-- Somebody may have given up the phone while the database was still writing.
local function deliver(self, owner, mail)
    if not self.addresses[owner] then return end
    local old = add(self, owner, mail)
    if old then self:write("DELETE FROM mails WHERE owner = $1 AND id = $2", owner, old.id) end
    local player = self.exchange.online[owner]
    if not player then return end
    self:tell(player)
    self.exchange.send(player.id, mail.out and "mail sent" or "mail new " .. mail.address .. "\t" .. mail.subject)
end

local function closed(self, player, address)
    if address == self.addresses[player.number] then return "self" end
    if self:blocked(player.number)[address] then return "blocked" end
    local owner = self.owners[address]
    if not owner or self.addresses[owner] ~= address then return "unknown" end
end

-- Whether somebody blocked the author, by address or by number. The author must not notice. A refusal right after the
-- number was blocked would also tell whom the address belongs to.
local function muted(self, owner, player)
    local entry = self.exchange.directory.numbers[owner].contacts[player.number]
    return entry and entry.blocked or self:blocked(owner)[self.addresses[player.number]]
end

-- The phone hears about a failure as long as its figure is here.
local function refuse(self, number, verb)
    local player = self.exchange.online[number]
    if player then self.exchange.send(player.id, ("mail refused %s storage"):format(verb)) end
end

-- Everything a phone can ask for. A verb returns the reason if it is refused.
local verbs, pages = {}, {}

function verbs.claim(self, player, name)
    local number = player.number
    if self.addresses[number] == false then return "wait" end
    if self.addresses[number] or not Address.valid(name) then return "invalid" end
    if self.owners[name] then return "taken" end
    self.owners[name], self.addresses[number] = number, false
    local function done(stored)
        local waiting = self.addresses[number] == false
        self.owners[name] = stored and (waiting and number or "") or nil
        if not waiting then return end
        self.addresses[number] = stored and name or nil
        if not stored then return refuse(self, number, "claim") end
        local owner = self.exchange.online[number]
        if owner then self:tell(owner) end
    end
    local reason = self.claims:send(name, done,
        "INSERT INTO mail_accounts (address, number) VALUES ($1, $2) ON CONFLICT DO NOTHING", name, number)
    if reason then self.owners[name], self.addresses[number] = nil, nil end
    return reason
end

local mine = [[INSERT INTO mails (id, owner, address, outgoing, unread, subject, body, sent_at)
    VALUES ($1, $2, $3, true, false, $4, $5, to_timestamp($6))]]
local both = mine .. ", ($1, $7, $8, false, true, $4, $5, to_timestamp($6))"

function verbs.send(self, player, detail)
    local address, subject, body = detail:match("^([^\t\n]+)\t([^\t\n]+)\n(.+)$")
    local number, from = player.number, self.addresses[player.number]
    address = address and Address.read(address)
    if not address or not from then return address and "invalid" or "unknown" end
    subject, body = Letter.read(subject, body)
    if not subject then return "invalid" end
    local reason = closed(self, player, address)
    if reason then return reason end
    local tick, before, to = self.exchange.sim.tick, self.sent[number], self.owners[address]
    if before and tick - before < Mail.pause then return "pause" end
    self.serial, self.sent[number] = self.serial + 1, tick
    local id, at, silent = self.serial, clock.unix(), muted(self, to, player)
    local function done(stored)
        if not stored then
            self.sent[number] = nil
            return refuse(self, number, "send")
        end
        deliver(self, number, {id = id, out = true, address = address, subject = subject, body = body, at = at})
        if not silent then deliver(self, to, {id = id, unread = true, address = from, subject = subject, body = body, at = at}) end
    end
    local values = {id, number, address, subject, body, ("%.0f"):format(at)}
    if not silent then values[7], values[8] = to, from end
    reason = self.outbox:send(id, done, (silent and mine or both) .. " ON CONFLICT DO NOTHING", unpack(values))
    if reason then self.sent[number] = nil end
    return reason
end

local function find(self, player, id)
    for _, list in pairs(box(self, player.number)) do
        for i, mail in ipairs(list) do
            if mail.id == id then return mail, list, i end
        end
    end
end

function verbs.delete(self, player, id)
    local mail, list, place = find(self, player, tonumber(id))
    if not mail then return "gone" end
    if self.exchange.directory:offline() then return "storage" end
    table.remove(list, place)
    self:write("DELETE FROM mails WHERE owner = $1 AND id = $2", player.number, mail.id)
    self:tell(player)
end

-- Only addresses that exist can be blocked, otherwise the list could grow without end.
function verbs.block(self, player, detail)
    local on, address = detail:match("^([01]) (%S+)$")
    if not on or not self.owners[address] or address == self.addresses[player.number] then return "invalid" end
    if self.exchange.directory:offline() then return "storage" end
    self:blocked(player.number)[address] = on == "1" or nil
    self:write(on == "1" and "INSERT INTO mail_blocks (owner, address) VALUES ($1, $2) ON CONFLICT DO NOTHING"
        or "DELETE FROM mail_blocks WHERE owner = $1 AND address = $2", player.number, address)
    self:tell(player)
end

local function age(mail)
    return math.max(0, math.floor(clock.unix() - mail.at))
end

-- The newest mail comes first, without its text.
function pages.list(self, player, folder)
    local list, rows = box(self, player.number)[folder] or {}, {}
    for i = #list, 1, -1 do
        local mail = list[i]
        rows[#rows + 1] = Wire.row(mail.id, mail.unread and 1 or 0, mail.address, age(mail), mail.subject)
    end
    return table.concat(Wire.fit(rows), "\n")
end

-- Opening a mail is reading it.
function pages.open(self, player, id)
    local mail = find(self, player, tonumber(id))
    if not mail then return "" end
    if mail.unread then
        mail.unread = nil
        self:write("UPDATE mails SET unread = false WHERE owner = $1 AND id = $2", player.number, mail.id)
        self:tell(player)
    end
    return Wire.row(mail.out and 1 or 0, self:blocked(player.number)[mail.address] and 1 or 0, mail.address, age(mail),
        mail.subject) .. "\n" .. mail.body
end

function pages.blocks(self, player)
    local rows = {}
    for address in pairs(self:blocked(player.number)) do rows[#rows + 1] = address end
    table.sort(rows)
    return table.concat(Wire.fit(rows), "\n")
end

-- An answer begins with the words it was asked with.
function Mail:receive(player, detail)
    local verb, rest = detail:match("^(%l+) ?(.*)$")
    if verbs[verb] then return verbs[verb](self, player, rest) end
    if pages[verb] then self.exchange.send(player.id, "mail answer " .. detail .. "\n" .. pages[verb](self, player, rest)) end
end

function Mail:update()
    self.outbox:update()
    self.claims:update()
end

-- The database already removed the mails and blocks together with the number. The address stays taken.
function Mail:purge(number)
    local address = self.addresses[number]
    if address then self.owners[address] = "" end
    self.addresses[number], self.boxes[number], self.blocks[number], self.sent[number] = nil, nil, nil, nil
end

return Mail

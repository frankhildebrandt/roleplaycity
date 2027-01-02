local nearby = require("games.linden.social.nearby")
local Text = require("games.linden.social.text")
local Bills = require("games.linden.business.bills")
local Calls = require("games.linden.social.calls")
local Ink = require("games.linden.tattoos.service")
local Economy = require("games.linden.economy.service")
local Whitelist = require("games.linden.klint.airport.whitelist")
local Aid = require("games.linden.aid")
local Consume = require("games.linden.consume")
local Combat = require("games.linden.combat")
local Directory = require("games.linden.social.directory")
local Board = require("games.linden.social.board")
local Hotline = require("games.linden.social.hotline")
local Companies = require("games.linden.business")
local Consent = require("games.linden.character.consent")
local History = require("games.linden.social.history")
local Schema = require("games.linden.social.schema")
local Profile = require("games.linden.social.profile")
local Messages = require("games.linden.social.messages")
local Mail = require("games.linden.social.mail")
local Records = require("games.linden.records.service")
local Garage = require("games.linden.garage.service")
local Jobs = require("games.linden.jobs.service")
local Duty = require("games.linden.duty")
local Ground = require("games.linden.ground")
local Accounts = require("games.linden.accounts")
local Stream = require("games.linden.ground.stream")
local Police = require("games.linden.police.service")
local Handover = require("games.linden.handover.service")
local Ownership = require("games.linden.ownership.service")
local Robbery = require("games.linden.robbery.service")
local Slip = require("games.linden.slip.service")
local Trade = require("games.linden.trade.service")
local Road = require("games.linden.ownership.road")
local Fate = require("games.linden.fate.service")
local Errands = require("games.linden.errands.service")
local Parcels = require("games.linden.errands.parcels")
local Payphones = require("games.linden.payphone.service")
local Sale = require("games.linden.ownership.sale")
local Shelter = require("games.linden.ownership.shelter")
local Tenancy = require("games.linden.tenancy.service")
local Till = require("games.linden.business.till")
local City = require("games.linden.treasury.city")
local Treasury = require("games.linden.treasury.service")
local Creations = require("games.linden.creations.service")
-- Only the files send more than a short line.
local Exchange = {short = 416, shares = 5}
Exchange.__index = Exchange

function Exchange.new(sim, send, database)
    if database then
        database:migrate(Schema)
    end
    -- Nothing that holds goods is read before this.
    local creations = Creations.new(sim, send, database)
    if database then
        Duty.load(sim.world, database)
        sim.world.deeds:load(database)
        sim.world.leases:load(database)
    end
    local directory = Directory.new(database)
    local history = History.new(database)
    local function ended(player, ...)
        send(player.id, "called " .. History.describe(history:keep(player.number, ...)))
    end
    local self = setmetatable({
        sim = sim, send = send, history = history, consent = Consent.new(database), calls = Calls.new(send, ended), online = {},
        records = Records.new(sim, send, directory, history, database), garage = Garage.new(sim, send, database),
        jobs = Jobs.new(sim, send, directory),
        directory = directory, profile = Profile.new(send, database), board = Board.new(send, database), hotline = Hotline.new(sim, send), turn = 0,
        creations = creations,
    }, Exchange)
    self.messages, self.mail = Messages.new(self, database), Mail.new(self, database)
    self.police = Police.new(self, database)
    self.records.police = self.police
    self.handover, self.trade, self.slip = Handover.new(self), Trade.new(self), Slip.new(self)
    self.robbery = Robbery.new(self, database)
    if sim.game.id == "linden" then
        self.errands = Errands.new(self)
        sim.world.exchange, self.accounts, self.ground = self, Accounts.new(sim.profiles), Ground.new(sim.profiles, function(entries)
            return Parcels.sift(entries, self.errands.void)
        end)
        self.companies = Companies.new(self.accounts, sim)
        self.fates = Fate.new(self, database)
        self.treasury = Treasury.new(self, database)
        self.payphones = Payphones.new(self, database)
        self.tenancy = Tenancy.new(self)
    end
    if database then sim.world.roster:adopt() end
    if self.treasury then City.recall(self) end
    Sale.start(self, database)
    if self.fates then self.fates:reconcile() end
    return self
end

local function knows(player, number)
    return player.phone and (player.phone.contacts[number] or player.strangers[number])
end

local function contact(self, player, entry)
    local peer = self.online[entry.number]
    self.send(player.id, ("contact %s %d %d %s"):format(entry.number, peer and peer.id or 0,
        entry.blocked and 1 or 0, entry.name))
end

-- A number belongs to a figure, not to a connection or an ENet slot. It comes with the first registration.
local function connect(self, player)
    local retired
    self.jobs:retire(player)
    player.phone, retired = self.directory:claim(player)
    if retired then
        self.board:purge(retired)
        self.records:purge(retired)
        self.history:purge(retired)
        self.profile:purge(retired)
        self.messages:purge(retired)
        self.mail:purge(retired)
        self.police:purge(retired)
        self.robbery:purge(retired)
    end
    player.number, player.strangers = player.phone.number, {}
    self.online[player.number] = player
    self.send(player.id, "number " .. player.number)
    self.profile:tell(player)
    self.send(player.id, self.history:message(player.number))
    self.hotline:tell(player)
    local book = {}
    for _, entry in pairs(player.phone.contacts) do book[#book + 1] = entry end
    table.sort(book, function(a, b) return a.name < b.name end)
    for _, entry in ipairs(book) do contact(self, player, entry) end
    self.messages:join(player)
    self.mail:tell(player)
    for _, other in pairs(self.sim.players) do
        if other ~= player and knows(other, player.number) then
            self.send(other.id, ("here %s %d"):format(player.number, player.id))
        end
    end
    self.records:join(player)
    self.jobs:tell(player)
    Bills.tell(self, player)
    self.police:join(player)
    self.robbery:join(player)
    Ownership.join(self, player)
    if self.tenancy then self.tenancy:join(player) end
    if self.errands and player.created then self.errands:check(player) end
end

function Exchange:join(player)
    player.credits, player.refill = 6, self.sim.tick
    -- The amounts come first, as the lists that follow take their prices from them.
    if self.treasury then self.treasury:join(player) end
    self.creations:join(player)
    if not player.managed or player.created then connect(self, player) end
    Ink.join(self, player)
    if self.fates then
        self.fates:join(player)
        Economy.join(self, player)
    end
end

local function withdraw(self, sender, recipient, reason)
    sender.offer, recipient.invite = nil, nil
    self.send(sender.id, "withdraw " .. reason)
    self.send(recipient.id, "withdraw " .. reason)
end

function Exchange:interrupt(player)
    Aid.stop(self, player, "moved")
    Consume.stop(self, player)
    self.handover:interrupt(player)
    self.trade:interrupt(player, "busy")
    self.calls:finish(player, "offline")
    if player.offer then withdraw(self, player, player.offer, "offline") end
    if player.invite then withdraw(self, player.invite, player, "offline") end
    Sale.interrupt(self, player)
end

-- Nobody can reach this number any more, and whoever knows it is told.
local function silence(self, player)
    if self.online[player.number] ~= player then return end
    self.online[player.number] = nil
    for _, other in pairs(self.sim.players) do
        if other ~= player and knows(other, player.number) then self.send(other.id, "gone " .. player.number) end
    end
end

-- Somebody has lost the connection but the figure stays in the world for a while. It gives up its own work, the phone and
-- its seat in a car, so nobody waits for an answer or for the wheel. What others do to the figure goes on.
function Exchange:absent(player)
    self:interrupt(player)
    self.police:stop(player)
    self.board:close(player)
    player.hotline = nil
    if player.state.car then self.sim.world.vehicles:leave(player) end
    silence(self, player)
end

function Exchange:leave(player)
    Ink.leave(self, player)
    if self.tenancy then self.tenancy:leave(player) end
    self.handover:interrupt(player)
    self.trade:interrupt(player, "offline")
    if not player.phone then return end
    self:interrupt(player)
    self.police:leave(player)
    self.robbery:leave(player)
    self.records.units:leave(player)
    self.board:close(player)
    silence(self, player)
end

-- Whoever knows a number can reach it, unless its owner blocked the caller.
function Exchange:reach(player, number)
    local peer = self.online[number]
    if not peer or peer == player or peer.dead then return end
    local entry = peer.phone.contacts[player.number]
    if not (entry and entry.blocked) then return peer end
end

-- Only the name from the phone profile reaches the other client, never the real one.
function Exchange:offer(player, id)
    local peer = self.sim.players[tonumber(id)]
    if not nearby(self.sim.world, player, peer) then return self.send(player.id, "error far") end
    if peer.economy and peer.economy.rest > 0 then return self.send(player.id, "error busy") end
    if not peer.phone or player.invite or player.offer or peer.invite or peer.offer
        or player.phone.contacts[peer.number] then
        return self.send(player.id, "error pending")
    end
    player.offer, player.expires, peer.invite = peer, self.sim.tick + 30 * 60, player
    player.alias = self.profile:name(player)
    self.send(player.id, "offered " .. (player.alias or ""))
    self.send(peer.id, "invite " .. player.number .. " " .. (player.alias or player.number))
end

function Exchange:keep(player, number, name, blocked)
    if not self.directory:room(player.phone, number) then return self.send(player.id, "error full") end
    self.directory:keep(player.phone, number, name, blocked)
    player.strangers[number] = nil
    contact(self, player, player.phone.contacts[number])
end

function Exchange:agree(player, number)
    local sender = player.invite
    if not sender or sender.number ~= number then return end
    if not nearby(self.sim.world, player, sender) then return withdraw(self, sender, player, "far") end
    sender.offer, player.invite = nil, nil
    self:keep(player, sender.number, Profile.entry(player.phone, sender.number, sender.alias))
    self:keep(sender, player.number, Profile.entry(sender.phone, player.number, self.profile:name(player)))
    self.send(player.id, "agreed " .. sender.number)
    self.send(sender.id, "agreed " .. player.number)
end

-- Somebody who is not in the contact book appears with the number only. The phone may have dropped an old stranger from
-- its list, so it hears the number again every time.
function Exchange:hint(player, number)
    if player.phone.contacts[number] then return end
    local peer = player.strangers[number] and self.online[number]
    self.send(player.id, ("stranger %s %d"):format(number, peer and peer.id or 0))
end

-- Whoever talks to a stranger also learns when they come and go.
function Exchange:introduce(player, number)
    if not player.phone.contacts[number] then player.strangers[number] = true end
    self:hint(player, number)
end

-- Only acknowledge explicit locker use. A held key must not generate a stream of notices. The notice names the job
-- of the shift, so the client learns about that first.
function Exchange:result(player, action, accepted)
    if action ~= "vest" and not action:find("^duty") then return end
    if not accepted and self.sim.tick < (player.nextNotice or 0) then return end
    player.nextNotice = self.sim.tick + 60
    if accepted then self.jobs:tell(player) end
    if accepted and require("games.linden.duty.kcpd").kit(player) then
        self.send(player.id, "kcpd " .. player.state.duty .. " " .. (player.state.vest or 0))
    else
        self.send(player.id, "duty " .. (accepted and (player.state.duty or 0) or "denied"))
    end
end

-- A ring can outlast the shift. Recheck the receiving end both at pick-up and while the call is open.
local function incoming(self, player)
    local call = player.call
    if not call or call.callee ~= player then return end
    if call.hotline and Hotline.desk(player) ~= tonumber(call.hotline) then
        self.calls:finish(player, "offline")
    elseif call.expires and self.sim.tick >= call.expires then
        self.calls:finish(player, "missed")
    else
        return call
    end
end

-- Verbs that cost nothing: they end something or only concern the own phone.
local own = {}

function own.device(self, player, value)
    if not value:match("^[012]$") then return end
    if player.state.cuffs then value = "0" end
    player.device = value ~= "0" and tonumber(value) or nil
    if value == "0" then self.board:close(player) end
    if not Calls.line(player) then player.state.device = player.device end
end

function own.speaker(self, player, value)
    if value:match("^[01]$") then self.calls:loud(player, value == "1") end
end

function own.hang(self, player, key) self.calls:hang(player, key) end
function own.pick(self, player, key)
    if not player.state.cuffs and incoming(self, player) then (self.payphones or self.calls):accept(player, key) end
end
function own.agree(self, player, number) self:agree(player, number) end

function own.decline(self, player, number)
    if player.invite and player.invite.number == number then withdraw(self, player.invite, player, "declined") end
end

function own.cancel(self, player)
    if player.offer then withdraw(self, player, player.offer, "cancelled") end
end

function own.read(self, player, number) self.messages:read(player, number) end

-- Everything else shares a small budget per player. A verb returns the reason if it is refused.
local verbs = {}

function verbs.offer(self, player, id)
    return self:offer(player, id)
end

local function reachable(self, player, number)
    local entry = player.phone.contacts[number]
    if entry and entry.blocked then return nil, "blocked" end
    local peer = self:reach(player, number)
    return peer, not peer and "offline" or nil
end

function verbs.text(self, player, data)
    local number, text = data:match("^(%d+) (.+)$")
    if not number then return end
    if not Text.valid(text) then return "invalid" end
    return self.messages:send(player, number, "text " .. Text.trim(text))
end

function verbs.pin(self, player, number)
    local x, z = math.floor(player.x + 0.5), math.floor(player.z + 0.5)
    return self.messages:send(player, number, ("pin %d %d"):format(x, z))
end

-- Pass on a saved contact.
function verbs.card(self, player, data)
    local number, about = data:match("^(%d+) (%d+)$")
    local entry = about and player.phone.contacts[about]
    if not entry or number == about then return "invalid" end
    return self.messages:send(player, number, ("card %s %s"):format(about, entry.name))
end

function verbs.talk(self, player, number) self.messages:open(player, number) end
function verbs.wipe(self, player, number) self.messages:wipe(player, number) end
function verbs.mail(self, player, data) return self.mail:receive(player, data) end

function verbs.call(self, player, number)
    local peer, reason = reachable(self, player, number)
    if not peer then return reason end
    if peer.economy and peer.economy.rest > 0 then return "busy" end
    self:introduce(player, peer.number)
    self:introduce(peer, player.number)
    self.calls:dial(player, peer, self.sim.tick)
end

function verbs.save(self, player, data)
    local number, name = data:match("^(%d%d%d%d%d%d) (.+)$")
    if not number or number == player.number or not Text.valid(name) or Text.length(name) > 32 then return "invalid" end
    local entry = player.phone.contacts[number]
    self:keep(player, number, Text.trim(name), entry and entry.blocked)
end

function verbs.profile(self, player, name) return self.profile:keep(player, name) end

function verbs.block(self, player, data)
    local number, on = data:match("^(%d%d%d%d%d%d) ([01])$")
    if not number or number == player.number then return "invalid" end
    local entry = player.phone.contacts[number]
    self:keep(player, number, entry and entry.name or number, on == "1")
end

function verbs.forget(self, player, number)
    if self.directory:forget(player.phone, number) then
        player.strangers[number] = true
        self.send(player.id, "forgot " .. number)
    end
end

function verbs.board(self, player, kind) self.board:open(player, kind) end

function verbs.write(self, player, data)
    local kind, text = data:match("^(%a+) (.+)$")
    return self.board:write(player, self.sim.players, self.sim.tick, kind, text or "")
end

function verbs.like(self, player, data)
    local id, on = data:match("^(%d+) ([01])$")
    if id then self.board:like(player, tonumber(id), on == "1") end
end

function verbs.delete(self, player, id) self.board:delete(player, tonumber(id)) end
function verbs.cases(self, player) self.hotline:open(player) end

function verbs.desk(self, player, on)
    if on:match("^[01]$") then return self.hotline:sign(player, on == "1") end
end

-- Call a hotline. It rings at one of the people who signed on, the next call reaches somebody else. The caller only sees
-- the hotline.
function verbs.ring(self, player, number)
    if player.call then return "busy" end
    local operator, line = self.hotline:operator(player, tonumber(number))
    if not operator then return line end
    self:introduce(operator, player.number)
    self.calls:dial(player, operator, self.sim.tick, tostring(line.number))
    self.send(operator.id, "case ring " .. line.name)
end

function verbs.booth(self, player, data) return self.payphones and self.payphones:receive(player, data) end
function verbs.garage(self, player, data) self.garage:receive(player, data) end
function verbs.cars(self, player, data) return Ownership.receive(self, player, data) end
function verbs.errand(self, player, data) return self.errands and self.errands:receive(player, data) end
function verbs.deal(self, player, data) return Sale.receive(self, player, data) end
function verbs.homes(self, player, data) return self.tenancy and self.tenancy:receive(player, data) end
function verbs.jobs(self, player, data) self.jobs:receive(player, data) end
function verbs.file(self, player, data) self.records:receive(player, data) end
function verbs.police(self, player, data) self.police:receive(player, data) end

-- Whoever takes a call is on the way.
function verbs.take(self, player, id)
    if self.hotline:take(player, tonumber(id)) then self.records.units:set(player, 2) end
end

function verbs.solve(self, player, id) self.hotline:finish(player, tonumber(id)) end

function verbs.alarm(self, player, data)
    local number, text = data:match("^(%d+) (.+)$")
    return self.hotline:call(player, tonumber(number), text or "")
end

-- Failed texts name their recipient, so the draft stays in the right conversation. The files show their own notes.
local function refuse(self, player, verb, detail, reason)
    if verb == "file" then return self.send(player.id, "file refused\n" .. reason) end
    if verb == "mail" then return self.send(player.id, ("mail refused %s %s"):format(detail:match("^%l*"), reason)) end
    if verb == "garage" or verb == "jobs" or verb == "police" or verb == "cars" or verb == "deal" or verb == "homes"
        or verb == "errand" or verb == "booth" then
        return self.send(player.id, verb .. " refused " .. reason)
    end
    local number = verb == "text" and detail:match("^%d+")
    self.send(player.id, (number and "failed " .. number .. " " or "error ") .. reason)
end

local function afford(self, player)
    local tick = self.sim.tick
    player.credits = math.min(6, player.credits + (tick - player.refill) / 30)
    player.refill = tick
    if player.credits < 1 then return false end
    player.credits = player.credits - 1
    return true
end

-- What a restart would undo while the database is away. Nobody should rely on it, least of all on a name that hides
-- the real one.
local lasting = {wipe = true, forget = true, block = true, profile = true}

-- Cuffed hands reach no phone, but anybody can give up what they are doing.
local function phone(self, player, data)
    local verb, detail = data:match("^(%a+) ?(.*)$")
    if own[verb] then return own[verb](self, player, detail) end
    if not verbs[verb] then return end
    if player.state.cuffs and data ~= "police stop" then return refuse(self, player, verb, detail, "cuffed") end
    local reason = "wait"
    if afford(self, player) then
        reason = lasting[verb] and self.directory:offline() and "storage" or verbs[verb](self, player, detail)
    end
    if reason then refuse(self, player, verb, detail, reason) end
end

-- Parts of the game that share the reliable channel with the phone.
local function linden(self, player, data)
    if data:sub(1, 5) == "econ " then
        Economy.receive(self, player, data:sub(6))
        self.police:observe(player)
    elseif data:sub(1, 4) == "arm " then
        Combat.receive(self, player, data:sub(5))
    elseif data:sub(1, 4) == "aid " then
        Aid.receive(self, player, data:sub(5))
    elseif data:sub(1, 5) == "slip " then
        self.slip:receive(player, data:sub(6))
    elseif data:sub(1, 6) == "trade " then
        self.trade:receive(player, data:sub(7))
    elseif data:sub(1, 5) == "raid " then
        self.robbery:receive(player, data:sub(6))
    elseif data:sub(1, 5) == "fate " then
        self.fates:receive(player, data:sub(6))
    elseif data == "roof" then
        require("games.linden.replication.garage").toggle(self.sim.world, player, self.sim.tick)
    else
        local signal = data:match("^signal ([123])$")
        if not signal then return false end
        require("games.linden.vehicles.blinkers").toggle(self.sim.world, player, tonumber(signal))
    end
    return true
end

-- What somebody unconscious can still decide.
local function inner(data)
    return data == "aid rise" or data == "raid stop" or data:sub(1, 9) == "fate end "
end

function Exchange:receive(player, data)
    local long = data:sub(1, 5) == "file " or data:sub(1, 5) == "mail "
    if #data > (long and Records.limit or Exchange.short) then return end
    if data:sub(1, 4) == "ink " then return Ink.change(self, player, data:sub(5)) end
    if player.economy and player.economy.rest > 0 and not inner(data) then return end
    if self.sim.game.id == "linden" and linden(self, player, data) then return end
    if player.phone then phone(self, player, data) end
end

function Exchange:line(player)
    return Calls.line(player)
end

function Exchange:public(player)
    return Calls.public(player)
end

-- Bags appear and disappear as people walk past them. With a turn, counted from zero, only one of the equal shares of
-- the players looks. Each update takes the next turn, no matter on which ticks the simulation calls it.
function Exchange:look(turn)
    for id, player in pairs(self.sim.players) do
        if not turn or id % Exchange.shares == turn then Stream.update(self, player) end
    end
end

-- Save the work done so far and take a last look at the private cars on the road before the server ends.
function Exchange:flush()
    local saved = not self.accounts or self.accounts:flush()
    if self.sim.world.deeds then Road.watch(self.sim.world) end
    return saved
end

function Exchange:update()
    if self.sim.game.id == "linden" then Whitelist.update(self) end
    if self.sim.tick % 30 == 0 then
        self.records.units:update()
        self.garage:update()
        self.hotline:update()
        self.jobs:update()
        if self.sim.world.deeds then Ownership.update(self) Sale.update(self) Shelter.update(self) end
        if self.tenancy then self.tenancy:update() end
        if self.errands then self.errands:update() end
        if self.treasury then self.treasury:update() end
    end
    if self.sim.tick % 600 == 0 and self.sim.world.deeds then Road.watch(self.sim.world) end
    self.turn = (self.turn + 1) % Exchange.shares
    if self.ground then self:look(self.turn) end
    if self.accounts then self.accounts:update(self.sim.tick) end
    if self.companies and self.sim.tick % 30 == 0 then Till.update(self) end
    if self.payphones then self.payphones:update() end
    self.police:update()
    self.messages:update()
    self.mail:update()
    self.handover:update()
    self.trade:update()
    self.robbery:update()
    for _, player in pairs(self.sim.players) do
        Ink.update(self, player)
        if player.offer and self.sim.tick >= player.expires then withdraw(self, player, player.offer, "timeout") end
        if player.call then incoming(self, player) end
    end
end

return Exchange

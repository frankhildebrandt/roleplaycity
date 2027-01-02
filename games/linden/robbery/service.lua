-- Robberies between civilians. Whoever surrenders, lies unconscious or is already tied can be tied, searched and robbed by
-- anybody in front of them. Every step takes visible time and runs through the same tasks and checks as the work of the
-- police, but the loot goes straight to the robber. Nothing here hurts anybody. "stop" ends the scene at once.
local Account = require("games.linden.handover.account")
local Acts = require("games.linden.activities")
local Carried = require("games.linden.economy.carried")
local Combat = require("games.linden.combat")
local Economy = require("games.linden.economy.service")
local Exhibits = require("games.linden.police.exhibits")
local Ledger = require("games.linden.robbery.ledger")
local Levels = require("games.linden.levels")
local Newcomers = require("games.linden.robbery.newcomers")
local People = require("games.linden.police.people")
local Record = require("games.linden.economy.record")
local Seizure = require("games.linden.police.seizure")
local Shift = require("games.linden.jobs.shift")
local Surrender = require("games.linden.robbery.surrender")
local Ties = require("games.linden.robbery.ties")
local Transfer = require("games.linden.handover.transfer")
local Wire = require("games.linden.records.wire")
local bags = require("games.linden.economy.bags")
-- Seconds each step takes, seconds a scene outlasts its last step, and metres around it.
local Robbery = {tie = 4, search = 5, take = 3, cut = 4, loose = 30, scene = 120, near = 25}
Robbery.__index = Robbery

function Robbery.new(exchange, database)
    return setmetatable({
        exchange = exchange, sim = exchange.sim, police = exchange.police, at = {}, victims = {}, robbers = {}, losses = {},
        ties = Ties.new(exchange, database), ledger = Ledger.new(database), newcomers = Newcomers.new(exchange.sim, database),
    }, Robbery)
end

local function send(self, player, message)
    if self.sim.players[player.id] == player then self.exchange.send(player.id, "raid " .. message) end
end

local function asleep(player) return player.economy.rest > 0 end

-- Nobody can be robbed who neither surrendered nor lies there helpless. Handcuffs alone do not count.
local function yields(person)
    return asleep(person) or person.state.tie ~= nil or Surrender.is(person.state)
end

-- Both hands of whoever does something to somebody else.
local function hindered(player)
    local s = player.state
    return s.car or s.carry or s.bed or s.sitting or s.ragdoll or s.climb or s.lift or s.cuffs or s.depth or s.device
        or player.flight or player.climbing or player.care or player.trade or player.handover or player.call
end

-- Who may be robbed by whom at all. People on duty with the right to arrest have their own ways, and whoever is left alone
-- after a "stop" leaves others alone as well.
local function barred(self, player, person)
    if Shift.may(player, "arrest") then return "duty" end
    if self.newcomers:protected(player) then return "green" end
    if self.newcomers:protected(person) then return "protected" end
    if self.ledger:calms(person.number) or self.ledger:calms(player.number) then return "calm" end
end

-- Money and things of a dead figure stay with it.
local function within(self, player, person)
    if self.sim.players[person.id] ~= person or self.sim.players[player.id] ~= player then return "far" end
    if hindered(player) then return "busy" end
    if person.dead then return "dead" end
    if person.state.bed then return "person" end
    return People.held(self.police, player, person)
end

local function helpless(self, player, person)
    return within(self, player, person) or not yields(person) and "yield" or barred(self, player, person)
end

-- Kneel beside somebody on the ground or on a chair, and reach out to somebody standing.
local function work(player, person)
    local state = player.state
    if person.state.ragdoll or person.state.sitting then state.tend = 1
    elseif not state.activity then Acts.begin(player, 1) end
end

-- What somebody does to this person, or nothing. Turning to somebody else forgets it, and so does the end of the scene.
local function hold(self, player, person)
    local entry = self.robbers[player.number]
    return entry and entry.victim == person.number and entry or nil
end

-- Remember by the number of the figures who was part of a scene, so a reconnect does not forget it. Somebody who only cuts
-- a tie is no robber.
local function touch(self, player, person, title)
    self.victims[person.number] = self.sim.tick
    if title == "cut" then return end
    local entry = hold(self, player, person) or {victim = person.number}
    entry.tick, self.robbers[player.number] = self.sim.tick, entry
end

-- Start a step that everybody sees. Its reason to go on is checked all the time.
local function begin(self, player, person, title, seconds, check, finish)
    if self.police:working(player) then return "busy" end
    local reason = self.police:begin(player, title, seconds, check, function()
        local refusal = check()
        if refusal then return refusal end
        touch(self, player, person, title)
        return finish()
    end, {every = 1.2, act = function() work(player, person) end})
    if reason then return reason end
    Combat.holster(player)
    player.yaw, self.at[player] = math.atan2(player.x - person.x, player.z - person.z), person
    touch(self, player, person, title)
end

local verbs = {}

-- The tie is used up at the moment it closes.
function verbs.tie(self, player, person, value)
    local kind = tonumber(value:match("^[12]$"))
    if not kind then return "invalid" end
    local good = Ties.goods[kind]
    local function check()
        if person.state.cuffs then return "bound" end
        return helpless(self, player, person) or not Carried.find(player.economy, good) and "goods" or nil
    end
    local reason = begin(self, player, person, "tie", Robbery.tie, check, function()
        local draft = Record.copy(player.economy)
        local place = Carried.find(draft, good)
        bags.take(place.bag, place.slot, true)
        if not Economy.commit(self.sim, player, draft) then return "error" end
        self.ties:bind(person, kind)
        Economy.show(self.exchange, player)
        send(self, person, "told tied")
    end)
    if not reason then send(self, person, "told tie") end
    return reason
end

-- Anybody may cut somebody loose, also newcomers and the police. It takes no tool.
function verbs.cut(self, player, person)
    local function check()
        return not person.state.tie and "free" or within(self, player, person)
    end
    local reason = begin(self, player, person, "cut", Robbery.cut, check, function()
        self.ties:free(person)
        send(self, person, "told free")
    end)
    if not reason then send(self, person, "told cut") end
    return reason
end

local function inventory(self, player, person)
    local e = person.economy
    local rows = Seizure.rows(e, self.police.firearms:serials(person, e))
    table.insert(rows, 1, Wire.row(person.id, e.cash, self.ledger:left(person.number)))
    send(self, player, "bags\n" .. table.concat(Wire.fit(rows), "\n"))
end

function verbs.search(self, player, person)
    local function check() return helpless(self, player, person) end
    local reason = begin(self, player, person, "frisk", Robbery.search, check, function()
        hold(self, player, person).searched = true
        inventory(self, player, person)
    end)
    if not reason then send(self, person, "told search") end
    return reason
end

-- Cash up to the limit of a robbery, a whole bag, or everything of one sort out of one container.
local function seize(self, person, draft, key, good)
    if key ~= "cash" then return Seizure.take(draft, self.police.firearms:serials(person, draft), key, good) end
    local cents = math.min(draft.cash, self.ledger:left(person.number))
    return cents > 0 and {Transfer.pay(draft, cents)} or nil
end

-- Whoever has no connection right now hears of a loss when they are back.
local function lose(self, person, title)
    if not person.absent then return send(self, person, "lost " .. title) end
    local list = self.losses[person.number] or {}
    list[#list + 1], self.losses[person.number] = title, list
end

-- Everything moves from one record into the other at once, so a lost connection leaves it on one side or the other.
local function rob(self, player, person, key, good)
    if key == "cash" and self.ledger:left(person.number) == 0 then return "cap" end
    local draft = Record.copy(person.economy)
    local packages = seize(self, person, draft, key, good)
    if not packages then return "gone" end
    for _, package in ipairs(packages) do package.amount, package.serial = package.amount or 1, package.serial or "" end
    local reason = Transfer.book(self.exchange, {player = person, draft = draft, packages = packages}, Transfer.open(player))
    if reason then return reason end
    Account.note(self.exchange, "robbery", player, person, packages)
    for _, package in ipairs(packages) do
        if package.kind == "cash" then self.ledger:take(person.number, package.amount) end
        lose(self, person, Exhibits.title(package))
        send(self, player, "got " .. Exhibits.title(package))
    end
    inventory(self, player, person)
end

function verbs.take(self, player, person, data)
    local key, good = data:match("^([%w_%-]+) ?([%a%-]*)$")
    if not key then return "invalid" end
    local entry = hold(self, player, person)
    if not entry or not entry.searched then return "search" end
    local function check() return helpless(self, player, person) end
    local reason = begin(self, player, person, "rob", Robbery.take, check, function() return rob(self, player, person, key, good) end)
    if not reason then send(self, person, "told take") end
    return reason
end

-- Alone it takes a long time, but it always works.
local function loose(self, player)
    if self.police:working(player) then return "busy" end
    return self.police:begin(player, "loose", Robbery.loose, function()
        if not player.state.tie then return "free" end
        if asleep(player) or player.state.car then return "busy" end
    end, function()
        self.ties:free(player)
        send(self, player, "told free")
    end)
end

local function recent(self, tick)
    return tick ~= nil and self.sim.tick - tick < Robbery.scene * 60
end

local function victim(self, player)
    return player.state.tie ~= nil or Surrender.is(player.state) or recent(self, self.victims[player.number])
end

local function robber(self, player)
    local entry = self.robbers[player.number]
    return entry ~= nil and recent(self, entry.tick)
end

-- Tell everybody who robbed this person a moment ago that it is over.
local function dismiss(self, player)
    for number, entry in pairs(self.robbers) do
        if entry.victim == player.number then
            local other = self.exchange.online[number]
            if other and recent(self, entry.tick) then send(self, other, "told stopped") end
            self.robbers[number] = nil
        end
    end
end

-- The word from the rules. The tie comes off, every hand goes away, nobody touches the person for a while, and everybody
-- may leave. Once somebody is left alone, saying it again changes nothing.
local function stop(self, player)
    if not victim(self, player) or not player.state.tie and self.ledger:calms(player.number) then return end
    if player.state.tie then self.ties:free(player) end
    for other, person in pairs(self.at) do if person == player then self.police:stop(other) end end
    self.ledger:stop(player.number)
    self.victims[player.number] = nil
    dismiss(self, player)
    send(self, player, "told stop")
end

local function handle(self, player, data)
    if data == "loose" then return loose(self, player) end
    local verb, id, value = data:match("^(%l+) (%d%d?%d?) ?(.*)$")
    local person = self.sim.players[tonumber(id)]
    if not verbs[verb] then return "invalid" end
    if not person or person == player or not person.created or not person.number then return "far" end
    return verbs[verb](self, player, person, value)
end

local function afford(self, player)
    local tick = self.sim.tick
    local credits = math.min(4, (player.raidCredits or 4) + (tick - (player.raidTick or tick)) / 20)
    player.raidTick, player.raidCredits = tick, credits >= 1 and credits - 1 or credits
    return credits >= 1
end

-- Somebody unconscious can only say "stop".
function Robbery:receive(player, data)
    if self.sim.players[player.id] ~= player or not player.created or not player.number then return end
    if data == "stop" then return stop(self, player) end
    if asleep(player) or not afford(self, player) then return end
    local reason = handle(self, player, data)
    if reason then send(self, player, "refused " .. reason) end
end

local function around(a, b)
    return Levels.same(a, b) and (a.x - b.x)^2 + (a.z - b.z)^2 < Robbery.near^2
end

-- Whether the figure of somebody who lost the connection stays in the world: in the middle of a robbery, with somebody else
-- around, and for two minutes at most.
function Robbery:holds(player)
    if not player.created or not player.number then return false end
    if player.absent and not recent(self, player.absent) then return false end
    if not robber(self, player) and (self.ledger:calms(player.number) or not victim(self, player)) then return false end
    for _, other in pairs(self.sim.players) do
        if other ~= player and not other.absent and around(player, other) then return true end
    end
    return false
end

-- Everybody in the world by number, also those without a connection.
local function figures(self)
    local list = {}
    for _, player in pairs(self.sim.players) do if player.number then list[player.number] = player end end
    return list
end

-- What a search has found names the person by their place on the server, which is another one after a reconnect.
local function remind(self, player)
    local list = figures(self)
    for number, entry in pairs(self.robbers) do
        local thief, person = list[number], list[entry.victim]
        if entry.searched and thief and person and (thief == player or person == player) then inventory(self, thief, person) end
    end
end

-- Everything that has gone while somebody was away, once.
local function report(self, player)
    for _, title in ipairs(self.losses[player.number] or {}) do send(self, player, "missing " .. title) end
    self.losses[player.number] = nil
end

-- Whoever comes back into a scene goes on where the connection broke: with raised hands, and with the word "Stopp".
function Robbery:join(player)
    self.ties:join(player)
    local state, before, tick = player.state, player.before, self.victims[player.number]
    player.before = nil
    if before and before.number == player.number and Surrender.is(before.state) then
        state.emote, state.wave = before.state.emote, before.state.wave
    end
    if recent(self, tick) then send(self, player, "scene " .. math.ceil(Robbery.scene - (self.sim.tick - tick) / 60)) end
    report(self, player)
    remind(self, player)
end

function Robbery:leave(player)
    self.newcomers:leave(player)
    self.at[player] = nil
end

function Robbery:purge(number)
    self.ties:purge(number)
    self.ledger:purge(number)
    self.newcomers:purge(number)
    self.victims[number], self.robbers[number], self.losses[number] = nil, nil, nil
end

-- A scene is over some time after its last step. Whoever goes away before that has to search again.
local function forget(self)
    for number, tick in pairs(self.victims) do if not recent(self, tick) then self.victims[number] = nil end end
    local list = figures(self)
    for number, entry in pairs(self.robbers) do
        local thief, person = list[number], list[entry.victim]
        if not recent(self, entry.tick) then self.robbers[number] = nil
        elseif not thief or not person or not around(thief, person) then entry.searched = nil end
    end
end

-- Get up again as soon as the work has ended for any reason.
function Robbery:update()
    for player in pairs(self.at) do
        if not self.police:working(player) then player.state.tend, self.at[player] = nil, nil end
    end
    if self.sim.tick % 30 ~= 0 then return end
    forget(self)
    for _, player in ipairs(self.ties:update()) do send(self, player, "told slipped") end
    if self.sim.tick % 60 == 0 then self.newcomers:update() end
end

return Robbery

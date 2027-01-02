-- The work of the police outside of the files. A tablet asks with "app police <verb>", every answer starts with "police".
-- Who asks and who is meant, where they stand and what they may do belongs to the server.
local Bonds = require("games.linden.police.bonds")
local Burglary = require("games.linden.police.burglary")
local Cordon = require("games.linden.police.cordon")
local Exhibits = require("games.linden.police.exhibits")
local Firearms = require("games.linden.police.firearms")
local Hookline = require("games.linden.ownership.impound")
local Impound = require("games.linden.police.impound")
local Licences = require("games.linden.police.licences")
local People = require("games.linden.police.people")
local Registration = require("games.linden.vehicles.registration")
local Shift = require("games.linden.jobs.shift")
local Towing = require("games.linden.records.towing")
local Traces = require("games.linden.police.traces")
local Police = {crew = 120, watch = 60, slip = 0.6}
Police.__index = Police

function Police.new(exchange, database)
    local sim, send = exchange.sim, exchange.send
    return setmetatable({
        exchange = exchange, sim = sim, send = send, records = exchange.records, tasks = {}, hotline = exchange.hotline,
        firearms = Firearms.new(database), licences = Licences.new(database), exhibits = Exhibits.new(database),
        bonds = Bonds.new(exchange, database), traces = Traces.new(sim, send, database), impound = Impound.new(sim, database),
        cordon = Cordon.new(sim, send, database),
    }, Police)
end

function Police:called(player)
    return player.characterName or player.name
end

-- Both departments can work here, so an entry of the log goes to the one of the officer.
function Police:note(player, action, subject)
    local department = Shift.base(player)
    if department == 1 or department == 2 then self.records.journal:add(department, self:called(player), action, subject) end
end

function Police:tell(player, what)
    self.send(player.id, "police told " .. what)
end

-- The pages of the files that are open right now ask again.
function Police:refresh()
    self.records.units:tell(1, "changed\npolice")
end

-- Some work takes its time, and nobody does it during first aid. It ends early as soon as the player walks away or the
-- reason for it is gone. `beat` may hold an act that repeats every so many seconds.
function Police:begin(player, title, seconds, check, finish, beat)
    local reason = player.care and "busy" or check()
    if reason then return reason end
    self.tasks[player] = {x = player.x, z = player.z, left = seconds * 60, check = check, finish = finish, beat = beat, rest = 0}
    self.send(player.id, ("police task %s %d"):format(title, seconds))
end

local function advance(self)
    for player, task in pairs(self.tasks) do
        task.left = task.left - 6
        local here = self.sim.players[player.id] == player
        local reason = (not here or (player.x - task.x)^2 + (player.z - task.z)^2 > Police.slip^2) and "left" or task.check()
        if task.beat and not reason then
            task.rest = task.rest - 6
            if task.rest <= 0 then
                task.beat.act()
                task.rest = task.beat.every * 60
            end
        end
        if reason or task.left <= 0 then
            self.tasks[player] = nil
            if not reason then reason = task.finish() end
            if here then self.send(player.id, reason and "police refused " .. reason or "police done") end
        end
    end
end

function Police:working(player)
    return self.tasks[player] ~= nil
end

-- Whether an officer is about to bring somebody round.
function Police:rescues(person)
    for _, task in pairs(self.tasks) do if task.patient == person then return true end end
    return false
end

-- Whoever works at something may stop at any time.
function Police:stop(player)
    if not self.tasks[player] then return end
    self.tasks[player] = nil
    self.send(player.id, "police refused stopped")
end

-- What anybody starts with a key of the game. Returns whether it began.
function Police:try(player, deed)
    local reason = Burglary[deed](self, player)
    if reason then self.send(player.id, "police refused " .. reason) end
    return not reason
end

local verbs = {}

function verbs.mend(self, player) return Burglary.mendDoor(self, player) end
function verbs.unseal(self, player) return Burglary.unseal(self, player) end

function verbs.barrier(self, player, kind)
    if not kind:match("^[0-3]$") then return "invalid" end
    if kind == "0" then return self.cordon:pick(player) end
    return self.cordon:place(player, tonumber(kind))
end

-- Pack what lies here and write on the bag where it comes from.
function verbs.collect(self, player)
    if not Shift.may(player, "arrest") then return "rights" end
    if self.exhibits:full() then return "room" end
    local trace = self.traces:collect(player)
    if not trace then return "nothing" end
    local place = self.sim.game.location(self.sim.world, player)
    local entry = {kind = trace.kind, amount = trace.kind == "casing" and trace.amount or 1, officer = self:called(player),
                   serial = trace.kind == "casing" and trace.mark or nil, person = trace.kind == "blood" and trace.mark or nil,
                   origin = place}
    self.exhibits:add(entry)
    self:note(player, "Spur gesichert", Exhibits.title(entry) .. " · " .. place)
    self.traces:update()
    self:refresh()
    self.send(player.id, "police packed " .. Exhibits.title(entry))
end

-- Bring a car to its yard and return the name of that yard, or nothing if it is full.
local function tow(self, player, car, order)
    if order then
        Towing.carry(self.records, player, order)
        return Hookline.name
    end
    local yard = self.impound:tow(car, self:called(player))
    if not yard then return end
    self:note(player, "abgeschleppt", Registration.read(car) .. " · " .. yard.name)
    self:refresh()
    return yard.name
end

-- A private car needs an order with the reason, since its owner has to pay for it.
function verbs.tow(self, player, detail)
    local car, reason = self.impound:choose(player)
    if not car then return reason end
    if car.impound then return "impounded" end
    local order = car.plate and Towing.read(self.sim.world, detail)
    if car.plate and not (order and order.deed.car == car) then return "invalid" end
    local plate = Registration.read(car)
    return self:begin(player, "tow", 6, function()
        local now, why = self.impound:choose(player)
        return now ~= car and (why or "far") or nil
    end, function()
        local yard = tow(self, player, car, order)
        if not yard then return "yard" end
        self.send(player.id, "police towed " .. plate .. "\t" .. yard)
    end)
end

function verbs.free(self, player)
    local car, reason = self.impound:choose(player)
    if not car then return reason end
    if not car.impound then return "free" end
    self.impound:free(car)
    self:note(player, "freigegeben", Registration.read(car))
    self:refresh()
    self:tell(player, "freed")
end

-- The first number of every request about a person names them.
local function person(self, player, verb, detail)
    local id, value = detail:match("^(%d+) ?(.*)$")
    local other = self.sim.players[tonumber(id)]
    if not other or other == player or not other.created then return "far" end
    if not People.open[verb] and not Shift.may(player, "arrest") then return "rights" end
    return People[verb](self, player, other, value)
end

local handled = {cuff = true, tag = true, papers = true, search = true, seize = true, load = true, unload = true, aid = true}

function Police:receive(player, data)
    local verb, detail = data:match("^(%l+) ?(.*)$")
    if verb == "stop" then return self:stop(player) end
    if not player.state.duty or player.state.cuffs then return end
    local reason
    if handled[verb] then reason = person(self, player, verb, detail)
    elseif verbs[verb] then reason = verbs[verb](self, player, detail) end
    if reason then self.send(player.id, "police refused " .. reason) end
end

-- A shot drops a casing that carries the mark of its weapon.
function Police:shot(player, weapon)
    if not player.number then return end
    self.firearms:follow(player)
    local entry = self.firearms:of(player.number, weapon.id)[1]
    self.traces:casing(player, entry and entry.serial or "")
end

-- Whatever somebody buys, sells, lays down or picks up shows in the register of weapons at once.
function Police:observe(player)
    if player.created and player.number then self.firearms:follow(player) end
end

-- Colleagues see each other on the map, wherever they are on the two islands.
local function crew(self)
    for department = 1, 2 do
        local people, rows = {}, {}
        for _, player in pairs(self.sim.players) do
            if player.unit and player.unit.department == department then people[#people + 1] = player end
        end
        table.sort(people, function(a, b) return a.unit.number < b.unit.number end)
        for i, player in ipairs(people) do
            rows[i] = ("%d %d %d %d %d"):format(player.id, player.unit.number, player.unit.state, player.x, player.z)
        end
        for _, player in ipairs(people) do self.send(player.id, "police crew\n" .. table.concat(rows, "\n")) end
    end
end

-- Where everybody with a monitor is. The colours and the alarm belong to the tablet of the officer.
local function watch(self)
    local message = "police monitors\n" .. table.concat(self.bonds:update(), "\n")
    for _, player in pairs(self.sim.players) do
        if Shift.may(player, "arrest") and (message ~= "police monitors\n" or player.watching) then
            player.watching = message ~= "police monitors\n" or nil
            self.send(player.id, message)
        end
    end
end

function Police:join(player)
    self.bonds:join(player)
    self.impound:join(player)
    self.cordon:join(player)
end

-- Another figure may take over the connection. Nobody may mistake it for the one whose papers were checked.
function Police:leave(player)
    self.tasks[player] = nil
    for _, officer in pairs(self.sim.players) do
        if officer.inspected and officer.inspected[player] then
            officer.inspected[player] = nil
            self.send(officer.id, "police gone " .. player.id)
        end
    end
end

function Police:purge(number)
    self.firearms:purge(number)
    self.licences:purge(number)
    self.exhibits:purge(number)
    self.bonds:purge(number)
    self.traces:purge(number)
end

-- Called every sixth tick, like the rest of the exchange.
function Police:update()
    advance(self)
    self.cordon:run()
    if self.sim.tick % 30 ~= 0 then return end
    for _, player in pairs(self.sim.players) do self:observe(player) end
    self.traces:update()
    if self.sim.tick % Police.watch == 0 then watch(self) end
    if self.sim.tick % Police.crew == 0 then crew(self) end
end

return Police

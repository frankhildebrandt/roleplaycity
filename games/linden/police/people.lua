-- What an officer does with a person in front of them: cuffs, monitor, papers, bags, the way into a car and first aid.
-- Every function gets the service, the officer and the person, and returns the reason if it is refused.
local Acts = require("games.linden.activities")
local Desk = require("games.linden.records.desk")
local Economy = require("games.linden.economy.service")
local Exhibits = require("games.linden.police.exhibits")
local Firearms = require("games.linden.police.firearms")
local Locks = require("games.linden.vehicles.locks")
local Medics = require("games.linden.aid.medics")
local Reach = require("games.linden.garage.reach")
local Record = require("games.linden.economy.record")
local Restraint = require("games.linden.police.restraint")
local Seizure = require("games.linden.police.seizure")
local Shift = require("games.linden.jobs.shift")
local Wire = require("games.linden.records.wire")
local nearby = require("games.linden.social.nearby")
local People = {slow = 2}

local function asleep(player)
    return player.economy.rest > 0
end

-- Whoever runs, drives or holds a weapon has to be stopped by other means first.
function People.held(self, officer, person)
    local state = person.state
    if not nearby(self.sim.world, officer, person) then return "far" end
    if state.car or state.climb or state.lift or state.depth or person.climbing or person.flight then return "person" end
    if (person.speed or 0) > People.slow then return "running" end
    if state.weapon and not asleep(person) then return "armed" end
end

local function reach(officer)
    local state = officer.state
    if not state.activity and not state.device and not state.car and not state.sitting then Acts.begin(officer, 1) end
end

local function told(self, person, what)
    self.send(person.id, "police told " .. what)
end

-- Only handcuffs give the police its rights over somebody. Whoever was tied by civilians is a victim.
local function arrested(person)
    return person.state.cuffs ~= nil and not person.state.tie
end

-- Cuffs replace a tie, and taking them off opens it as well.
function People.cuff(self, officer, person, value)
    local kind = tonumber(value:match("^[012]$"))
    if not kind then return "invalid" end
    local reason = People.held(self, officer, person)
    if reason then return reason end
    if person.state.tie then self.exchange.robbery.ties:free(person)
    elseif (person.state.cuffs or 0) == kind then return end
    self.bonds:cuff(person, kind > 0 and kind or nil)
    reach(officer)
    told(self, person, "cuff" .. kind)
end

-- The ankle monitor. The number is the radius in metres around this spot, and zero takes it off.
function People.tag(self, officer, person, value)
    local radius = tonumber(value:match("^%d+$"))
    if radius ~= 0 and not Restraint.step(radius) then return "invalid" end
    local reason = People.held(self, officer, person)
    if reason then return reason end
    if radius == 0 and not person.state.monitor then return end
    local place = self.sim.game.location(self.sim.world, person)
    self.bonds:watch(person, radius > 0 and {radius = radius, x = math.floor(person.x + 0.5), z = math.floor(person.z + 0.5),
        place = place, officer = self:called(officer), at = clock.unix()} or nil)
    reach(officer)
    self:note(officer, radius > 0 and "Fußfessel angelegt" or "Fußfessel abgenommen",
        self:called(person) .. (radius > 0 and (" · %d m um %s"):format(radius, place) or ""))
    self:refresh()
    told(self, person, "tag " .. radius)
end

-- A look at the papers. The person notices it.
function People.papers(self, officer, person)
    if not person.number or not (nearby(self.sim.world, officer, person) or person.state.car and Reach.near(self.sim.world, officer,
        self.sim.world.vehicles.list[person.state.car])) then return "far" end
    local wanted = officer.unit and Desk.wanted(self.records, officer)[person.number]
    self.send(officer.id, "police card\n" .. Wire.row(person.id, person.number, person.characterAge or 0, wanted and 1 or 0,
        self.licences:valid(person.number, "drive") and 1 or 0, self.licences:valid(person.number, "arms") and 1 or 0,
        person.characterName or person.name))
    told(self, person, "papers")
end

local function searchable(self, officer, person)
    if not nearby(self.sim.world, officer, person) then return "far" end
    if not person.number then return "person" end
    if not arrested(person) and not asleep(person) then return "cuffs" end
end

local function inventory(self, officer, person)
    local e = person.economy
    local rows = Seizure.rows(e, self.firearms:serials(person, e))
    table.insert(rows, 1, Wire.row(person.id, e.cash))
    self.send(officer.id, "police bags\n" .. table.concat(rows, "\n"))
end

function People.search(self, officer, person)
    local reason = searchable(self, officer, person)
    if reason then return reason end
    reach(officer)
    told(self, person, "search")
    inventory(self, officer, person)
end

-- Cash, a whole bag or everything of one sort in one container goes into the evidence room, never to the officer.
-- Nothing that can fail may happen between the person and the room.
function People.seize(self, officer, person, data)
    local key, good = data:match("^([%w_%-]+) ?([%a%-]*)$")
    local reason = searchable(self, officer, person)
    if reason then return reason end
    if self.exhibits:full() then return "room" end
    if self.exhibits:offline() then return "error" end
    local draft = Record.copy(person.economy)
    local entries = key and Seizure.confiscate(draft, self.firearms:serials(person, draft), key, good)
    if not entries then return "gone" end
    for _, entry in ipairs(entries) do
        entry.person, entry.origin, entry.officer = person.number, self:called(person), self:called(officer)
    end
    if not Economy.commit(self.sim, person, draft) then return "error" end
    for _, entry in ipairs(entries) do self.exhibits:add(entry) end
    Economy.show(self.exchange, person)
    for _, entry in ipairs(entries) do
        self.firearms:mark(entry, Firearms.seized)
        self:note(officer, "sichergestellt", Exhibits.title(entry) .. " · " .. entry.origin)
    end
    self:refresh()
    told(self, person, "seize")
    inventory(self, officer, person)
end

-- The closest car that lets an officer load somebody.
local function transport(self, officer, person)
    for _, car in ipairs(Reach.list(self.sim.world, officer)) do
        if (not car.locked or Locks.holds(car, officer)) and not car.impound
            and self.sim.world.vehicles:load(car, person) then return car end
    end
end

function People.load(self, officer, person)
    local reason = People.held(self, officer, person)
    if reason then return reason end
    if not arrested(person) then return "cuffs" end
    if asleep(person) or person.state.sitting or person.state.bed or person.state.ragdoll then return "person" end
    if not transport(self, officer, person) then return "car" end
    told(self, person, "load")
end

function People.unload(self, officer, person)
    local world = self.sim.world
    local car = person.state.car and world.vehicles.list[person.state.car]
    if not car or not person.state.cuffs or not Reach.near(world, officer, car) then return "far" end
    if math.abs(car.speed) >= 1 then return "moving" end
    world.vehicles:leave(person)
    told(self, person, "unload")
end

-- The clinic has a defibrillator for this. The police only steps in while nobody else of the clinic could come, and then
-- finishes what it has begun.
function People.aid(self, officer, person)
    local function possible()
        if not asleep(person) then return "awake" end
        if person.dead then return "dead" end
        if self.sim.players[person.id] ~= person or not nearby(self.sim.world, officer, person) then return "far" end
        if Shift.base(officer) ~= 1 then return "rights" end
        if not self:rescues(person) and Medics.ready(self.sim, person) then return "medic" end
        local state = officer.state
        if state.car or state.carry or state.ragdoll or state.cuffs then return "busy" end
    end
    local reason = self:begin(officer, "aid", 8, possible, function()
        person.economy.rest = 1
        self.exchange.fates:spare(person)
        self:note(officer, "Erste Hilfe", self:called(person))
        self:tell(officer, "aid")
    end)
    if reason then return reason end
    self.tasks[officer].patient = person
end

-- Who may ask for what. Everything else needs the right to arrest.
People.open = {aid = true}

return People

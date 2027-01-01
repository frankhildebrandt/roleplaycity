-- What an officer does with a person in front of them: cuffs, monitor, papers, bags, the way into a car and first aid.
-- Every function gets the service, the officer and the person, and returns the reason if it is refused.
local Acts = require("games.linden.activities")
local Bags = require("games.linden.economy.bags")
local Bonds = require("games.linden.police.bonds")
local Desk = require("games.linden.records.desk")
local Economy = require("games.linden.economy.service")
local Exhibits = require("games.linden.police.exhibits")
local Firearms = require("games.linden.police.firearms")
local Goods = require("games.linden.economy.goods")
local Locks = require("games.linden.vehicles.locks")
local Reach = require("games.linden.garage.reach")
local Record = require("games.linden.economy.record")
local Restraint = require("games.linden.police.restraint")
local Shift = require("games.linden.jobs.shift")
local Wire = require("games.linden.records.wire")
local nearby = require("games.linden.social.nearby")
local People = {slow = 2}

local function asleep(player)
    return player.economy.rest > 0
end

-- Whoever runs, drives or holds a weapon has to be stopped by other means first.
local function held(self, officer, person)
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

function People.cuff(self, officer, person, value)
    local kind = tonumber(value:match("^[012]$"))
    if not kind then return "invalid" end
    local reason = held(self, officer, person)
    if reason then return reason end
    if (person.state.cuffs or 0) == kind then return end
    self.bonds:cuff(person, kind > 0 and kind or nil)
    reach(officer)
    told(self, person, "cuff" .. kind)
end

-- The ankle monitor. The number is the radius in metres around this spot, and zero takes it off.
function People.tag(self, officer, person, value)
    local radius = tonumber(value:match("^%d+$"))
    if radius ~= 0 and not Restraint.step(radius) then return "invalid" end
    local reason = held(self, officer, person)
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
    if not person.state.cuffs and not asleep(person) then return "cuffs" end
end

local function inventory(self, officer, person)
    self.firearms:follow(person)
    local e, rows = person.economy, {}
    for _, bag in ipairs({"pocket", "pack"}) do
        for _, good in ipairs(Goods) do
            local count = e[bag] and e[bag][good.id]
            if count then
                local serials = {}
                for i, entry in ipairs(self.firearms:of(person.number, good.id)) do serials[i] = entry.serial end
                rows[#rows + 1] = Wire.row(bag, good.id, count, table.concat(serials, " "))
            end
        end
    end
    self.send(officer.id, "police bags\n" .. Wire.row(person.id, e.cash) .. (#rows > 0 and "\n" or "") .. table.concat(rows, "\n"))
end

function People.search(self, officer, person)
    local reason = searchable(self, officer, person)
    if reason then return reason end
    reach(officer)
    told(self, person, "search")
    inventory(self, officer, person)
end

-- Everything of one kind in one bag goes into the evidence room, never into the pocket of the officer.
function People.seize(self, officer, person, data)
    local bag, id = data:match("^(%l+) (%l+)$")
    local reason = searchable(self, officer, person)
    if reason then return reason end
    if self.exhibits:full() then return "room" end
    local e = person.economy
    local draft = Record.decode(Record.encode(e))
    local origin, by = self:called(person), self:called(officer)
    local entries = {}
    if bag == "cash" then
        if e.cash == 0 then return "gone" end
        draft.cash = 0
        entries[1] = {kind = "cash", amount = e.cash}
    else
        local count = (bag == "pocket" or bag == "pack") and e[bag] and e[bag][id]
        if not count then return "gone" end
        for _ = 1, count do Bags.take(draft, bag, id) end
        if Firearms.is(id) then
            self.firearms:follow(person)
            local known = self.firearms:of(person.number, id)
            for i = 1, count do entries[i] = {kind = "item", good = id, serial = known[i] and known[i].serial} end
        else
            entries[1] = {kind = "item", good = id, amount = count}
        end
    end
    if not Economy.commit(self.sim, person, draft) then return "error" end
    for _, entry in ipairs(entries) do
        local weapon = entry.serial and self.firearms.bySerial[entry.serial]
        if weapon then self.firearms:set(weapon, Firearms.seized) end
        entry.person, entry.origin, entry.officer = person.number, origin, by
        self.exhibits:add(entry)
        self:note(officer, "sichergestellt", Exhibits.title(entry) .. " · " .. origin)
    end
    self.firearms:follow(person)
    self:refresh()
    self.send(person.id, "econ state ready - " .. Record.encode(person.economy))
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
    local reason = held(self, officer, person)
    if reason then return reason end
    if not person.state.cuffs then return "cuffs" end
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

-- The clinic always may. The police only steps in while nobody of the clinic is on duty.
local function medic(self, officer)
    if Shift.base(officer) == 2 then return true end
    if Shift.base(officer) ~= 1 then return false end
    for _, other in pairs(self.sim.players) do if Shift.base(other) == 2 then return false, "medic" end end
    return true
end

function People.aid(self, officer, person)
    local function possible()
        if not asleep(person) then return "awake" end
        if not nearby(self.sim.world, officer, person) then return "far" end
        local allowed, reason = medic(self, officer)
        if not allowed then return reason or "rights" end
        local state = officer.state
        if state.car or state.carry or state.ragdoll or state.cuffs then return "busy" end
    end
    return self:begin(officer, "aid", 8, possible, function()
        person.economy.rest = 1
        self:note(officer, "Erste Hilfe", self:called(person))
        self:tell(officer, "aid")
    end)
end

-- Who may ask for what. Everything else needs the right to arrest.
People.open = {aid = true}

return People

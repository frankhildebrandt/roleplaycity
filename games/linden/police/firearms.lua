-- The register of firearms. Every one carries a serial number and belongs to whoever has it on them or in
-- their locker. Things know no number, so the register follows what everybody online has. A bag that is laid down takes
-- its weapons out of the register, and whoever picks it up gets new numbers for them.
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Goods = require("games.linden.economy.goods")
local Weapons = require("games.linden.combat.weapons")
local Firearms = {held = 1, gone = 2, seized = 3, destroyed = 4, prefix = "TV",
                  states = {"Im Besitz", "Abgegeben", "Sichergestellt", "Vernichtet"}}
Firearms.__index = Firearms

function Firearms.is(id)
    return Weapons[id] ~= nil and Weapons[id].range ~= nil
end

function Firearms.new(database)
    local self = setmetatable({database = database, list = {}, bySerial = {}}, Firearms)
    for _, row in ipairs(database and database:read([[SELECT serial, good, owner, state, extract(epoch FROM at)
        FROM firearms ORDER BY at, serial]]) or {}) do
        local entry = {serial = row[1], good = row[2], owner = row[3], state = tonumber(row[4]), at = tonumber(row[5])}
        self.list[#self.list + 1], self.bySerial[entry.serial] = entry, entry
    end
    return self
end

local function save(self, entry)
    if not self.database then return end
    self.database:write([[INSERT INTO firearms (serial, good, owner, state, at) VALUES ($1, $2, $3, $4, to_timestamp($5))
        ON CONFLICT (serial) DO UPDATE SET owner = excluded.owner, state = excluded.state]],
        entry.serial, entry.good, entry.owner, entry.state, ("%.0f"):format(entry.at))
end

-- Five digits say nothing about the order of the sales.
local function serial(self)
    local code
    repeat code = ("%s-%05d"):format(Firearms.prefix, math.random(10000, 99999)) until not self.bySerial[code]
    return code
end

-- The weapons somebody has right now, the oldest first.
function Firearms:of(number, good)
    local list = {}
    for _, entry in ipairs(self.list) do
        if entry.owner == number and entry.state == Firearms.held and (not good or entry.good == good) then
            list[#list + 1] = entry
        end
    end
    return list
end

function Firearms:set(entry, state)
    if entry.state == state then return end
    entry.state = state
    save(self, entry)
end

local function register(self, player, weapon)
    local entry = {serial = serial(self), good = weapon.id, owner = player.number, state = Firearms.held, at = clock.unix()}
    self.list[#self.list + 1], self.bySerial[entry.serial] = entry, entry
    save(self, entry)
end

-- Visit every firearm of a person: pockets first, then hands and worn bags down to the innermost one, then the locker.
local function visit(e, found)
    local function look(thing) if Firearms.is(thing.id) then found(thing) end end
    Carried.each(e, look)
    if e.locker then Bags.each(e.locker, look) end
end

-- Register what was added since, and close the entry of what is gone. Every booking replaces the economy of a player, so
-- the same one has no news.
function Firearms:follow(player)
    if player.registered == player.economy then return end
    player.registered = player.economy
    local counts = {}
    visit(player.economy, function(thing) counts[thing.id] = (counts[thing.id] or 0) + 1 end)
    for _, weapon in ipairs(Weapons) do
        if weapon.range then
            local known, count = self:of(player.number, weapon.id), counts[weapon.id] or 0
            for i = #known, count + 1, -1 do self:set(known[i], Firearms.gone) end
            for _ = #known + 1, count do register(self, player, weapon) end
        end
    end
end

-- The serial number of each firearm in a copy of what the player has, by the thing itself.
function Firearms:serials(player, e)
    self:follow(player)
    local known, passed, serials = {}, {}, {}
    visit(e, function(thing)
        local id = thing.id
        known[id], passed[id] = known[id] or self:of(player.number, id), (passed[id] or 0) + 1
        local entry = known[id][passed[id]]
        serials[thing] = entry and entry.serial
    end)
    return serials
end

-- Change the state of all weapons an exhibit names.
function Firearms:mark(exhibit, state)
    for code in exhibit.serial:gmatch("%S+") do
        if self.bySerial[code] then self:set(self.bySerial[code], state) end
    end
end

-- The database removes the weapons of a figure that starts over by itself.
function Firearms:purge(number)
    for i = #self.list, 1, -1 do
        local entry = self.list[i]
        if entry.owner == number then
            self.bySerial[entry.serial] = nil
            table.remove(self.list, i)
        end
    end
end

function Firearms.name(entry)
    return Goods[entry.good].name
end

return Firearms

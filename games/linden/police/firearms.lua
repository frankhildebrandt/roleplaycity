-- The register of firearms. Every one carries a serial number and belongs to whoever bought it. Bags only count their
-- goods, so the register follows the bags of everybody who is online.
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

-- Register what was bought since, and close the entry of what was sold.
function Firearms:follow(player)
    local e = player.economy
    for _, weapon in ipairs(Weapons) do
        if weapon.range then
            local count = 0
            for _, bag in ipairs({"pocket", "pack", "locker"}) do count = count + (e[bag] and e[bag][weapon.id] or 0) end
            player.armoury = player.armoury or {}
            if player.armoury[weapon.id] ~= count then
                player.armoury[weapon.id] = count
                local known = self:of(player.number, weapon.id)
                for i = #known, count + 1, -1 do self:set(known[i], Firearms.gone) end
                for _ = #known + 1, count do register(self, player, weapon) end
            end
        end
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

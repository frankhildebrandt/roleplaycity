-- Changing the rates: who did it, what it was before and how to take it back. A change counts at once, and the database
-- keeps it over a restart.
local Chronicle = require("games.linden.records.chronicle")
local Rates = require("games.linden.treasury.rates")
local Log = Chronicle.extend({
    table = "economy_log", most = 5000, size = 50, numbers = {before = true, after = true, reverts = true},
    columns = {"name", "account", "rate", "before", "after", "reverts"},
})
local Settings = {Log = Log}
Settings.__index = Settings

-- A value that a newer server allowed stays as close as this one permits.
local function load(database)
    for _, row in ipairs(database:read("SELECT id, value FROM economy_rates")) do
        local rate, value = Rates.byID[row[1]], tonumber(row[2])
        if rate then Rates.apply(row[1], math.max(rate.least, math.min(rate.most, value))) end
    end
end

function Settings.new(database)
    Rates.reset()
    if database then load(database) end
    return setmetatable({database = database, log = Log:new(database)}, Settings)
end

local function store(self, by, rate, value, reverts)
    self.log:add({name = by.name, account = by.account, rate = rate.id, before = Rates.value(rate), after = value, reverts = reverts})
    Rates.apply(rate.id, value)
    if self.database then
        self.database:write([[INSERT INTO economy_rates (id, value) VALUES ($1, $2)
            ON CONFLICT (id) DO UPDATE SET value = excluded.value]], rate.id, ("%.0f"):format(value))
    end
end

local function offline(self)
    return self.database ~= nil and self.database.failed == true
end

-- Change a rate from the value that somebody saw. A great leap needs `sure`. Returns why nothing happened.
function Settings:set(by, id, before, value, sure)
    local rate = Rates.byID[id]
    if not rate or not Rates.valid(rate, value) then return "invalid" end
    if Rates.value(rate) ~= before then return "changed" end
    if value == before then return "same" end
    if not sure and Rates.far(before, value) then return "sure" end
    if offline(self) then return "offline" end
    store(self, by, rate, value, 0)
end

-- The number of the change that a rate stands at. Taking one back leads to the one before.
local function standing(self, id)
    local stack = {}
    for _, entry in ipairs(self.log.list) do
        if entry.rate == id and entry.reverts == 0 then stack[#stack + 1] = entry.id
        elseif entry.rate == id then table.remove(stack) end
    end
    return stack[#stack]
end

-- Take a change back, as long as nobody has changed the same rate since.
function Settings:undo(by, number)
    for _, entry in ipairs(self.log.list) do
        if entry.id == number then
            local rate = Rates.byID[entry.rate]
            if not rate or not Rates.valid(rate, entry.before) then return "gone" end
            if Rates.value(rate) ~= entry.after or standing(self, rate.id) ~= number then return "changed" end
            if offline(self) then return "offline" end
            return store(self, by, rate, entry.before, number)
        end
    end
    return "gone"
end

return Settings

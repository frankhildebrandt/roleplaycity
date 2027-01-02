-- What one robbery has taken from somebody in cash, no matter how many people take it, and how long somebody is left alone
-- after they stopped a scene. A robbery is over half an hour after the last cash was taken. Both outlast a disconnect and a
-- restart.
local Ledger = {cash = 50000, lasts = 30 * 60, calm = 30 * 60}
Ledger.__index = Ledger

function Ledger.new(database)
    local self = setmetatable({database = database, list = {}}, Ledger)
    for _, row in ipairs(database and database:read([[SELECT person, cents, extract(epoch FROM began), extract(epoch FROM calm)
        FROM robberies]]) or {}) do
        self.list[row[1]] = {cents = tonumber(row[2]), began = tonumber(row[3]), calm = tonumber(row[4])}
    end
    return self
end

-- The running robbery of a person, or a new one if the last one is over.
local function open(self, number)
    local entry = self.list[number]
    if not entry then entry = {cents = 0, began = 0, calm = 0} end
    if clock.unix() - entry.began >= Ledger.lasts then entry.cents, entry.began = 0, clock.unix() end
    self.list[number] = entry
    return entry
end

local function keep(self, number, entry)
    if not self.database then return end
    self.database:write([[INSERT INTO robberies (person, cents, began, calm) VALUES ($1, $2, to_timestamp($3), to_timestamp($4))
        ON CONFLICT (person) DO UPDATE SET cents = excluded.cents, began = excluded.began, calm = excluded.calm]],
        number, entry.cents, ("%.0f"):format(entry.began), ("%.0f"):format(entry.calm))
end

-- How many cents this robbery may still take.
function Ledger:left(number)
    return math.max(0, Ledger.cash - open(self, number).cents)
end

function Ledger:take(number, cents)
    local entry = open(self, number)
    entry.cents, entry.began = entry.cents + cents, clock.unix()
    keep(self, number, entry)
end

function Ledger:stop(number)
    local entry = open(self, number)
    entry.calm = clock.unix() + Ledger.calm
    keep(self, number, entry)
end

function Ledger:calms(number)
    return self.list[number] ~= nil and self.list[number].calm > clock.unix()
end

function Ledger:purge(number)
    self.list[number] = nil
end

return Ledger

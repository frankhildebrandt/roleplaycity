-- Who changed which car, from what to what. The oldest entries make room.
local Wire = require("games.linden.records.wire")
local Logbook = {most = 10000, page = 50}
Logbook.__index = Logbook

local columns = {"name", "account", "role", "car", "kind", "driver", "action", "before", "after"}

function Logbook.new(database)
    local self = setmetatable({database = database, list = {}, serial = 0}, Logbook)
    for i, row in ipairs(database and database:read([[SELECT id, extract(epoch FROM at), name, account, role, car, kind,
        coalesce(driver, ''), action, before, after FROM car_log ORDER BY id]]) or {}) do
        local entry = {id = tonumber(row[1]), at = tonumber(row[2])}
        for j, key in ipairs(columns) do entry[key] = row[j + 2] end
        entry.car, entry.kind = tonumber(entry.car), tonumber(entry.kind)
        self.list[i], self.serial = entry, entry.id
    end
    return self
end

function Logbook:add(entry)
    self.serial = self.serial + 1
    entry.id, entry.at = self.serial, clock.unix()
    self.list[#self.list + 1] = entry
    local old = #self.list > Logbook.most and table.remove(self.list, 1)
    if not self.database then return end
    self.database:write([[INSERT INTO car_log (id, name, account, role, car, kind, driver, action, before, after, at)
        VALUES ($1, $2, $3, $4, $5, $6, nullif($7, ''), $8, $9, $10, to_timestamp($11)) ON CONFLICT DO NOTHING]],
        entry.id, entry.name, entry.account, entry.role, entry.car, entry.kind, entry.driver, entry.action, entry.before,
        entry.after, ("%.0f"):format(entry.at))
    if old then self.database:write("DELETE FROM car_log WHERE id = $1", old.id) end
end

local function describe(entry)
    return Wire.row(entry.id, ("%.0f"):format(entry.at), entry.name, entry.account, entry.role, entry.car, entry.kind,
        entry.driver, entry.action, entry.before, entry.after)
end

function Logbook.read(line)
    local parts = Wire.split(line, "\t")
    local entry = {id = tonumber(parts[1]), at = tonumber(parts[2])}
    for i, key in ipairs(columns) do entry[key] = parts[i + 2] end
    entry.car, entry.kind = tonumber(entry.car), tonumber(entry.kind)
    return entry
end

-- One page of the entries that pass the test, the latest first, older than an id. Also tells whether more follow.
local function page(self, before, test)
    local rows = {}
    for i = #self.list, 1, -1 do
        local entry = self.list[i]
        if entry.id < before and test(entry) then
            if #rows == Logbook.page then return rows, true end
            rows[#rows + 1] = describe(entry)
        end
    end
    return rows, false
end

function Logbook:of(car, before)
    return page(self, before, function(entry) return entry.car == car.id and entry.kind == car.kind end)
end

-- Search the names of the people, the pseudonym of the account and the plate.
function Logbook:search(text, before)
    text = Wire.fold(text)
    return page(self, before, function(entry)
        local words = table.concat({entry.name, entry.account, entry.driver, ("LH-%02d"):format(entry.car)}, "\n")
        return Wire.fold(words):find(text, 1, true) ~= nil
    end)
end

return Logbook

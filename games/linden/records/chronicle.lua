-- A log that stays in memory and in one table of the database. The oldest entries make room. A log names its table,
-- its columns in the order of the wire, which of them are numbers, and how many entries it keeps and shows at once.
-- `along` is a change of the database that belongs to every entry, so both arrive together or not at all.
local Wire = require("games.linden.records.wire")
local Chronicle = {}

function Chronicle.extend(log)
    log.__index = log
    return setmetatable(log, {__index = Chronicle})
end

-- Parts are the number, the time and then all columns.
local function entry(log, parts)
    local result = {id = tonumber(parts[1]), at = tonumber(parts[2])}
    for i, key in ipairs(log.columns) do result[key] = log.numbers[key] and tonumber(parts[i + 2]) or parts[i + 2] end
    return result
end

function Chronicle.new(log, database)
    local self = setmetatable({database = database, list = {}, serial = 0}, log)
    if not database then return self end
    for i, row in ipairs(database:read(("SELECT id, extract(epoch FROM at), %s FROM %s ORDER BY id")
        :format(table.concat(log.columns, ", "), log.table))) do
        self.list[i] = entry(log, row)
        self.serial = self.list[i].id
    end
    return self
end

local function insertion(log)
    local marks = {}
    for i = 1, #log.columns do marks[i] = "$" .. i + 2 end
    return ("%sINSERT INTO %s (id, at, %s) VALUES ($1, to_timestamp($2), %s) ON CONFLICT DO NOTHING")
        :format(log.along and ("WITH along AS (%s) "):format(log.along) or "", log.table, table.concat(log.columns, ", "), table.concat(marks, ", "))
end

local function values(self, item)
    local list = {item.id, ("%.0f"):format(item.at)}
    for i, key in ipairs(self.columns) do list[i + 2] = item[key] end
    return list
end

-- "more" holds values for the change along with the entry that the entry itself does not show. They follow its own ones.
-- Returns the job of the database, if there is one.
function Chronicle:add(item, more)
    self.serial = self.serial + 1
    item.id, item.at = self.serial, clock.unix()
    self.list[#self.list + 1] = item
    local old = #self.list > self.most and table.remove(self.list, 1)
    if not self.database then return end
    local list = values(self, item)
    for _, value in ipairs(more or {}) do list[#list + 1] = value end
    local job = self.database:write(insertion(self), unpack(list))
    if old then self.database:write(("DELETE FROM %s WHERE id = $1"):format(self.table), old.id) end
    return job
end

-- One page of the entries that pass the test, the latest first, older than an id. Also tells whether more follow.
function Chronicle:page(before, test)
    local items = {}
    for i = #self.list, 1, -1 do
        local item = self.list[i]
        if item.id < before and (not test or test(item)) then
            if #items == self.size then return items, true end
            items[#items + 1] = item
        end
    end
    return items, false
end

function Chronicle:row(item)
    return Wire.row(unpack(values(self, item)))
end

-- The other end of the wire.
function Chronicle.read(log, line)
    return entry(log, Wire.split(line, "\t"))
end

return Chronicle

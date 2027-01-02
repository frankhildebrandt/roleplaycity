-- A database in memory that keeps the created articles and their log through a restart. It forgets everything else.
-- "slow" leaves every change undone, "failed" is a lost connection.
local Shelf = {}
Shelf.__index = Shelf
local tables = {"created_goods", "created_goods_log"}

function Shelf.new()
    local self = setmetatable({rows = {}, jobs = {}}, Shelf)
    for _, name in ipairs(tables) do self.rows[name] = {} end
    return self
end

function Shelf:migrate() end
function Shelf:flush() return true end
function Shelf:waiting() return 0 end

-- Lose some rows, as if the database came from an older backup. The result brings them back.
function Shelf:lose(first)
    local lost = {}
    for id, row in pairs(self.rows.created_goods) do if id >= first then lost[id] = row end end
    for id in pairs(lost) do self.rows.created_goods[id] = nil end
    return function() for id, row in pairs(lost) do self.rows.created_goods[id] = row end end
end

function Shelf:read(sql)
    local list, rows = {}, self.rows[sql:match(".*FROM ([%l_]+)")]
    for id, row in pairs(rows or {}) do list[#list + 1] = {id = id, row = row} end
    table.sort(list, function(a, b) return a.id < b.id end)
    for i, entry in ipairs(list) do list[i] = entry.row end
    return list
end

-- Keep an article and its entry in the log in the order of their later SELECT, with booleans as PostgreSQL writes them.
function Shelf:write(sql, ...)
    local job, values = {done = not self.slow}, {...}
    self.jobs[#self.jobs + 1] = job
    if not sql:find("^WITH along AS %(INSERT INTO created_goods .*%) INSERT INTO created_goods_log ") then return job end
    for i, value in ipairs(values) do
        if type(value) == "boolean" then value = value and "t" or "f" end
        values[i] = tostring(value)
    end
    local entry, item = {unpack(values, 1, 8)}, {unpack(values, 9)}
    table.remove(item, 2)
    self.rows.created_goods_log[tonumber(entry[1])], self.rows.created_goods[tonumber(item[1])] = entry, item
    return job
end

return Shelf

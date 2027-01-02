-- All articles of the project leadership. They are in the list of goods before anybody reads the first profile, cupboard
-- or bag. Nothing is ever deleted here, and a number belongs to one article for good.
local Fields = require("games.linden.creations.fields")
local Log = require("games.linden.creations.log")
local Numbers = require("games.linden.creations.numbers")
local Register = {}
Register.__index = Register
local columns = {"name", "text", "grams", "w", "h", "stack", "sign", "color", "state", "note", "retired", "issued",
                 "revision", "author", "account"}
local numbers = {grams = true, w = true, h = true, issued = true, revision = true}

-- The article goes along with the entry in the log, so the database takes both or none.
local function insertion()
    local first, marks, changes = #Log.columns + 3, {}, {}
    for i, column in ipairs(columns) do
        marks[i], changes[i] = "$" .. first + 2 + i, ("%s = excluded.%s"):format(column, column)
    end
    return ("INSERT INTO created_goods (id, code, at, %s) VALUES ($%d, $%d, to_timestamp($%d), %s) ON CONFLICT (id) DO UPDATE SET %s")
        :format(table.concat(columns, ", "), first, first + 1, first + 2, table.concat(marks, ", "), table.concat(changes, ", "))
end
Log.along = insertion()

local function load(row)
    local item = {index = tonumber(row[1]), at = tonumber(row[2])}
    for i, column in ipairs(columns) do
        local value = row[i + 2]
        if numbers[column] then value = tonumber(value)
        elseif column == "stack" or column == "retired" then value = value == "t" end
        item[column] = value
    end
    return item
end

function Register.new(database)
    local self = setmetatable({database = database, log = Log:new(database), list = {}, byIndex = {}}, Register)
    if not database then return self end
    for _, row in ipairs(database:read(("SELECT id, extract(epoch FROM at), %s FROM created_goods ORDER BY id")
        :format(table.concat(columns, ", ")))) do
        local item = load(row)
        self.list[#self.list + 1], self.byIndex[item.index] = item, item
        Fields.apply(item)
    end
    return self
end

-- Without the database a restart would forget what the profiles keep.
function Register:ready()
    return self.database ~= nil and not self.database.failed
end

-- Write the whole row and what happened to it, so that it does not matter how often the statement runs.
local function store(self, item, author, deed, amount, detail)
    local list = {item.index, Numbers.id(item.index), ("%.0f"):format(item.at)}
    for i, column in ipairs(columns) do list[i + 3] = item[column] end
    item.job = self.log:add({good = item.index, deed = deed, amount = amount, detail = detail, author = author.author,
                             account = author.account}, list)
end

local function details(item)
    local parts = {}
    for i, key in ipairs(Fields.order) do parts[i] = Fields.titles[key] .. ": " .. Fields.say(key, item[key]) end
    return table.concat(parts, "; ")
end

-- The number behind all that were ever given away. The log still knows an article whose row is lost.
local function vacant(self)
    local last = self.list[#self.list]
    local index = last and last.index or Numbers.first - 1
    for _, entry in ipairs(self.log.list) do index = math.max(index, entry.good) end
    return index + 1
end

-- Add an article with these checked fields, or nothing once all numbers are used up.
function Register:create(fields, author)
    local index = vacant(self)
    if index > Numbers.last then return end
    local item = {index = index, at = math.floor(clock.unix()), retired = false, issued = 0, revision = 1,
                  author = author.author, account = author.account}
    for _, key in ipairs(Fields.order) do item[key] = fields[key] end
    store(self, item, author, "created", 0, details(item))
    self.list[#self.list + 1], self.byIndex[index] = item, item
    Fields.apply(item)
    return item
end

-- Whether the database has the latest change. Before that no piece may leave, because after a crash the number would be
-- free again, or the piece would have another size.
function Register:safe(item)
    if item.job and item.job.done then item.job = nil end
    return item.job == nil
end

-- Whether these fields change something that is final.
function Register:final(item, fields)
    if item.issued == 0 then return false end
    for key in pairs(Fields.fixed) do if item[key] ~= fields[key] then return true end end
    return false
end

function Register:change(item, fields, author)
    local parts = {}
    for _, key in ipairs(Fields.order) do
        if item[key] ~= fields[key] then
            parts[#parts + 1] = ("%s: %s (vorher: %s)"):format(Fields.titles[key], Fields.say(key, fields[key]),
                Fields.say(key, item[key]))
            item[key] = fields[key]
        end
    end
    if #parts == 0 then return false end
    item.revision = item.revision + 1
    store(self, item, author, "changed", 0, table.concat(parts, "; "))
    Fields.apply(item)
    return true
end

function Register:retire(item, retired, author)
    item.retired, item.revision = retired, item.revision + 1
    store(self, item, author, retired and "retired" or "restored", 0, item.name)
end

function Register:issue(item, amount, author)
    item.issued = item.issued + amount
    store(self, item, author, "issued", amount, item.name)
end

return Register

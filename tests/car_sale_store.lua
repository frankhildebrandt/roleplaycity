-- Stands in for PostgreSQL where there is none: the tables of the private cars, which outlive a connection. Statements wait
-- in the queue of a connection until `flush`, so dropping the connection loses them like a crash does.
local History = require("games.linden.ownership.sale.history")
local tables = {cars = {}, keys = {}, sales = {}}
local writes = {}

local function on(start, apply) writes[#writes + 1] = {start = start, apply = apply} end

on("INSERT INTO cars", function(plate, owner, kind, code, condition, doors, garage)
    tables.cars[plate] = tables.cars[plate] or {plate, owner, kind, code, condition, doors, garage, "0", "", "f"}
end)
on("INSERT INTO car_keys", function(plate, figure) tables.keys[plate .. "\t" .. figure] = {plate, figure} end)
on("UPDATE cars SET code", function(plate, code, condition, doors)
    local car = tables.cars[plate]
    car[4], car[5], car[6] = code, condition, doors
end)
on(History.statement, function(id, plate, seller, buyer, sellerName, buyerName, at)
    if tables.sales[id] then return end
    tables.sales[id], tables.cars[plate][2] = {id, plate, seller, buyer, sellerName, buyerName, at}, buyer
    for key, entry in pairs(tables.keys) do if entry[1] == plate then tables.keys[key] = nil end end
end)

local function rows(from)
    local list = {}
    for _, row in pairs(from) do list[#list + 1] = row end
    table.sort(list, function(a, b) return a[1] < b[1] end)
    return list
end

local function read(_, sql)
    if sql:find("FROM cars", 1, true) then return rows(tables.cars) end
    if sql:find("FROM car_keys", 1, true) then return rows(tables.keys) end
    if sql:find("FROM car_sales", 1, true) then return rows(tables.sales) end
    return {}
end

return function()
    local queue = {}
    local database = {read = read, migrate = function() end}
    function database:write(sql, ...)
        local job = {sql = sql, values = {...}}
        for i, value in ipairs(job.values) do job.values[i] = tostring(value) end
        queue[#queue + 1] = job
        return job
    end
    function database:flush()
        for _, job in ipairs(queue) do
            for _, kind in ipairs(writes) do
                if job.sql:sub(1, #kind.start) == kind.start then kind.apply(unpack(job.values)) end
            end
            job.done = true
        end
        queue = {}
        return true
    end
    function database:waiting() return #queue end
    return database
end

local limit = require("engine.profiles").limit
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
-- The account of an organisation as one text record: the balance in cents, what figures have earned but not received yet,
-- and the latest entries of the cash book. Wages are in cent seconds, so a second of work counts without rounding.
local Record = {balance = 999999999999, entries = 500, wages = 1e15, purpose = 80}
local header = "^account1 (%d+) (%d+)\n()"

function Record.new()
    return {revision = 0, balance = 0, wages = {}, entries = {}}
end

-- A booking changes a copy, which only counts once it is saved. Entries never change, so both share them.
function Record.copy(account)
    local copy = {revision = account.revision, balance = account.balance, wages = {}, entries = {unpack(account.entries)}}
    for figure, sum in pairs(account.wages) do copy.wages[figure] = sum end
    return copy
end

local function whole(number, most)
    return number and number % 1 == 0 and number >= 0 and number <= most
end

-- Pay cents in or, with a negative sum, out. `by` has figure and name. Returns why that cannot be.
function Record.post(account, cents, by, purpose, time)
    if not Text.valid(purpose, Record.purpose) then return "invalid" end
    local balance = account.balance + cents
    if balance < 0 then return "funds" end
    if balance > Record.balance then return "limit" end
    account.balance = balance
    table.insert(account.entries, {time = time or clock.unix(), cents = cents, balance = balance, figure = by.figure,
                                   name = by.name, purpose = purpose})
    if #account.entries > Record.entries then table.remove(account.entries, 1) end
end

local function wages(lines, account)
    local figures = {}
    for figure in pairs(account.wages) do figures[#figures + 1] = figure end
    table.sort(figures)
    for _, figure in ipairs(figures) do lines[#lines + 1] = Wire.row("wage", figure, ("%.0f"):format(account.wages[figure])) end
end

-- Returns nothing if the record became too long.
function Record.encode(account)
    local lines = {("account1 %d %.0f"):format(account.revision, account.balance)}
    wages(lines, account)
    for _, entry in ipairs(account.entries) do
        lines[#lines + 1] = Wire.row("entry", entry.time, entry.cents, entry.balance, entry.figure, entry.name, entry.purpose)
    end
    lines[#lines + 1] = ""
    local data = table.concat(lines, "\n")
    return #data <= limit and data or nil
end

local kinds = {}

function kinds.wage(account, figure, sum)
    sum = tonumber(sum)
    if not whole(sum, Record.wages) or account.wages[figure] then return false end
    account.wages[figure] = sum
    return true
end

function kinds.entry(account, time, cents, balance, figure, name, purpose)
    local entry = {time = tonumber(time), cents = tonumber(cents), balance = tonumber(balance), figure = figure, name = name,
                   purpose = purpose}
    if not entry.time or not entry.cents or not whole(entry.balance, Record.balance) or not purpose
        or not Text.valid(purpose, Record.purpose) then return false end
    table.insert(account.entries, entry)
    return true
end

-- Nothing for a record that does not read exactly as it would be written, so nobody ever overwrites a damaged one.
function Record.decode(data)
    local revision, balance, start = data:match(header)
    if not revision then return end
    local account = Record.new()
    account.revision, account.balance = tonumber(revision), tonumber(balance)
    for line in data:sub(start):gmatch("([^\n]*)\n") do
        local fields = Wire.split(line, "\t")
        local read = kinds[fields[1]]
        if not read or not read(account, unpack(fields, 2)) then return end
    end
    return Record.encode(account) == data and account or nil
end

return Record

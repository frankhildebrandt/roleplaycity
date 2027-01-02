local limit = require("engine.profiles").limit
local Holdings = require("games.linden.accounts.holdings")
local Money = require("games.linden.economy.money")
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
-- The account of an organisation as one text record: the balance in cents, the wages that people have earned but not
-- received yet, and the latest entries of the cash book. Wages count in cents times seconds of a whole pay interval, so
-- only a pay day rounds. They belong to a pseudonym, so they go on for a figure that starts over.
-- A business adds its holdings.
local Record = {balance = 999999999999, entries = 1000, wages = 1e15, text = 160}
local header = "^account1 (%d+) (%d+)\n()"

function Record.new()
    local account = {revision = 0, balance = 0, wages = {}, entries = {}}
    Holdings.begin(account)
    return account
end

-- A booking changes a copy, which only counts once it is saved. Entries never change, so both share them.
function Record.copy(account)
    local copy = {revision = account.revision, balance = account.balance, wages = {}, entries = {unpack(account.entries)}}
    for owner, wage in pairs(account.wages) do copy.wages[owner] = {sum = wage.sum, name = wage.name} end
    Holdings.copy(account, copy)
    return copy
end

-- The number of the latest entry.
function Record.last(account)
    local entry = account.entries[#account.entries]
    return entry and entry.id or 0
end

-- Pay cents in or, with a negative sum, out. `by` has figure and name. Returns why that cannot be.
function Record.post(account, cents, by, purpose)
    if cents % 1 ~= 0 or not Text.valid(purpose, Record.text) or not Text.valid(by.name) or not Text.valid(by.figure) then
        return "invalid"
    end
    local balance = account.balance + cents
    if balance < 0 then return "funds" end
    if balance > Record.balance then return "limit" end
    account.balance = balance
    table.insert(account.entries, {id = Record.last(account) + 1, time = clock.unix(), cents = cents, balance = balance,
                                   figure = by.figure, name = by.name, purpose = purpose})
    if #account.entries > Record.entries then table.remove(account.entries, 1) end
end

-- Owe somebody more wages. `name` is how the account calls the person.
function Record.earn(account, owner, name, sum)
    local wage = account.wages[owner]
    account.wages[owner] = {sum = math.min(Record.wages, (wage and wage.sum or 0) + sum), name = name}
end

-- The open wage of somebody in whole cents.
function Record.due(account, owner)
    local wage = account.wages[owner]
    return wage and math.floor(wage.sum / Money.interval) or 0
end

-- Strike a wage that is paid. Less than a cent lapses, or everybody who ever worked would keep a line.
function Record.settle(account, owner, cents)
    local wage = account.wages[owner]
    wage.sum = wage.sum - cents * Money.interval
    if wage.sum < Money.interval then account.wages[owner] = nil end
end

local function wages(lines, account)
    local owners = {}
    for owner in pairs(account.wages) do owners[#owners + 1] = owner end
    table.sort(owners)
    for _, owner in ipairs(owners) do
        local wage = account.wages[owner]
        lines[#lines + 1] = Wire.row("wage", owner, ("%.0f"):format(wage.sum), wage.name)
    end
end

-- Entries never change, so the line of each is only worked out once.
local function line(entry)
    entry.line = entry.line or Wire.row("entry", entry.id, entry.time, entry.cents, ("%.0f"):format(entry.balance), entry.figure,
        entry.name, entry.purpose)
    return entry.line
end

-- Returns nothing if the record became too long.
function Record.encode(account)
    local lines = {("account1 %d %.0f"):format(account.revision, account.balance)}
    Holdings.write(lines, account)
    wages(lines, account)
    for _, entry in ipairs(account.entries) do lines[#lines + 1] = line(entry) end
    lines[#lines + 1] = ""
    local data = table.concat(lines, "\n")
    return #data <= limit and data or nil
end

-- The record of an account that is about to be saved. If it became too long, the oldest entries of the cash book make room,
-- so a long history never stops a booking. The latest one stays, because the next number follows from it.
function Record.fit(account)
    local data = Record.encode(account)
    while not data and #account.entries > 1 do
        account.entries = {unpack(account.entries, math.min(50, #account.entries - 1) + 1)}
        data = Record.encode(account)
    end
    return data
end

local kinds = setmetatable({}, {__index = Holdings.kinds})

function kinds.wage(account, owner, sum, name)
    sum = tonumber(sum)
    if not Wire.whole(sum, 0, Record.wages) or not name or account.wages[owner] then return false end
    account.wages[owner] = {sum = sum, name = name}
    return true
end

function kinds.entry(account, id, time, cents, balance, figure, name, purpose)
    local entry = {id = tonumber(id), time = tonumber(time), cents = tonumber(cents), balance = tonumber(balance),
                   figure = figure, name = name, purpose = purpose}
    if not entry.id or not entry.time or not entry.cents or not Wire.whole(entry.balance, 0, Record.balance) or not purpose then
        return false
    end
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

-- Whether a change can be read again. The entries up to number `known` were read or checked before.
function Record.sound(account, known)
    local first = #account.entries + 1
    while first > 1 and account.entries[first - 1].id > known do first = first - 1 end
    local fresh = setmetatable({entries = {unpack(account.entries, first)}}, {__index = account})
    return Record.decode(Record.encode(fresh)) ~= nil
end

return Record

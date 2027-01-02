-- The store of all records, which also keeps the books. Whenever a write changes the money in the records, the books go
-- to the disk in the same step, with the sources named by Flows. Whatever remains without a name counts as "unknown".
-- The ledger knows the money of everybody, also of those who are away, and keeps comparing it with the disk.
local Book = require("games.linden.treasury.book")
local Flows = require("games.linden.treasury.flows")
local Money = require("games.linden.economy.money")
local Worth = require("games.linden.treasury.worth")
local Ledger = {key = "$flows"}
Ledger.__index = Ledger

-- Money is in the records of figures and organisations, not in the squares of the world.
local function counts(name)
    return name ~= Ledger.key and name:find("^[%w_%-$]") ~= nil
end

local function complain(text)
    io.stderr:write(text .. "\n")
end

-- Put a name on the list for the audit.
local function enter(self, name)
    if not self.seen[name] then self.seen[name], self.names[#self.names + 1] = true, name end
end

-- The money in the record on the disk, or false. Nothing if the disk does not answer.
local function known(self, name)
    if self.worth[name] == nil then
        enter(self, name)
        local data, err = self.store:read(name)
        if err then return end
        self.worth[name] = data and Worth.read(name, data) or false
    end
    return self.worth[name]
end

-- The books on the disk, or nothing if it does not answer. A damaged record is put aside, and the next count starts from
-- what is there.
local function opened(self)
    if self.book then return self.book end
    local data, err = self.store:read(Ledger.key)
    if err then return end
    self.book = data and Book.decode(data)
    if self.book then return self.book end
    if data then
        complain("Could not read the books of the economy")
        if self.store.keep then self.store:keep(Ledger.key, "damaged", data) end
    end
    self.book = Book.new()
    return self.book
end

-- Write all records or none. Two known ones fit the older journal of pairs.
local function save(self, records, fresh)
    local a, b = records[1], records[2]
    if not b then return self.store:write(a[1], a[2]) end
    if #records == 2 and not fresh then return self.store:writePair(a[1], a[2], b[1], b[2]) end
    return self.store:writeAll(records)
end

-- Save records together with what the change means for the books. Until that is through the ledger knows nothing about
-- them, so after a Lua error it reads them again.
local function post(self, records, worths, notes)
    local before, old, fresh = opened(self), {}, false
    if not before then return false end
    local book = before
    if next(notes) then
        book = Book.copy(before)
        book.revision = book.revision + 1
        for source, cents in pairs(notes) do Book.add(book, source, cents, clock.unix()) end
        records[#records + 1] = {Ledger.key, Book.encode(book)}
    end
    self.book = nil
    for name in pairs(worths) do
        old[name], self.worth[name] = self.worth[name], nil
        fresh = fresh or not old[name]
    end
    local saved = save(self, records, fresh)
    for name, worth in pairs(worths) do
        if saved then self.worth[name] = worth else self.worth[name] = old[name] end
    end
    self.book = saved and book or before
    return saved
end

local function lost(self, cents)
    local day = Book.day(clock.unix())
    if self.complained ~= day then complain(("Money without a source: %.0f cents"):format(cents)) end
    self.complained = day
end

-- What a write means for the money. A figure without any gets the welcome of a new one. So does the one that follows a dead
-- figure, whose money is gone. Nothing if the state before is not known.
local function change(self, records)
    local worths, notes, rest = {}, {}, 0
    for source, cents in pairs(Flows.current or {}) do notes[source], rest = cents, rest - cents end
    for _, record in ipairs(records) do
        local name, data = record[1], record[2]
        if counts(name) and type(data) == "string" then
            local before, after = known(self, name), Worth.read(name, data) or false
            if before == nil then return end
            if not before and after and after.till == 0 and name:sub(1, 1) ~= "$" and not notes.welcome then
                notes.welcome, rest = Money.cash + Money.bank, rest - Money.cash - Money.bank
            elseif before and before.dead and after and not after.dead then
                local left, welcome = Worth.total(before), Worth.total(after)
                notes.estate, notes.welcome, rest = -left, welcome, rest + left - welcome
            end
            worths[name], rest = after, rest + Worth.total(after) - Worth.total(before)
        end
    end
    if rest ~= 0 then notes.unknown = (notes.unknown or 0) + rest end
    return worths, notes, rest
end

local function put(self, records)
    local worths, notes, rest = change(self, records)
    if not worths then return false end
    local saved = post(self, records, worths, notes)
    if saved and rest ~= 0 then lost(self, rest) end
    return saved
end

function Ledger:write(name, data) return put(self, {{name, data}}) end
function Ledger:writePair(a, first, b, second) return put(self, {{a, first}, {b, second}}) end
function Ledger:writeAll(records) return put(self, {unpack(records)}) end
function Ledger:read(name) return self.store:read(name) end

-- Count all records, also of those who are away, and compare the sum with the books. The first count opens them. It waits
-- until every record was read, or the money of somebody would seem to be gone. Only the start reads them here, later the
-- audit brings one at a time.
local function census(self, starting)
    if not self.listed then
        local names = self.store.names and self.store:names()
        if not names then return end
        for _, name in ipairs(names) do if counts(name) then enter(self, name) end end
        self.listed = true
    end
    if starting then for _, name in ipairs(self.names) do known(self, name) end end
    local sum = 0
    for _, name in ipairs(self.names) do
        if self.worth[name] == nil then return end
        sum = sum + Worth.total(self.worth[name])
    end
    local book = opened(self)
    if not book then return end
    local change, first = sum - Book.net(book.all), not book.all.opening
    self.counted = change == 0 and not first or post(self, {}, {}, {[first and "opening" or "unknown"] = change})
    if self.counted and change ~= 0 and not first then lost(self, change) end
end

-- Wrap a store. One that cannot write several records in one step gets no books, and one that cannot list its records is
-- only watched from now on.
function Ledger.new(store)
    if not store.writeAll then return end
    local self = setmetatable({store = store, directory = store.directory, worth = {}, seen = {}, names = {}, cursor = 0}, Ledger)
    for _, method in ipairs({"archive", "keep", "recover", "path"}) do
        if store[method] then self[method] = function(_, ...) return store[method](store, ...) end end
    end
    census(self, true)
    return self
end

-- Compare the next record with what the ledger knows of it. Returns the difference if somebody else changed it. This reads
-- one record. If the ledger does not know it yet, that is all, and a count that could not finish goes on with it.
function Ledger:audit()
    if not self.counted then census(self) end
    if #self.names == 0 then return end
    self.cursor = self.cursor % #self.names + 1
    local name = self.names[self.cursor]
    if self.worth[name] == nil then known(self, name) return end
    local data, err = self.store:read(name)
    if err then return end
    local found = data and Worth.read(name, data) or false
    local change = Worth.total(found) - Worth.total(self.worth[name])
    if change == 0 then return end
    lost(self, change)
    post(self, {}, {[name] = found}, {unknown = change})
    return change
end

-- The money in circulation by where it is, as far as the ledger knows, and whether that is everything.
function Ledger:circulation()
    local sum, complete = {cash = 0, bank = 0, till = 0}, self.counted == true
    for _, name in ipairs(self.names) do
        local worth = self.worth[name]
        if worth == nil then complete = false end
        if worth then for place in pairs(sum) do sum[place] = sum[place] + worth[place] end end
    end
    return sum, complete
end

-- Nothing while the disk does not answer.
function Ledger:books()
    return opened(self)
end

return Ledger

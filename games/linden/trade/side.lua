-- What one person has laid on the table of a trade: references to things they still carry, and cash. Nothing leaves the bags
-- before the booking, so a row only counts as long as the very same thing lies in its place.
local Codec = require("games.linden.economy.codec")
local Exhibits = require("games.linden.police.exhibits")
local Record = require("games.linden.economy.record")
local Transfer = require("games.linden.handover.transfer")
local Side = {most = 12}
Side.__index = Side

function Side.new(player, firearms)
    return setmetatable({player = player, firearms = firearms, rows = {}, cash = 0, economy = player.economy}, Side)
end

-- Take everything out of a draft, cash in the end. Returns what the booking needs, or nothing and the first row that is not
-- there any more, zero for the cash.
function Side:pack()
    local draft = Record.copy(self.player.economy)
    local serials, packages = self.firearms:serials(self.player, draft), {}
    for i, row in ipairs(self.rows) do
        local _, thing = Transfer.find(draft, row.key, row.slot)
        local package = thing and Codec.encode(thing) == row.mark
            and Transfer.take(draft, serials, row.key, row.slot, row.count)
        if not package then return nil, i end
        packages[i] = package
    end
    if self.cash > 0 then
        local package = Transfer.pay(draft, self.cash)
        if not package then return nil, 0 end
        packages[#packages + 1] = package
    end
    return {player = self.player, draft = draft, packages = packages}
end

local function find(self, key, slot)
    for i, row in ipairs(self.rows) do if row.key == key and row.slot == slot then return i end end
end

-- Lay a thing on the table, or change the units of one that lies there. Zero units stand for all of them. Returns the
-- reason if that is not possible.
function Side:put(key, slot, count)
    local _, thing, seen = Transfer.find(self.player.economy, key, slot)
    if not thing or count > (thing.count or 1) then return "changed" end
    local place = find(self, key, slot) or #self.rows + 1
    if place > Side.most then return "many" end
    local before = self.rows[place]
    self.rows[place] = {key = key, slot = slot, count = count == 0 and thing.count or count, good = thing.id,
                        mark = Codec.encode(thing), seen = seen}
    local side = self:pack()
    if not side then
        self.rows[place] = before
        return "inside"
    end
    self.rows[place].title = Exhibits.title(side.packages[place], math.huge)
end

function Side:drop(key, slot)
    local place = find(self, key, slot)
    if not place then return "changed" end
    table.remove(self.rows, place)
end

function Side:pay(cents)
    if cents > self.player.economy.cash then return "funds" end
    self.cash = cents
end

-- Remove whatever has been moved, used up or spent in the meantime. Returns whether the table has changed.
function Side:review()
    if self.economy == self.player.economy then return false end
    self.economy = self.player.economy
    local changed = false
    while true do
        local side, wrong = self:pack()
        if side then return changed end
        changed = true
        if wrong == 0 then self.cash = 0 else table.remove(self.rows, wrong) end
    end
end

function Side:empty()
    return #self.rows == 0 and self.cash == 0
end

-- The only thing of a side, if everybody saw it before.
function Side:open()
    local row = self.rows[1]
    return #self.rows == 1 and row.seen and row.good or nil
end

return Side

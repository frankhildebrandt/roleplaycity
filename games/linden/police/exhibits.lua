-- The evidence room. What an officer takes from a person or picks up at a scene is packed under a number and a label.
-- Kinds: "item" and "cash" come from a bag, "casing" and "blood" from the ground.
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Exhibits = {most = 2000, label = 120, kinds = {item = true, cash = true, casing = true, blood = true}}
Exhibits.__index = Exhibits

function Exhibits.new(database)
    local self = setmetatable({database = database, list = {}, byID = {}, serial = 0}, Exhibits)
    for _, row in ipairs(database and database:read([[SELECT id, kind, good, amount, serial, coalesce(person::text, ''), origin,
        label, officer, extract(epoch FROM at) FROM exhibits ORDER BY id]]) or {}) do
        local entry = {id = tonumber(row[1]), kind = row[2], good = row[3], amount = tonumber(row[4]), serial = row[5],
                       person = row[6] ~= "" and row[6] or nil, origin = row[7], label = row[8], officer = row[9],
                       at = tonumber(row[10])}
        self.list[#self.list + 1], self.byID[entry.id] = entry, entry
        self.serial = entry.id
    end
    return self
end

local function write(self, sql, ...)
    if self.database then self.database:write(sql, ...) end
end

function Exhibits:full()
    return #self.list >= Exhibits.most
end

function Exhibits:add(entry)
    self.serial = self.serial + 1
    entry.id, entry.at, entry.label = self.serial, clock.unix(), ""
    entry.good, entry.serial, entry.amount = entry.good or "", entry.serial or "", entry.amount or 1
    self.list[#self.list + 1], self.byID[entry.id] = entry, entry
    write(self, [[INSERT INTO exhibits (id, kind, good, amount, serial, person, origin, label, officer, at)
        VALUES ($1, $2, $3, $4, $5, nullif($6, '')::integer, $7, $8, $9, to_timestamp($10)) ON CONFLICT DO NOTHING]],
        entry.id, entry.kind, entry.good, entry.amount, entry.serial, entry.person or "", entry.origin, "", entry.officer,
        ("%.0f"):format(entry.at))
    return entry
end

function Exhibits:name(entry, label)
    entry.label = label
    write(self, "UPDATE exhibits SET label = $2 WHERE id = $1", entry.id, label)
end

function Exhibits:remove(entry)
    self.byID[entry.id] = nil
    for i, other in ipairs(self.list) do if other == entry then table.remove(self.list, i) break end end
    write(self, "DELETE FROM exhibits WHERE id = $1", entry.id)
end

-- The bag of a figure that starts over stays, but belongs to nobody any more.
function Exhibits:purge(number)
    for _, entry in ipairs(self.list) do if entry.person == number then entry.person = nil end end
    write(self, "UPDATE exhibits SET person = NULL WHERE person = $1", number)
end

-- What lies in the bag, in words.
function Exhibits.title(entry)
    if entry.kind == "cash" then return "Bargeld " .. Money.format(entry.amount) end
    if entry.kind == "casing" then return entry.amount == 1 and "Patronenhülse" or entry.amount .. " Patronenhülsen" end
    if entry.kind == "blood" then return "Blutprobe" end
    return (entry.amount > 1 and entry.amount .. " × " or "") .. (Goods[entry.good] and Goods[entry.good].name or "Gegenstand")
end

return Exhibits

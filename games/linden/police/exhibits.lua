-- The evidence room. What an officer takes from a person or picks up at a scene is packed under a number and a label.
-- Kinds: "item", "cash" and "bag" come from a person, "casing", "blood" and "tie" from the ground. A "bag" keeps its
-- content as the same text as a saved profile and lists the serial numbers of all weapons inside. A "tie" names its article.
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Exhibits = {most = 2000, label = 120, sorts = 3, owned = {item = true, cash = true, bag = true}}
Exhibits.__index = Exhibits

function Exhibits.new(database)
    local self = setmetatable({database = database, list = {}, byID = {}, serial = 0}, Exhibits)
    for _, row in ipairs(database and database:read([[SELECT id, kind, good, amount, serial, coalesce(person::text, ''), origin,
        label, officer, extract(epoch FROM at), content FROM exhibits ORDER BY id]]) or {}) do
        local entry = {id = tonumber(row[1]), kind = row[2], good = row[3], amount = tonumber(row[4]), serial = row[5],
                       person = row[6] ~= "" and row[6] or nil, origin = row[7], label = row[8], officer = row[9],
                       at = tonumber(row[10]), content = row[11]}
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

-- Nothing moves between a person and the evidence room while the database does not answer.
function Exhibits:offline()
    return self.database ~= nil and self.database.failed == true
end

function Exhibits:add(entry)
    self.serial = self.serial + 1
    entry.id, entry.at, entry.label = self.serial, clock.unix(), ""
    entry.good, entry.serial, entry.amount = entry.good or "", entry.serial or "", entry.amount or 1
    entry.content = entry.content or ""
    self.list[#self.list + 1], self.byID[entry.id] = entry, entry
    write(self, [[INSERT INTO exhibits (id, kind, good, amount, serial, person, origin, label, officer, at, content)
        VALUES ($1, $2, $3, $4, $5, nullif($6, '')::integer, $7, $8, $9, to_timestamp($10), $11) ON CONFLICT DO NOTHING]],
        entry.id, entry.kind, entry.good, entry.amount, entry.serial, entry.person or "", entry.origin, "", entry.officer,
        ("%.0f"):format(entry.at), entry.content)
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

-- The first sorts inside of a whole bag and how many more there are.
local function inside(content, sorts)
    local bag, counts, names = Codec.decode(content), {}, {}
    if not bag then return "" end
    Bags.each(bag, function(thing)
        if not counts[thing.id] then names[#names + 1] = thing.id end
        counts[thing.id] = (counts[thing.id] or 0) + (thing.count or 1)
    end)
    if #names == 0 then return ", leer" end
    local words = {}
    for i = 1, math.min(#names, sorts) do
        local count = counts[names[i]]
        words[i] = (count > 1 and count .. " × " or "") .. Goods[names[i]].name
    end
    local more = #names - #words
    return " mit " .. table.concat(words, ", ")
        .. (more > 0 and (" und %d weitere%s"):format(more, more == 1 and "r Sorte" or "n Sorten") or "")
end

local remains = {ziptie = "Durchtrennter Kabelbinder", rope = "Durchtrenntes Seil"}

-- What was packed, in words. "sorts" says how many of the sorts in a bag have a name.
function Exhibits.title(entry, sorts)
    if entry.kind == "cash" then return "Bargeld " .. Money.format(entry.amount) end
    if entry.kind == "casing" then return entry.amount == 1 and "Patronenhülse" or entry.amount .. " Patronenhülsen" end
    if entry.kind == "blood" then return "Blutprobe" end
    if entry.kind == "tie" then return remains[entry.good] end
    if entry.kind == "bag" then return Goods[entry.good].name .. inside(entry.content, sorts or Exhibits.sorts) end
    return (entry.amount > 1 and entry.amount .. " × " or "") .. (Goods[entry.good] and Goods[entry.good].name or "Gegenstand")
end

return Exhibits

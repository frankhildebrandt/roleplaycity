-- The register of firearms. Every one carries a serial number and belongs to whoever has it on them or in
-- their locker. Things know no number, so the register follows what everybody online has. A weapon in a bag on the ground
-- goes by the name of the outermost bag and by the person who had it last. If that figure starts over it has no owner until
-- somebody takes it out. The cupboard of a flat counts as such a bag. A weapon that somebody was slipped without
-- knowing stays registered to its former owner, and its "bag" names the person who really has it behind a "@".
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Goods = require("games.linden.economy.goods")
local Weapons = require("games.linden.combat.weapons")
local Firearms = {held = 1, gone = 2, seized = 3, destroyed = 4, laid = 5, prefix = "TV",
                  states = {"Im Besitz", "Abgegeben", "Sichergestellt", "Vernichtet", "Abgelegt"}}
Firearms.__index = Firearms

function Firearms.is(id)
    return Weapons[id] ~= nil and Weapons[id].range ~= nil
end

function Firearms.new(database)
    local self = setmetatable({database = database, list = {}, bySerial = {}}, Firearms)
    for _, row in ipairs(database and database:read([[SELECT serial, good, owner, state, extract(epoch FROM at), bag
        FROM firearms ORDER BY at, serial]]) or {}) do
        local entry = {serial = row[1], good = row[2], owner = row[3] ~= "" and row[3] or nil, state = tonumber(row[4]),
                       at = tonumber(row[5]), bag = row[6]}
        if entry.state == Firearms.gone and entry.bag ~= "" then entry.state = Firearms.laid end
        self.list[#self.list + 1], self.bySerial[entry.serial] = entry, entry
    end
    return self
end

-- The previous server knows four states only. For it a weapon in a bag on the ground is given away, as it always was.
local function save(self, entry)
    if not self.database then return end
    self.database:write([[INSERT INTO firearms (serial, good, owner, state, at, bag)
        VALUES ($1, $2, NULLIF($3, '')::integer, $4, to_timestamp($5), $6) ON CONFLICT (serial)
        DO UPDATE SET owner = excluded.owner, state = excluded.state, bag = excluded.bag]],
        entry.serial, entry.good, entry.owner or "", entry.state == Firearms.laid and Firearms.gone or entry.state,
        ("%.0f"):format(entry.at), entry.bag)
end

-- Five digits say nothing about the order of the sales.
local function serial(self)
    local code
    repeat code = ("%s-%05d"):format(Firearms.prefix, math.random(10000, 99999)) until not self.bySerial[code]
    return code
end

-- Who has a weapon on them or in their locker.
local function holder(entry)
    return entry.state == Firearms.held and (entry.bag:match("^@(.+)$") or entry.owner) or nil
end

-- The weapons registered to somebody, the oldest first, including those they slipped somebody else.
function Firearms:owned(number)
    local list = {}
    for _, entry in ipairs(self.list) do
        if entry.owner == number and entry.state == Firearms.held then list[#list + 1] = entry end
    end
    return list
end

-- The weapons somebody has right now, the oldest first, no matter who they are registered to.
function Firearms:of(number, good)
    local list = {}
    for _, entry in ipairs(self.list) do
        if holder(entry) == number and (not good or entry.good == good) then
            list[#list + 1] = entry
        end
    end
    return list
end

-- The weapons in the bag with this name on the ground, the oldest first.
local function inside(self, key)
    local list = {}
    for _, entry in ipairs(self.list) do if entry.bag == key then list[#list + 1] = entry end end
    return list
end

-- `bag` names the bag on the ground around a weapon that is laid down.
local function update(self, entry, state, owner, bag)
    if entry.state == state and entry.owner == owner and entry.bag == bag then return end
    entry.state, entry.owner, entry.bag = state, owner, bag
    save(self, entry)
end

function Firearms:set(entry, state)
    update(self, entry, state, entry.owner, "")
end

local function register(self, player, weapon)
    local entry = {serial = serial(self), good = weapon.id, owner = player.number, state = Firearms.held, at = clock.unix(),
                   bag = ""}
    self.list[#self.list + 1], self.bySerial[entry.serial] = entry, entry
    save(self, entry)
end

-- Visit every firearm of a person: pockets first, then hands and worn bags down to the innermost one, then the locker.
local function visit(e, found)
    local function look(thing) if Firearms.is(thing.id) then found(thing) end end
    Carried.each(e, look)
    if e.locker then Bags.each(e.locker, look) end
end

-- Register what was added since, and close the entry of what is gone. Every booking replaces the economy of a player, so
-- the same one has no news.
function Firearms:follow(player)
    if player.registered == player.economy then return end
    player.registered = player.economy
    local counts = {}
    visit(player.economy, function(thing) counts[thing.id] = (counts[thing.id] or 0) + 1 end)
    for _, weapon in ipairs(Weapons) do
        if weapon.range then
            local known, count = self:of(player.number, weapon.id), counts[weapon.id] or 0
            for i = #known, count + 1, -1 do self:set(known[i], Firearms.gone) end
            for _ = #known + 1, count do register(self, player, weapon) end
        end
    end
end

-- Give each firearm of a walk the next entry of its sort. Returns the entries that are left over.
local function match(entries, list, walk)
    local sorts = {}
    for _, entry in ipairs(list) do
        sorts[entry.good] = sorts[entry.good] or {}
        table.insert(sorts[entry.good], entry)
    end
    walk(function(thing) entries[thing] = sorts[thing.id] and table.remove(sorts[thing.id], 1) end)
    return sorts
end

-- The entry of each firearm in a copy of what the player has, by the thing itself.
function Firearms:entries(player, e)
    self:follow(player)
    local entries = {}
    match(entries, self:of(player.number), function(found) visit(e, found) end)
    return entries
end

function Firearms:serials(player, e)
    local serials = {}
    for thing, entry in pairs(self:entries(player, e)) do serials[thing] = entry.serial end
    return serials
end

-- Add the entries of a copy of a bag on the ground. A weapon from before the register knew bags has none. An entry
-- without a weapon is closed.
function Firearms:open(entries, bag)
    local rest = match(entries, inside(self, bag.key), function(found) Bags.each(bag, found) end)
    for _, sort in pairs(rest) do
        for _, entry in ipairs(sort) do self:set(entry, Firearms.gone) end
    end
end

-- After a booking every known weapon is either in the bag on the ground or belongs to the player. Whoever lays down a
-- slipped weapon leaves the register as it is.
function Firearms:hand(player, entries, bag)
    local laid = {}
    if bag then Bags.each(bag, function(thing) laid[thing] = true end) end
    for thing, entry in pairs(entries) do
        if laid[thing] then
            if entry.bag ~= bag.key then update(self, entry, Firearms.laid, entry.owner, bag.key) end
        elseif holder(entry) ~= player.number then update(self, entry, Firearms.held, player.number, "") end
    end
end

-- The weapons in a package keep their numbers and belong to somebody else from now on.
function Firearms:pass(package, player)
    for code in package.serial:gmatch("%S+") do
        if self.bySerial[code] then update(self, self.bySerial[code], Firearms.held, player.number, "") end
    end
end

-- The same without the knowledge of that person. The register does not change, unless the weapon returns to its owner.
function Firearms:slip(package, player)
    for code in package.serial:gmatch("%S+") do
        local entry = self.bySerial[code]
        if entry then update(self, entry, Firearms.held, entry.owner, entry.owner == player.number and "" or "@" .. player.number) end
    end
end

-- Change the state of all weapons an exhibit names.
function Firearms:mark(exhibit, state)
    for code in exhibit.serial:gmatch("%S+") do
        if self.bySerial[code] then self:set(self.bySerial[code], state) end
    end
end

-- A figure that starts over takes its weapons along, except for those in a bag on the ground or in a cupboard. The
-- database learns this together with the end of the number. What others slipped the figure is gone, and what it slipped
-- others belongs to those from now on.
function Firearms:purge(number)
    for i = #self.list, 1, -1 do
        local entry = self.list[i]
        local who = holder(entry)
        if entry.owner ~= number then
            if who == number then self:set(entry, Firearms.gone) end
        elseif who and who ~= number then
            update(self, entry, Firearms.held, who, "")
        elseif entry.bag ~= "" then
            entry.owner = nil
        else
            self.bySerial[entry.serial] = nil
            table.remove(self.list, i)
        end
    end
end

function Firearms.name(entry)
    return Goods[entry.good].name
end

return Firearms

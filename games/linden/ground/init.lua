local Corrections = require("engine.corrections")
local Bags = require("games.linden.economy.bags")
local book = require("games.linden.economy.booking")
local Cells = require("games.linden.ground.cells")
local Keys = require("games.linden.economy.keys")
local Reach = require("games.linden.ground.reach")
-- Bags that lie in the world with everything in them. They stay until somebody picks them up. Each square of the
-- island is read from disk once somebody comes near it. A damaged one stays closed and is tried again after "patience"
-- seconds.
local Ground = {patience = 60}
Ground.__index = Ground

-- "sift" drops what has become void from the entries of a square and returns whether anything was. It runs whenever a square
-- is read, so the record on the disk may stay as it is until the next booking there.
function Ground.new(sessions, sift)
    return setmetatable({sessions = sessions, sift = sift, cells = {}, versions = {}, unreadable = {}}, Ground)
end

local function load(self, name)
    local data, err
    if self.sessions then data, err = self.sessions.store:read(name) end
    local entries = not err and (data and Cells.decode(data) or not data and {})
    if entries and self.sift then self.sift(entries) end
    if entries then return entries end
    if not self.unreadable[name] then io.stderr:write("Could not load the bags of a square\n") end
    self.unreadable[name] = clock.now() + Ground.patience
end

function Ground:cell(i, j)
    local name = Cells.name(i, j)
    if not self.cells[name] and clock.now() >= (self.unreadable[name] or 0) then self.cells[name] = load(self, name) end
    return self.cells[name], name
end

-- Counts how often a bag has appeared, moved or vanished in a square.
function Ground:version(name)
    return self.versions[name] or 0
end

-- Sift all squares that are in memory again.
function Ground:tidy()
    for name, cell in pairs(self.cells) do
        if self.sift and self.sift(cell) then self.versions[name] = self:version(name) + 1 end
    end
end

-- Visit the readable squares that touch a circle, with the distance of each.
function Ground:squares(x, z, radius, visit)
    local left, back = Cells.index(x - radius, z - radius)
    local right, front = Cells.index(x + radius, z + radius)
    for i = left, right do
        for j = back, front do
            local cell, name = self:cell(i, j)
            if cell then visit(cell, name, Cells.distance(i, j, x, z)) end
        end
    end
end

-- Visit the bags in all squares around a point.
function Ground:around(x, z, radius, visit)
    self:squares(x, z, radius, function(cell)
        for key, entry in pairs(cell) do visit(key, entry) end
    end)
end

function Ground:spots(x, z)
    local spots = {}
    self:around(x, z, 3, function(key, entry) spots[key] = entry.spot end)
    return spots
end

-- The bag with this name, if the player can get hold of it.
function Ground:reach(world, player, key)
    local found
    self:squares(player.x, player.z, Reach.distance, function(cell) found = found or cell[key] end)
    return found and Reach.to(world, player, found.spot) and found
end

-- Rename a bag and those inside it as long as another one around the spot has the same name. That only happens after the
-- clock of the server was set back.
function Ground:distinguish(bag, spot, radius)
    local names = {}
    local function taken(key)
        local found = names[key]
        self:squares(spot.x, spot.z, radius, function(cell) found = found or cell[key] end)
        return found
    end
    local function rename(thing)
        if not thing.slots then return end
        while taken(thing.key) do thing.key = Keys.next() end
        names[thing.key] = true
    end
    rename(bag)
    Bags.each(bag, rename)
end

-- Save the person and the square as one. Only after that the new state counts, so a bag can neither get lost between
-- the two nor end up in both. Without a bag the entry disappears. A bag never replaces another one of the same name.
function Ground:book(player, draft, key, spot, bag)
    local cell, name = self:cell(Cells.index(spot.x, spot.z))
    if not cell or bag and cell[key] and cell[key].spot ~= spot then return "error" end
    if bag and not cell[key] and Cells.full(cell) then return "crowded" end
    local line = bag and Cells.line(spot, bag)
    if line and not Cells.readable(line) then
        Corrections.tell(player, "player " .. player.id, "the place of a bag", spot.yaw)
        return "error"
    end
    local data = Cells.encode(cell, key, line)
    if not data then return "crowded" end
    draft.ground = nil
    local booked = book({[player] = draft}, function()
        return not self.sessions or self.sessions:saveWith(player, name, data)
    end)
    if not booked then return "error" end
    local old = cell[key]
    cell[key] = bag and {spot = spot, bag = bag, line = line, revision = old and old.revision + 1 or 1} or nil
    if not bag or not old then self.versions[name] = self:version(name) + 1 end
end

return Ground

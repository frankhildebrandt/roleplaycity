local Cells = require("games.linden.ground.cells")
local Reach = require("games.linden.ground.reach")
local Record = require("games.linden.economy.record")
-- Bags that lie in the world with everything in them. They stay until somebody picks them up. Each square of the
-- island is read from disk once somebody comes near it. A damaged one stays closed and is tried again after "patience"
-- seconds.
local Ground = {patience = 60}
Ground.__index = Ground

function Ground.new(sessions)
    return setmetatable({sessions = sessions, cells = {}, unreadable = {}}, Ground)
end

local function load(self, name)
    local data, err
    if self.sessions then data, err = self.sessions.store:read(name) end
    local entries = not err and (data and Cells.decode(data) or not data and {})
    if entries then return entries end
    if not self.unreadable[name] then io.stderr:write("Could not load the bags of a square\n") end
    self.unreadable[name] = clock.now() + Ground.patience
end

function Ground:cell(i, j)
    local name = Cells.name(i, j)
    if not self.cells[name] and clock.now() >= (self.unreadable[name] or 0) then self.cells[name] = load(self, name) end
    return self.cells[name], name
end

-- Visit the bags around a point, with a little more than the radius at the corners.
function Ground:around(x, z, radius, visit)
    local left, back = Cells.index(x - radius, z - radius)
    local right, front = Cells.index(x + radius, z + radius)
    for i = left, right do
        for j = back, front do
            for key, entry in pairs(self:cell(i, j) or {}) do visit(key, entry) end
        end
    end
end

function Ground:spots(x, z)
    local spots = {}
    self:around(x, z, 3, function(key, entry) spots[key] = entry.spot end)
    return spots
end

-- The bag with this name, if the player can get hold of it.
function Ground:reach(world, player, key)
    local found
    self:around(player.x, player.z, Reach.distance, function(other, entry) if other == key then found = entry end end)
    return found and Reach.to(world, player, found.spot) and found
end

-- Save the person and the square as one. Only after that the new state counts, so a bag can neither get lost between
-- the two nor end up in both. Without a bag the entry disappears.
function Ground:book(player, draft, key, spot, bag)
    local cell, name = self:cell(Cells.index(spot.x, spot.z))
    if not cell then return "error" end
    local line = bag and Cells.line(spot, bag)
    local data = Cells.encode(cell, key, line)
    if not data then return "crowded" end
    local before = player.economy
    draft.ground, draft.revision, player.economy = nil, Record.next(draft), draft
    if self.sessions and not self.sessions:saveWith(player, name, data) then
        player.economy = before
        return "error"
    end
    local revision = cell[key] and cell[key].revision + 1 or 1
    cell[key] = bag and {spot = spot, bag = bag, line = line, revision = revision} or nil
end

return Ground

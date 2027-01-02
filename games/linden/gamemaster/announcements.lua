-- Announcements that are valid right now. Everybody in the area hears each of them once, no matter whether they were
-- there from the start, logged in later or only came by. Afterwards it disappears from every phone.
local Atlas = require("games.linden.island.atlas")
local Announcements = {most = 5}
Announcements.__index = Announcements
local islands = {lindenholm = Atlas.island({z = 0}), klint = Atlas.island({z = 20000})}

function Announcements.new(sim, send)
    return setmetatable({sim = sim, send = send, list = {}, serial = 0}, Announcements)
end

local function within(entry, player)
    local order = entry.order
    if order.place == "all" then return true end
    if order.place == "near" then
        return (player.x - entry.x)^2 + (player.z - entry.z)^2 <= order.radius^2
    end
    return Atlas.island(player) == islands[order.place]
end

-- A figure counts by its object, so a new connection hears everything again that is still valid.
local function tell(self, entry)
    for _, player in pairs(self.sim.players) do
        if player.phone and not entry.told[player] and within(entry, player) then
            entry.told[player] = true
            self.send(player.id, ("announce open %d %d\t%s\t%s"):format(entry.id,
                math.floor((self.sim.tick - entry.tick) / 60), entry.order.sender, entry.order.text))
        end
    end
end

-- The middle of a radius is where the game master stands at this moment.
function Announcements:add(order, player, by)
    if #self.list >= Announcements.most then return "full" end
    self.serial = self.serial + 1
    local entry = {id = self.serial, order = order, by = by, x = player.x, z = player.z, tick = self.sim.tick,
                   stop = self.sim.tick + order.minutes * 3600, told = setmetatable({}, {__mode = "k"})}
    self.list[#self.list + 1] = entry
    tell(self, entry)
end

local function withdraw(self, index)
    local entry = table.remove(self.list, index)
    for _, player in pairs(self.sim.players) do
        if entry.told[player] then self.send(player.id, "announce drop " .. entry.id) end
    end
    return entry
end

-- Returns the order that no longer applies, or nothing if it already ended.
function Announcements:drop(id)
    for i, entry in ipairs(self.list) do
        if entry.id == id then return withdraw(self, i).order end
    end
end

-- Returns whether something ended by itself.
function Announcements:update()
    local ended = false
    for i = #self.list, 1, -1 do
        if self.sim.tick >= self.list[i].stop then
            withdraw(self, i)
            ended = true
        else
            tell(self, self.list[i])
        end
    end
    return ended
end

return Announcements

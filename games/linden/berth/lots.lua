-- The car parks of Berth: their painted bays and the machine that takes cars and brings them back. On Lindenholm, Baudi
-- shares its car park and three rows at the coast are paved for Berth. On Klint, every public car park takes part.
local Bays = require("games.linden.klint.parking.bays")
local Saltlight = require("games.linden.klint.saltlight.site").parking
local Sites = require("games.linden.klint.parking.sites")
local Lots = {}

-- Customers stand in front of the machine.
local function lot(id, name, place, machine, bays)
    local self = {
        id = id, name = name, place = place, bays = bays, machine = machine,
        x = machine.x + 0.95*math.sin(machine.yaw), z = machine.z + 0.95*math.cos(machine.yaw),
    }
    Lots[#Lots+1], Lots[id] = self, self
    return self
end

local function baudi()
    local x, z, bays = -243, -26, {}
    for _, row in ipairs({{z = 6.75, yaw = math.pi}, {z = 19.25, yaw = 0}}) do
        for side = -1, 1, 2 do
            for i = 0, 5 do
                local u = i == 0 and 5.6 or 5.625 + 2.75*i
                bays[#bays+1] = {x = x + side*u, z = z + row.z, yaw = row.yaw, width = 2.75, level = 0}
            end
        end
    end
    lot("baudi", "Baudi", "Lindenholm", {x = x - 9.6, z = z + 23.2, yaw = 0}, bays)
end

-- A row of four next to a road. The turn leaves the road on the side of -Z, `side` is the end with the machine.
local function row(id, name, x, z, turn, side)
    local yaw = math.rad(turn)
    local site = {x = x, z = z, yaw = yaw, c = math.cos(yaw), s = math.sin(yaw)}
    local r = {level = 0, turn = 0, centre = 0, z = 0, count = 4, width = 2.9, nearest = 4}
    local u, v = Sites.point(site, 7.1*side, -1.1)
    local self = lot(id, name, "Lindenholm", {x = u, z = v, yaw = yaw + math.pi}, Bays.place(site, r, {}))
    self.paint = {site = site, row = r, side = side}
end

baudi()
row("suedhafen", "Südhafen", 410.8, 3559.4, -90, -1)
row("westhafen", "Westhafen", -3475.4, -688, -90, 1)
row("nordkap", "Nordkap", -938, -6519.9, -16, 1)

-- Next to the footpath into a garage, back to back with the drive.
local function lobby(p)
    local x, z = Sites.point(p, -4.08, 12.4)
    return {x = x, z = z, yaw = p.yaw - math.pi/2, y = p.y}
end

-- At the edge towards the street of an open site.
local function edge(p)
    local x, z = Sites.point(p, 10, p.d/2 - 0.85)
    return {x = x, z = z, yaw = p.yaw + math.pi, y = p.y}
end

local names = {"civic", "pilot", "beacon", "eastcut", "ashbank", "blackwaterpark", "terminal", "belmont", "townhall"}
for i, p in ipairs(Sites) do
    lot(names[i], p.address or "Belmont Drive", "Klint", p.floors and lobby(p) or edge(p), Bays.of(p))
end

-- The guests of Saltlight pass the machine on the footpath to the club.
local u, v = Sites.point(Saltlight, 10.6, 4.4)
lot("saltlight", "Saltlight", "Klint", {x = u, z = v, yaw = Saltlight.yaw - math.pi/2, y = Saltlight.y}, Bays.of(Saltlight))

-- Whether the ground belongs to one of the rows that are paved for Berth, up to the road.
function Lots.paved(x, z)
    for _, self in ipairs(Lots) do
        if self.paint and math.abs(x - self.x) < 20 and math.abs(z - self.z) < 20 then
            local u, v = Sites.localPoint(self.paint.site, x, z)
            u = u*self.paint.side
            return u > -6.6 and u < 8.4 and v > -5.2 and v < 3.1
        end
    end
    return false
end

return Lots

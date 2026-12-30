local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local Stamps = {}
Stamps.__index = Stamps

-- The list for renderer:tread, seven numbers per stamp: two places, radius, strength and life in seconds.
function Stamps.new()
    return setmetatable({}, Stamps)
end

-- Press plants down between two places. Without a life the stamp lasts for one frame.
function Stamps:press(ax, az, bx, bz, radius, strength, life)
    local n = #self
    self[n + 1], self[n + 2], self[n + 3], self[n + 4] = ax, az, bx, bz
    self[n + 5], self[n + 6], self[n + 7] = radius, strength, life or 0
end

-- Roads and squares have nothing that could stay down.
local function overgrown(x, z)
    local _, biome = Terrain.sample(x, z)
    return biome ~= "town" and Lanes.nearest(x, z) > 0
end

-- Leave a stamp behind that fades within some seconds.
function Stamps:trace(ax, az, bx, bz, radius, strength, life)
    if overgrown((ax + bx) / 2, (az + bz) / 2) then self:press(ax, az, bx, bz, radius, strength, life) end
end

-- The same as press(), for something with weight. Once it has moved on by its own radius or has risen, the plants where
-- it was take some seconds to stand up again.
function Stamps:rest(track, slot, ax, az, bx, bz, radius, strength, life, grounded)
    local x, z, last = (ax + bx) / 2, (az + bz) / 2, track[slot]
    self:press(ax, az, bx, bz, radius, strength)
    if last and grounded and (x - last.x)^2 + (z - last.z)^2 < radius^2 then return end
    if last then self:trace(last.ax, last.az, last.bx, last.bz, radius, last.strength, life) end
    track[slot] = grounded and {x = x, z = z, ax = ax, az = az, bx = bx, bz = bz, strength = strength} or nil
end

return Stamps

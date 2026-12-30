local Frame = require("games.linden.scenery.coast.frame")
local boat = require("games.linden.scenery.coast.boat")
local waves = require("games.linden.diving.waves")
-- The boats at the piers ride on the waves. This is only for the eye, their solid boxes stay where they are.
-- The list itself holds the places of all boats, filled by scenery/coast/init.lua.
local Moorings = {}
Moorings.__index = Moorings
local here = {x = 0, y = 0, z = 0, yaw = 0}
local near, middle = 50, 105
local length, beam = 7.6, 2.8
-- Each rope runs from a cleat on the boat to a bollard on the pier.
local ropes = {{-1.91, 1.16, 1.6, -3.08, 2.09, 3}, {-1.93, 1.08, -3.4, -3.08, 2.09, -4.5}}

function Moorings.new()
    return setmetatable({hulls = {}, ropes = {}, afloat = {}}, Moorings)
end

-- Where a point of the boat is at the moment, as Renderer:draw turns it.
function Moorings.point(ride, x, y, z)
    local c, s = math.cos(ride.roll), math.sin(ride.roll)
    x, y = x * c - y * s, x * s + y * c
    c, s = math.cos(ride.pitch), math.sin(ride.pitch)
    y, z = y * c - z * s, y * s + z * c
    c, s = math.cos(ride.yaw), math.sin(ride.yaw)
    return ride.x + x * c + z * s, ride.y + y, ride.z + z * c - x * s
end

-- The hull lies on the water at its bow, its stern and both sides, so it follows long waves and bridges short ones.
function Moorings.ride(site, climate)
    local c, s = math.cos(site.yaw), math.sin(site.yaw)
    local function water(x, z) return waves(site.x + x * c + z * s, site.z + z * c - x * s, climate) end
    local bow, stern = water(0, length / 2), water(0, -length / 2)
    local left, right = water(-beam / 2, 0), water(beam / 2, 0)
    return {x = site.x, y = site.y + (bow + stern + left + right) / 4, z = site.z, yaw = site.yaw,
            pitch = math.atan((stern - bow) / length), roll = math.atan((right - left) / beam)}
end

local function build(paint)
    local g = Geometry.new()
    paint(g)
    g:upload()
    return g
end

local function hull(self, site, detail)
    local list = self.hulls[site] or {}
    self.hulls[site] = list
    list[detail] = list[detail] or build(function(g) boat(Frame.new(g, here, here, detail), site) end)
    return list[detail]
end

-- A rope starts at its bollard and points along Z. It ends a hand behind the cleat, so it still reaches a boat that
-- has moved away.
local function rope(self, i)
    local x, y, z, u, v, w = unpack(ropes[i])
    local reach = math.sqrt((u - x)^2 + (v - y)^2 + (w - z)^2) + 0.12
    self.ropes[i] = self.ropes[i] or build(function(g)
        Frame.new(g, here, here, 0):tube(0, 0, 0, 0, 0, reach, 0.036, 0.036, 4, 0xe7d5a9)
    end)
    return self.ropes[i]
end

local function moor(self, site, ride, i)
    local x, y, z, u, v, w = unpack(ropes[i])
    local c, s = math.cos(site.yaw), math.sin(site.yaw)
    u, v, w = site.x + u * c + w * s, site.y + v, site.z + w * c - u * s
    x, y, z = Moorings.point(ride, x, y, z)
    local dx, dy, dz = x - u, y - v, z - w
    return {mesh = rope(self, i), x = u, y = v, z = w, yaw = math.atan2(dx, dz),
            pitch = -math.atan2(dy, math.sqrt(dx * dx + dz * dz)), roll = 0}
end

-- Settle the boats within the reach of the detailed scenery once per picture. All passes then draw the same ones.
function Moorings:update(climate, eye, reach, lod)
    self.afloat = {}
    for _, site in ipairs(Moorings) do
        local distance = math.max(math.abs(site.x - eye.x), math.abs(site.z - eye.z))
        if distance < reach then
            local ride = Moorings.ride(site, climate)
            local detail = distance < near * lod and 0 or distance < middle * lod and 1 or 2
            ride.mesh = hull(self, site, detail)
            table.insert(self.afloat, ride)
            for i = 1, detail < 2 and #ropes or 0 do table.insert(self.afloat, moor(self, site, ride, i)) end
        end
    end
end

function Moorings:draw(renderer)
    for _, item in ipairs(self.afloat) do
        renderer:draw(item.mesh, item.x, item.y, item.z, item.yaw, item.pitch, item.roll)
    end
end

return Moorings

local Frame = require("games.linden.scenery.coast.frame")
local waves = require("games.linden.diving.waves")
-- Boats and ferries at their piers ride on the waves. This is only for the eye, their solid boxes stay where they are.
-- The list itself holds the places of all of them. Each one knows how to draw its hull, how far the hull reaches along
-- X and Z, and the links that hold it: ropes or a gangway, drawn from their end on land.
local Moorings = {}
Moorings.__index = Moorings
local here = {x = 0, y = 0, z = 0, yaw = 0}
local near, middle = 50, 105

function Moorings.new()
    return setmetatable({meshes = {}, afloat = {}}, Moorings)
end

-- Where a point of the hull is at the moment, as Renderer:draw turns it.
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
    local c, s, w, d = math.cos(site.yaw), math.sin(site.yaw), site.reachX, site.reachZ
    local function water(x, z) return waves(site.x + x * c + z * s, site.z + z * c - x * s, climate) end
    local front, back = water(0, d / 2), water(0, -d / 2)
    local left, right = water(-w / 2, 0), water(w / 2, 0)
    return {x = site.x, y = site.y + (front + back + left + right) / 4, z = site.z, yaw = site.yaw,
            pitch = math.atan((back - front) / d), roll = math.atan((right - left) / w)}
end

-- Every owner keeps one mesh per detail level.
local function mesh(self, owner, draw, site, detail)
    local list = self.meshes[owner] or {}
    self.meshes[owner] = list
    if not list[detail] then
        list[detail] = Geometry.new()
        draw(Frame.new(list[detail], here, here, detail), site)
        list[detail]:upload()
    end
    return list[detail]
end

-- Settle the boats within the reach of the detailed scenery once per picture. All passes then draw the same ones.
function Moorings:update(climate, eye, reach, lod)
    self.afloat = {}
    for _, site in ipairs(Moorings) do
        local distance = math.max(math.abs(site.x - eye.x), math.abs(site.z - eye.z))
        if distance < reach then
            local ride = Moorings.ride(site, climate)
            local detail = distance < near * lod and 0 or distance < middle * lod and 1 or 2
            ride.mesh = mesh(self, site, site.hull, site, detail)
            table.insert(self.afloat, ride)
            for _, link in ipairs(site.links) do
                if detail < 2 or not link.near then
                    local x, y, z, yaw, pitch = link.place(site, ride)
                    table.insert(self.afloat, {mesh = mesh(self, link, link.draw, site, detail),
                                               x = x, y = y, z = z, yaw = yaw, pitch = pitch, roll = 0})
                end
            end
        end
    end
end

function Moorings:draw(renderer)
    for _, item in ipairs(self.afloat) do
        renderer:draw(item.mesh, item.x, item.y, item.z, item.yaw, item.pitch, item.roll)
    end
end

return Moorings

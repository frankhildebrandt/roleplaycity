-- The up-and-over doors of the garages for rent. The upper edge runs back along the tracks while the lower one rises in
-- the opening. Both ends of the way are the same as those of the fixed doors next to them.
local Boxes = require("games.linden.tenancy.boxes")
local Frame = require("games.linden.scenery.city.frame")
local Gardens = require("games.linden.island.gardens")
local Panel = require("games.linden.scenery.gardens.shutters")
local Shutters = require("games.linden.tenancy.shutters")
local Doors = {travel = 1.7}
Doors.__index = Doors
local origin = {x = 0, y = 0, z = 0, yaw = 0}
local near, middle = 24, 70
local lift = 0.08

-- The height and the colour of each door come from the building around it.
local sites = {}
for _, site in ipairs(Gardens.sites) do
    for _, door in ipairs(site.doors or {}) do sites[door.id] = {x = site.x, y = site.y, z = site.z, seed = site.seed + door.bay} end
end

function Doors.new()
    return setmetatable({meshes = {}, phases = {}, shown = {}}, Doors)
end

local function mesh(self, unit, detail)
    local key = unit.door*4 + detail
    if not self.meshes[key] then
        local g = Geometry.new()
        Panel.panel(Frame.new(g, origin, origin, detail), sites[unit.door].seed)
        g:upload()
        self.meshes[key] = g
    end
    return self.meshes[key]
end

-- Move a door towards its place. The first sight of it skips the way there.
local function advance(self, world, unit, dt)
    local goal = Shutters.raised(world, unit) and 1 or 0
    local phase = self.phases[unit.door] or goal
    phase = phase < goal and math.min(goal, phase + dt/Doors.travel) or math.max(goal, phase - dt/Doors.travel)
    self.phases[unit.door] = phase
    return phase*phase*(3 - 2*phase)
end

-- Settle the doors once per picture. All passes then draw the same ones. A door shows as long as the tile with the garage
-- around it.
function Doors:update(world, eye, time, lod, tiles)
    local dt = self.time and math.max(0, time - self.time) or 0
    self.time, self.shown = time, {}
    Boxes.each(function(unit)
        local lifted, site = advance(self, world, unit, dt), sites[unit.door]
        if not tiles:showsDetail(site.x, site.z, 2) then return end
        local distance = math.max(math.abs(unit.x - eye.x), math.abs(unit.z - eye.z))
        local angle = lifted*math.pi/2
        local x, z = Boxes.point(unit, 0, -Panel.gap - Panel.length*math.sin(angle))
        self.shown[#self.shown + 1] = {
            mesh = mesh(self, unit, distance < near*lod and 0 or distance < middle*lod and 1 or 2),
            x = x, y = site.y + Panel.edge + lift*lifted, z = z, yaw = unit.yaw, pitch = -angle,
        }
    end)
end

function Doors:draw(renderer)
    for _, item in ipairs(self.shown) do renderer:draw(item.mesh, item.x, item.y, item.z, item.yaw, item.pitch, 0) end
end

return Doors

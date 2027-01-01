-- The grip on a stretcher. It answers the same questions as the grip on a piece of furniture, see props/hold.lua.
local Levels = require("games.linden.levels")
local Mesh = require("games.linden.aid.litter.mesh")
local Overlap = require("games.linden.props.hold").overlap
local Track = require("games.linden.aid.litter.track")
local abs, sin, cos, pi, max, ceil = math.abs, math.sin, math.cos, math.pi, math.max, math.ceil
local Hold = {}
Hold.__index = Hold
local body = {w = Mesh.width, d = Mesh.length}
local radius = Mesh.width/2 + 0.02
-- Wheels climb a kerb but no stairs. Metres between the ground below the pusher, the middle and both ends.
local step = 0.38

function Hold.new(crew, litter, player)
    return setmetatable({crew = crew, litter = litter, player = player, world = crew.world}, Hold)
end

-- Whether the stretcher fits at a place.
function Hold.fits(world, litter, player, x, z, yaw, floor)
    local layer = Levels.view(world, floor)
    local a, b = sin(yaw), cos(yaw)
    local h = layer:height(x, z)
    for end_ = -1, 1, 2 do
        local u, v = x + a*0.85*end_, z + b*0.85*end_
        if abs(layer:height(u, v) - h) > step or world.terrain and world.terrain.blocked(u, v) then return false end
    end
    local rx, rz = (abs(b)*body.w + abs(a)*body.d)/2, (abs(a)*body.w + abs(b)*body.d)/2
    if max(abs(x) + rx, abs(z) + rz) > world.grid.edge then return false end
    for i = -1, 1 do
        local u, v = x + a*0.68*i, z + b*0.68*i
        if not layer.level and world.vehicles:blocked(u, v, radius) then return false end
        if world.occupants:occupied(player, u, v, h, radius) then return false end
    end
    return not layer:solids(x - rx, z - rz, x + rx, z + rz, function(box)
        if box.litter == litter then return end
        local bottom = box.y or h
        if box.volume and (bottom + box.h < h + 0.12 or bottom > h + 1.3) then return end
        return Overlap(body, x, z, yaw, box)
    end)
end

function Hold:clear(x, z, yaw)
    if self.litter.stage ~= "push" then return false end
    local floor = self.player.state.floor or 0
    local u, v = x - sin(yaw) * Track.lead, z - cos(yaw) * Track.lead
    local layer = Levels.view(self.world, floor)
    if abs(layer:height(u, v) - layer:height(x, z)) > step then return false end
    return Hold.fits(self.world, self.litter, self.player, u, v, yaw, floor)
end

-- Turn only along a continuous free arc.
function Hold:arc(yaw)
    local p = self.player
    local delta = (yaw - p.yaw + pi) % (2*pi) - pi
    local steps = max(1, ceil(abs(delta) / 0.12))
    for i = 1, steps do
        if not self:clear(p.x, p.z, p.yaw + delta*i/steps) then return false end
    end
    return true
end

function Hold:release() self.crew:release(self.litter) end

return Hold

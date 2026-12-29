local Terrain = require("games.linden.island.terrain")
local Species = require("games.linden.scenery.nature.species")
local buildings = require("games.linden.island.buildings")
local Plan = {}
Plan.__index = Plan
local Site = {}
Site.__index = Site

function Plan.new()
    return setmetatable({}, Plan)
end

-- Local +Z points towards the street. All property lines follow one of the two block axes.
function Plan:add(kind, x, z, degrees)
    local yaw = math.rad(degrees or 0)
    local site = setmetatable({
        kind = kind, x = x, y = Terrain.height(x, z), z = z,
        yaw = yaw, c = math.floor(math.cos(yaw)+0.5), s = math.floor(math.sin(yaw)+0.5),
        seed = math.floor(x*113 + z*71) % 937, solids = {},
    }, Site)
    self[#self+1] = site
    return site
end

function Site:point(x, z)
    return self.x + x*self.c + z*self.s, self.z + z*self.c - x*self.s
end

function Site:bounds(x, z, w, d)
    x, z = self:point(x, z)
    if self.c == 0 then w, d = d, w end
    return {x = x, z = z, w = w, d = d}
end

function Site:solid(x, z, w, d, h, bottom)
    local box = self:bounds(x, z, w, d)
    box.garden, box.h = self, h
    box.volume = bottom ~= nil
    box.y = bottom and self.y + bottom or Terrain.height(box.x, box.z)
    self.solids[#self.solids+1] = box
    return box
end

-- Tree wells are flush with the ground. Only the trunk blocks a walker.
function Plan:tree(name, x, z, h)
    local form = Species[name]
    local site = self:add("tree", x, z)
    site.h, site.variant = h, form.first + site.seed % form.count
    site.yaw = site.seed * 1.413
    site:solid(0, 0, h*form.width, h*form.width, h)
    site.plot = site:bounds(0, 0, 1.46, 1.46)
end

local depths = {hedge = 0.9, roses = 0.94, bed = 0.86, fence = 0.16, rail = 0.16, wall = 0.38}
local heights = {hedge = 1.08, roses = 0.85, bed = 0.51, fence = 0.94, rail = 0.9, wall = 0.82}

function Plan:border(kind, x, z, width, degrees, paint)
    local site = self:add(kind, x, z, degrees)
    site.width, site.h, site.paint = width, heights[kind], paint or site.seed
    site.plot = site:solid(0, 0, width, assert(depths[kind]), site.h)
end

-- The two leaves stay folded against the inside of the piers, leaving a clear centre.
function Plan:gate(x, z, degrees, stone, wing)
    local site = self:add("gate", x, z, degrees)
    wing = wing or 1.2
    site.stone, site.wing = stone, wing
    local pier = stone and 0.34 or 0.25
    for side = -1, 1, 2 do
        site:solid(side*(wing+0.21), 0, pier, pier, 1.19)
        site:solid(side*(wing+0.06), -0.15-wing/2, 0.12, wing-0.04, 0.99)
    end
    site.plot = site:bounds(0, 0.02-wing/2, 2*wing+0.8, wing+0.34)
    return site
end

-- Set the gate on the actual entrance axis. The signed return length selects the side boundary.
function Plan:front(x, z, setback, left, right, turn)
    for _, b in ipairs(buildings) do
        if b.x == x and b.z == z then
            local angle = (b.yaw or 0) + (b.facing < 0 and 180 or 0)
            local dx, dz = b.yaw == 90 and b.facing or 0, b.yaw ~= 90 and b.facing or 0
            local gate = self:gate(x+dx*setback, z+dz*setback, angle, left == "wall" or right == "wall")
            local width = b.yaw == 90 and b.d or b.w
            for side = -1, 1, 2 do
                local kind = side == -1 and left or right
                local returns = turn and turn*side > 0
                local half = width/2 + (returns and depths[kind]+0.36 or -0.15)
                local u, v = gate:point(side*(half+1.6)/2, 0)
                self:border(kind, u, v, half-1.6, angle, gate.seed)
                if returns then
                    local inset = depths[kind]/2
                    u, v = gate:point(side*(half-inset), -inset-math.abs(turn)/2)
                    self:border(kind, u, v, math.abs(turn), angle+90, gate.seed)
                end
            end
            return
        end
    end
    error(("No house at %g, %g"):format(x, z))
end

return Plan

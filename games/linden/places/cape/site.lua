local Kit = require("games.linden.scenery.buildings.kit")
local Props = require("games.linden.scenery.corners.props")
local Terrain = require("games.linden.island.terrain")
local Site = {}
Site.__index = Site

function Site.new(plan, build)
    local site = setmetatable({
        x = plan.x, z = plan.z, y = Terrain.height(plan.x, plan.z), facing = plan.facing,
        target = plan.target, solids = {}, walls = {}, seats = {}, benches = {}, signs = {}, lamps = {},
    }, Site)
    site.model = build(site)
    return site
end

-- A coloured box is both a wall and its collider. Sculpted parts supply their own mesh.
function Site:box(x, y, z, w, h, d, color, angle)
    local box = {
        x = self.x + self.facing*x, z = self.z + self.facing*z, y = self.y + y - h/2,
        w = w, h = h, d = d, volume = true,
    }
    if angle then box.cos, box.sin = math.cos(angle), math.sin(angle) end
    self.solids[#self.solids+1] = box
    if color then
        self.walls[#self.walls+1] = {box = box, color = color, angle = angle or 0}
    end
end

function Site:seat(x, z, facing)
    self.seats[#self.seats+1] = {
        x = self.x + self.facing*x, z = self.z + self.facing*z, yaw = self.facing == facing and math.pi or 0,
    }
end

function Site:bench(x, z, facing, wood, base)
    self:box(x, 0.245, z, 2.44, 0.49, 0.64)
    for side = -1, 1, 2 do self:seat(x + side*0.56, z + facing*0.04, facing) end
    self.benches[#self.benches+1] = {
        x = self.x + self.facing*x, z = self.z + self.facing*z, facing = self.facing*facing,
        w = 2.44, h = 0.49, d = 0.64, wood = wood, base = base,
    }
end

function Site:sign(text, x, y, z, height, ink, font)
    self.signs[#self.signs+1] = {
        text = text, x = self.x + self.facing*x, y = self.y+y, z = self.z + self.facing*z,
        height = height, ink = ink, font = font or "bold",
    }
end

function Site:light(x, y, z, radius, color, power, open)
    self.lamps[#self.lamps+1] = {
        x = self.x + self.facing*x, y = self.y+y, z = self.z + self.facing*z,
        radius = radius, color = color, power = power, open = open,
    }
end

-- The horizon uses world coordinates. Near meshes are relative to the owning tile.
function Site:draw(g, detail, x, z)
    if detail < 3 then
        for _, wall in ipairs(self.walls) do
            local b = wall.box
            g:box(b.x-x, b.y+b.h/2, b.z-z, b.w, b.h, b.d, wall.color, wall.angle)
        end
    end
    if detail < 2 then
        for _, bench in ipairs(self.benches) do
            local frame = {x = bench.x-x, y = self.y, z = bench.z-z, facing = bench.facing}
            Props.bench(Kit.new(g, frame, detail), bench, bench)
        end
    end
    local frame = {x = self.x-x, y = self.y, z = self.z-z, facing = self.facing}
    self.model(Kit.new(g, frame, detail))
end

return Site

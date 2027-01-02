local Civic = require("games.linden.scenery.buildings.civic")
local buildings = require("games.linden.island.buildings")
local Clocks = {}
Clocks.__index = Clocks

-- Pivot above the model origin, offset from the wall and usable dial radius, in metres.
local dials = {
    polizei_wanduhr = {y = .385, z = .15, r = .344},
    krankenhaus_uhr = {y = 0, z = .112, r = .273},
    autohaus_hafenuhr = {y = .671, z = .28, r = .563},
    wanduhr = {y = .399, z = .093, r = .354},
}

dials.kcpd_clock = dials.polizei_wanduhr

function Clocks.new()
    local towers = {}
    for _, b in ipairs(buildings) do
        if b.kind == "clock" then
            local y, z, r = Civic.dial(b)
            for side = -1, 1, 2 do
                towers[#towers+1] = {x = b.x, y = b.y + y, z = b.z, scale = 1, c = side, s = 0,
                    yaw = side == 1 and 0 or math.pi, dial = {y = 0, z = z + .4, r = r}}
            end
        end
    end
    for _, tower in ipairs(require("games.linden.klint.townhall.tower").dials()) do towers[#towers+1] = tower end
    return setmetatable({towers = towers, meshes = {}}, Clocks)
end

-- Reduce the server timestamp before converting to radians to retain sub-minute precision.
function Clocks.angles(stamp)
    return -(stamp % 43200) * math.pi / 21600, -(stamp % 3600) * math.pi / 1800
end

local function hand(r, length, width, depth)
    local g = Geometry.new()
    g:box(0, length*r/2, depth*r, width*r, length*r, .016*r, 0x102e45)
    g:upload()
    return g
end

local function face(self, renderer, eye, item, dial, hour, minute)
    local x, z = item.x + item.s*dial.z, item.z + item.c*dial.z
    local dx, dz = eye.x - x, eye.z - z
    if dx*item.s + dz*item.c <= 0 then return end
    local r, y = dial.r * item.scale, item.y + dial.y * item.scale
    if dx*dx + dz*dz + (eye.y-y)^2 > math.min(item.range or 100, 64*r)^2 then return end
    local mesh = self.meshes[r]
    if not mesh then
        mesh = {hand(r, .51, .09, 0), hand(r, .73, .062, .021)}
        self.meshes[r] = mesh
    end
    renderer:draw(mesh[1], x, y, z, item.yaw, 0, hour)
    renderer:draw(mesh[2], x, y, z, item.yaw, 0, minute)
end

-- Refresh the small list of clocks only when the streamed object bucket changes.
function Clocks:draw(renderer, camera, objects, climate)
    local hour, minute = Clocks.angles(climate.stamp)
    for _, tower in ipairs(self.towers) do
        face(self, renderer, camera.eye, tower, tower.dial, hour, minute)
    end
    if not objects then return end
    if self.region ~= objects.nearby then
        self.region, self.placed = objects.nearby, {}
        for _, item in ipairs(self.region) do
            if dials[item.shape.id] then self.placed[#self.placed+1] = item end
        end
    end
    for i = 1, #self.placed + (objects.preview and 1 or 0) do
        local item = self.placed[i] or objects.preview
        local dial = dials[item.shape.id]
        if dial and item ~= objects.hidden and not item.shape.broken then
            face(self, renderer, camera.eye, item, dial, hour, minute)
        end
    end
end

return Clocks

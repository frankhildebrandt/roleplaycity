-- Chooses the one mirror on a wall whose image is worth drawing this frame.
local Panels = require("engine.client.mirror_panels")
local View = require("engine.client.mirror_view")
local Mirrors = {}
Mirrors.__index = Mirrors
local max, min, abs, sqrt = math.max, math.min, math.abs, math.sqrt
local reach, fading, storey, smallest = 12, 2, 2.4, 0.0004

function Mirrors.new(glasses)
    return setmetatable({glasses = glasses, panels = {}, seen = {}, share = 0}, Mirrors)
end

-- One free line of sight is enough. A door frame or a person may hide the rest.
local function open(world, view, eye)
    local panel, corners, u, v = view.panel, view.corners, 0, 0
    for _, corner in ipairs(corners) do u, v = u + corner[1] / #corners, v + corner[2] / #corners end
    local plane = panel.plane + 0.03
    local function free(across, height)
        return world:trace(eye, {x = panel.nx * plane + panel.ux * across, y = height,
                                 z = panel.nz * plane + panel.uz * across}) >= 1
    end
    if free(u, v) then return true end
    for _, corner in ipairs(corners) do
        if free(u + 0.8 * (corner[1] - u), v + 0.8 * (corner[2] - v)) then return true end
    end
    return false
end

-- A mirror counts by its share of the picture.
local function inspect(panel, lens)
    local eye = lens.eye
    local depth = eye.x * panel.nx + eye.z * panel.nz - panel.plane
    if depth < 0.05 or depth > reach or abs((panel.bottom + panel.top) / 2 - eye.y) > storey then return end
    local across = eye.x * panel.ux + eye.z * panel.uz
    local u = across - max(panel.left, min(panel.right, across))
    local v = eye.y - max(panel.bottom, min(panel.top, eye.y))
    local distance = sqrt(depth^2 + u^2 + v^2)
    local view = distance < reach and View.opening(panel, lens)
    if not view then return end
    view.score = (view.right - view.left) * (view.top - view.bottom) / 4
    view.panel, view.depth, view.distance = panel, depth, distance
    return view.score > smallest and view or nil
end

-- Stay with the current mirror unless another one is clearly larger.
function Mirrors:choose(world, lens)
    local best, seen = nil, {}
    for _, panel in ipairs(self.panels) do
        local view = inspect(panel, lens)
        if view and open(world, view, lens.eye) then
            seen[panel.key] = view
            if panel.key == self.current then view.score = 1.4 * view.score end
            if not best or view.score > best.score then best = view end
        end
    end
    return best, seen
end

-- A mirror that comes into view shows its image at once. Between two visible ones the image fades.
function Mirrors:fade(best, seen, dt)
    local shown = seen[self.current]
    if not shown then
        self.current = best and best.panel.key
        self.share = best and not self.seen[self.current] and 1 or 0
        shown = best
    end
    local step = dt * 5
    self.share = max(0, min(1, self.share + (shown == best and step or -step)))
    if shown ~= best and self.share == 0 then self.current, shown = best.panel.key, best end
    self.seen = seen
    return shown
end

-- The glass and its part of the picture, or nothing when no mirror is near.
function Mirrors:update(world, items, camera, fov, aspect, now)
    if items ~= self.items then
        self.items, self.panels = items, Panels.collect(items, self.glasses)
        for _,panel in ipairs(world.objects and world.objects.worldMirrors or {}) do
            self.panels[#self.panels+1] = panel
        end
    end
    local dt = self.last and max(0, min(0.1, now - self.last)) or 0
    self.last = now
    if #self.panels == 0 then return end
    local best, seen = self:choose(world, View.lens(camera, fov, aspect))
    local view = self:fade(best, seen, dt)
    if not view then return end
    view.share = self.share * min(1, (reach - view.distance) / fading)
    view.nx, view.nz = view.panel.nx, view.panel.nz
    return view.share > 0 and view or nil
end

return Mirrors

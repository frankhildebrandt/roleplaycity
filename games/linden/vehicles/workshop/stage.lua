local render = require("games.linden.vehicles.render")
local Parts = require("games.linden.vehicles.articulation")
local Underglow = require("games.linden.vehicles.custom.underglow")
local Tuning = require("games.linden.vehicles.tuning")
local Stage = {}
Stage.__index = Stage
local camera = {eye = {x = 0, y = 1, z = 6}, yaw = 0, overview = true}
local floor = {height = function() return 0 end}

-- Use a separate instance so experimenting never changes physics, cash or the shared car.
function Stage.new(source)
    local car = {
        spec = source.spec, kind = source.kind, id = source.id, plate = source.plate, model = source.model,
        display = source.display, studio = true,
        x = 0, y = 0, z = 0, yaw = -0.91, steer = 0, speed = 0, wheel = 0, crank = 0, roof = source.roof,
    }
    Tuning.apply(car, source.code)
    return setmetatable({studio = true, world = floor, list = {car}, car = car, pitch = 0.19, zoom = 1}, Stage)
end

local function platform(g, radius)
    g:tube(0,-0.10,0, 0,-0.006,0, radius,radius,80,0x697f80)
    g:tube(0,-0.11,0, 0,-0.085,0, radius,radius,80,0x18b7e9d8)
end

function Stage:orbit(dx, dy, wheel)
    self.car.yaw = (self.car.yaw + dx) % (2*math.pi)
    self.pitch = math.max(0.035, math.min(0.86, self.pitch + dy))
    self.zoom = math.max(0.72, math.min(2.6, self.zoom * 1.12^wheel))
end

function Stage:render(renderer, layout)
    local w, h = layout.stage, layout.h
    local car = self.car
    local spec = car.spec
    local size, target = spec.extent, spec.height*0.49
    local half = math.max(size*h/w*1.14, spec.height*0.85)
    local distance = (half/math.tan(math.rad(13)) + size*0.5)/self.zoom
    local cx, cy = w/2, h*0.48
    self.base = self.base or Parts.mesh(platform, size*1.07)
    window.begin()
    overlay.clear(0x10232b)
    overlay.glow(cx, h*0.41, w*0.84, h*0.83, 0x84a8a2)
    renderer:atmosphere(0.52,0.68,-0.49, 0,0,0,0,0)
    if Underglow.lit(car) then Underglow.light(renderer, car, clock.now(), 9) end
    renderer:illuminate(0,1,0)
    renderer:beginShadow(0,0, -0.35,0.82,0.61, size*1.35,target,size*2.7)
    render(self, renderer, camera, true)
    renderer:endShadow()
    renderer:studio(distance, target, 26, cx, cy, true, -self.pitch)
    renderer:draw(self.base, 0,0,0, 0,0,0)
    render(self, renderer, camera, false)
    renderer:finish()
end

return Stage

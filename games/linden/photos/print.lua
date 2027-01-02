local Focus = require("games.linden.photos.focus")
local Optics = require("games.linden.photos.optics")
local Program = require("games.linden.photos.program")
local View = require("engine.client.mirror_view")
-- Turns the choices of the photographer into what the renderer has to do with a frame.
local Print = {}
Print.__index = Print
local grain = 0.3

-- Film receives the light in the scene itself. Without one the finished picture has to become brighter or darker.
local function film(graphics)
    return window.photoTarget ~= nil and graphics and graphics.film.hdr and graphics.film.grading
end

-- Describe the picture of this camera at this moment.
function Print.new(wanted, scene, camera, id)
    local across, along = Optics.crop(window.size())
    local values = Program.resolve(wanted, Program.light(scene.world.environment or scene.style.preview))
    local gain = 2^values.over
    local self = setmetatable({values = values, wanted = wanted, height = across, width = along,
                               focal = Optics.focal(camera.fov, across),
                               lit = film(scene.graphics)}, Print)
    self.focus, self.point = Focus.distance(wanted.focus, scene, camera, id)
    self.gain = self.lit and gain ~= 1 and gain or nil
    self.red, self.green, self.blue = Optics.balance(wanted.kelvin)
    if not self.lit then self.red, self.green, self.blue = self.red * gain, self.green * gain, self.blue * gain end
    self.developed = values.developed or not self.lit and gain ~= 1
    return self
end

local function develop(self, renderer, order)
    order.red, order.green, order.blue = self.red, self.green, self.blue
    order.vignette, order.grain = self.wanted.vignette, grain * self.values.grain
    renderer:develop(order)
end

-- Show one frame as the finished photograph will look.
function Print:frame(renderer, camera, peaking)
    local values = self.values
    camera.gain = self.gain
    camera.optics = values.real and {disc = self.height * Optics.disc(self.focal, values.stop, self.focus), focus = self.focus}
    if self.developed then
        develop(self, renderer, {width = self.width, height = self.height, peaking = peaking and values.real and 0.85 or 0})
    end
end

local function shifted(point, lens, pass)
    return {x = point.x + lens.right[1] * pass.right + lens.up[1] * pass.up,
            y = point.y + lens.right[2] * pass.right + lens.up[2] * pass.up,
            z = point.z + lens.right[3] * pass.right + lens.up[3] * pass.up}
end

-- Look through one point of the lens. The sharp plane keeps its place in the picture, everything else moves.
function Print:pass(renderer, camera, series, pass)
    self.eye, self.target = self.eye or camera.eye, self.target or camera.target
    local lens = View.lens({eye = self.eye, target = self.target, roll = camera.roll}, camera.field, 16 / 9)
    camera.eye, camera.target = shifted(self.eye, lens, pass), shifted(self.target, lens, pass)
    camera.sampleX, camera.sampleY = pass.x, pass.y
    camera.optics = self.values.real and {disc = series.disc, focus = self.focus} or nil
    develop(self, renderer, {raster = pass.raster, share = pass.share, x = pass.shiftX, y = pass.shiftY})
end

-- Remember where the sharp point lies in the window, once the frame is drawn.
function Print:mark(renderer)
    if not self.point then return end
    local x, y, depth = renderer:project(self.point.x, self.point.y, self.point.z)
    self.place = depth > 0 and {x = x, y = y} or nil
end

function Print:release(camera)
    camera.eye, camera.target, camera.optics = self.eye or camera.eye, self.target or camera.target, nil
end

return Print

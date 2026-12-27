local Avatar = require("games.linden.avatar")
local Motion = require("games.linden.character.motion")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Preview = {}
Preview.__index = Preview

function Preview.new()
    local player = {id = 1, x = 0, z = 0, yaw = 0.16, speed = 0, state = {wave = 0}}
    return setmetatable({avatar = Avatar.new(), player = player, zoom = 1}, Preview)
end

function Preview:angle(index)
    if index == 3 then
        self.clear = not self.clear
    else
        self.player.yaw = index == 1 and 0 or math.pi * 0.5
    end
    self.zoom = 1
end

-- Strip occluders only from the preview, never from a saved or replicated selection.
function Preview:selection(look, facial)
    local code = Look.encode(look)
    if not self.clear or not facial then return code end
    local copy = Look.decode(code)
    copy.hair, copy.beard, copy.glasses = 9, 1, 1
    return Look.encode(copy)
end

function Preview:draw(renderer, look, layout, time)
    local w, h, zoom = layout.stage, layout.h, self.zoom
    local facial = #layout.sections > 0
    local scale = Stature.scale(look.body, look.height)
    local eye = Motion.eyeHeight(look.body, false, look.height)
    local top = facial and layout.angles[1].y or layout.zoom.y
    local fit = math.min(1, (top - 10) / (0.9 * h))
    local target = (eye - (facial and 0.040 or 0.089) * scale) * zoom + (1 - zoom)
    local height = 2.38 * (1 - zoom) / fit + (facial and 0.395 or 0.54) * scale * zoom
    height = math.max(height, (facial and 0.31 or 0.43) * scale * h / w)
    local distance = height / (2 * math.tan(math.rad(13))) + 0.10 * zoom
    local cy = 0.46 * fit * h * (1 - zoom) + (facial and top * 0.535 or h * 0.50) * zoom
    local cx = w / 2 - math.sin(self.player.yaw) * 0.060 * scale * zoom * h / height
    self.player.state.look = self:selection(look, facial)
    self.avatar:studioShadow(renderer, self.player, time, target, height + 0.4)
    overlay.clear(0x10232b)
    overlay.glow(cx, h * 0.43, w * 0.86, h * 0.86, 0x82a59f)
    overlay.glow(w * 0.28, h * 0.23, w * 0.62, h * 0.54, 0x47488e90)
    if zoom < 0.2 then
        local ground = cy + h * target / height
        overlay.glow(cx, ground, h * 0.36, h * 0.048, 0xc407171a)
        overlay.glow(cx, ground, h * 0.18, h * 0.018, 0xde07171a)
    end
    renderer:studio(distance, target, 26, cx, cy, true)
    self.avatar:draw(renderer, self.player, time)
    renderer:finish()
end

return Preview

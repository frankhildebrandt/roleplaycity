local Avatar = require("games.linden.avatar")
local Motion = require("games.linden.character.motion")
local Look = require("games.linden.character.look")
local Preview = {}
Preview.__index = Preview

function Preview.new()
    local player = {id = 1, x = 0, z = 0, yaw = 0.16, speed = 0, state = {wave = 0}}
    return setmetatable({avatar = Avatar.new(), player = player, zoom = 1}, Preview)
end

function Preview:draw(renderer, look, layout, time)
    local w, h, zoom = layout.stage, layout.h, self.zoom
    local tall = look.body == 1
    local eye = Motion.eyeHeight(look.body, false)
    local target = eye - 0.089 - (tall and 0.69 or 0.635) * (1 - zoom)
    local fit = math.min(1, (layout.zoom.y - 10) / (0.9 * h))
    local height = (tall and 2.25 or 2.12) * (1 - zoom) / fit + 0.54 * zoom
    height = math.max(height, 0.43 * h / w)
    local distance = height / (2 * math.tan(math.rad(13))) + 0.10 * zoom
    local cx, cy = w / 2, (0.46 * fit * (1 - zoom) + 0.5 * zoom) * h
    self.player.state.look = Look.encode(look)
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

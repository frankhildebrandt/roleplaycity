local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")

local speeds = {1.55, 3.25, 5.8, 7.6}
local stride = {
    {pace = 1, frame = 76, yaw = 0.23},
    {pace = 2, frame = 86, yaw = 1.16},
    {pace = 3, frame = 84, yaw = -0.33},
    {pace = 4, frame = 90, yaw = 1.26},
}
local gowns = {
    {pace = 1, frame = 96, yaw = 1.30},
    {pace = 4, frame = 78, yaw = 0.06},
    {pace = 4, frame = 82, yaw = 1.30},
    {pace = 4, frame = 88, yaw = 3.02},
}

-- Approach the camera mark through a full cycle, including planted feet and the change of pace.
local function approach(look, phase)
    local avatar = Avatar.new()
    local player = {id = 1, yaw = phase.yaw, speed = 0, distance = 0,
                    state = {look = Look.encode(look), walk = 1, wave = 0}}
    local last = (phase.pace - 1) * 150 + phase.frame
    local travel = speeds[phase.pace] * phase.frame / 60
    for i = 1, phase.pace - 1 do travel = travel + speeds[i] * 150 / 60 end
    for frame = 0, last do
        if frame > 0 then player.speed = speeds[math.ceil(frame / 150)] end
        player.distance = player.distance + player.speed / 60
        player.x = math.sin(phase.yaw) * (travel - player.distance)
        player.z = math.cos(phase.yaw) * (travel - player.distance)
        if frame < last then avatar:animate(player, frame / 60) end
    end
    return avatar, player, last / 60
end

-- Studio.sheet creates a fresh avatar for each pose. Here the shadow completes the final step.
local function sheet(renderer, outfit, name, cuts, phases, size)
    local width, height = window.size()
    local w, h = width / #cuts, height / #phases
    for body = 1, 2 do
        local scale = Stature.scale(body, size)
        local target = (body == 1 and 0.49 or 0.465) * scale
        window.begin()
        overlay.clear(0x243b42)
        overlay.glow(width / 2, height / 2, width * 0.9, height, 0x86a8a0)
        for row, phase in ipairs(phases) do
            for column, cut in ipairs(cuts) do
                local look = outfit(body, cut)
                look.build, look.fitness, look.height = 9, 7, size
                look.dressColor, look.dressPrint, look.skin, look.shoes = 1, 1, 2, 1
                local avatar, player, time = approach(look, phase)
                avatar:studioShadow(renderer, player, time, target, 2.6)
                local left, top = (column - 1) * w, (row - 1) * h
                overlay.clip(math.floor(left + 0.5), math.floor(top + 0.5), math.ceil(w), math.ceil(h))
                renderer:studio(10.2 * scale, target, 26, left + w / 2, top + h / 2, true)
                avatar:draw(renderer, player, time)
                renderer:finish()
                overlay.unclip()
            end
        end
        assert(window.screenshot("build/dresses-" .. name .. "-" .. body .. ".png"))
        window.finish()
    end
end

return function(renderer, outfit)
    sheet(renderer, outfit, "stride", {3, 7, 15, 17, 20, 23}, stride, 5)
    sheet(renderer, outfit, "gowns", {8, 9, 14, 15, 17, 21}, gowns, 9)
end
